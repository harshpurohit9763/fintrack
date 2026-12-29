package app.fintrack.fintrack

import android.app.Activity
import android.app.ActivityManager
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.DocumentsContract
import android.provider.MediaStore
import android.provider.OpenableColumns
import android.view.WindowManager
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.concurrent.thread

class MainActivity : FlutterFragmentActivity() {
    private lateinit var channel: MethodChannel
    private var pending: MethodChannel.Result? = null
    private var onPicked: ((Intent?) -> Unit)? = null

    /** What the open picker is for. Outlives the process, unlike [pending]. */
    private var picking: String? = null
    private var lateResult: String? = null
    private var shortcut: String? = null
    private val outgoing get() = File(cacheDir, "outgoing")
    private val camera get() = File(File(cacheDir, "camera").apply { mkdirs() }, "photo.jpg")

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        picking = savedInstanceState?.getString(PICKING)
        if (picking == null) {
            outgoing.delete()
            camera.delete()
        }
        if (savedInstanceState == null) shortcut = shortcutOf(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        shortcut = shortcutOf(intent) ?: return
        if (::channel.isInitialized) channel.invokeMethod("shortcut", null)
    }

    /** Reopening from recent apps repeats the old intent, which must not count. */
    private fun shortcutOf(intent: Intent?): String? = when {
        intent == null || intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0 -> null
        intent.action == "$packageName.ADD_EXPENSE" -> "expense"
        intent.action == "$packageName.ADD_INCOME" -> "income"
        else -> null
    }

    override fun onSaveInstanceState(outState: Bundle) {
        super.onSaveInstanceState(outState)
        outState.putString(PICKING, picking)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.fintrack/platform")
        channel.setMethodCallHandler(::handle)
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "aiFit" -> result.success(aiFit())
            "deliversModel" -> result.success(ModelPacks.AVAILABLE)
            "fetchModel" -> fetchModel(call.argument("name")!!, result)
            "email" -> result.success(
                open(
                    Intent(Intent.ACTION_SENDTO, Uri.parse("mailto:"))
                        .putExtra(Intent.EXTRA_EMAIL, arrayOf(call.argument<String>("to")))
                        .putExtra(Intent.EXTRA_SUBJECT, call.argument<String>("subject"))
                        .putExtra(Intent.EXTRA_TEXT, call.argument<String>("body")),
                ),
            )
            "manageSubscription" -> result.success(
                open(Intent(Intent.ACTION_VIEW, Uri.parse("$PLAY_SUBSCRIPTIONS?package=$packageName"))),
            )
            "version" -> result.success(packageManager.getPackageInfo(packageName, 0).versionName)
            "modelPath" -> result.success(model(call.argument("name")!!)?.path)
            "modelName" -> result.success(modelPrefs().getString(MODEL_NAME, null))
            "importModel" -> importModel(call.argument("name")!!, result)
            "deleteModel" -> {
                model(call.argument("name")!!)?.delete()
                result.success(null)
            }
            "takeLateResult" -> {
                result.success(lateResult)
                lateResult = null
            }
            "takeShortcut" -> {
                result.success(shortcut)
                shortcut = null
            }
            "saveFile" -> saveFile(call, result)
            "openFile" -> openFile(result)
            "pickPapers" -> pickPapers(result)
            "takePhoto" -> takePhoto(result)
            "setPrivateScreen" -> {
                val flag = WindowManager.LayoutParams.FLAG_SECURE
                if (call.argument<Boolean>("on") == true) window.addFlags(flag)
                else window.clearFlags(flag)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun open(intent: Intent): Boolean = try {
        startActivity(intent)
        true
    } catch (e: android.content.ActivityNotFoundException) {
        false
    }

    /**
     * The model this phone has memory for: "full" needs about 3.6 GB while it
     * answers, "small" under 1 GB. A full one already here is left alone.
     */
    private fun aiFit(): String? {
        if (Build.SUPPORTED_64_BIT_ABIS.firstOrNull() != "arm64-v8a") return null
        val memory = ActivityManager.MemoryInfo()
        getSystemService(ActivityManager::class.java).getMemoryInfo(memory)
        return when {
            memory.totalMem >= MIN_AI_MEMORY || modelPrefs().getLong(MODEL_SIZE, 0) > SMALL_MODEL_MOST -> "full"
            memory.totalMem >= MIN_SMALL_MEMORY -> "small"
            else -> null
        }
    }

    private fun fits(bytes: Long) =
        bytes in MIN_MODEL_BYTES..(if (aiFit() == "full") Long.MAX_VALUE else SMALL_MODEL_MOST)

    /** Gets the model through the Google Play app and joins its parts. */
    private fun fetchModel(name: String, result: MethodChannel.Result) {
        val small = aiFit() != "full"
        ModelPacks.fetch(this, small, { p ->
            runOnUiThread { channel.invokeMethod("copyProgress", p * FETCH_SHARE) }
        }) { parts ->
            if (parts == null) {
                runOnUiThread { result.success(false) }
                return@fetch
            }
            thread {
                val ok = runCatching {
                    val total = parts.sumOf { it.length() }
                    store(name, total, null) { output ->
                        var before = 0L
                        parts.forEach { p ->
                            p.inputStream().use { copy(it, output, total, before, FETCH_SHARE) }
                            before += p.length()
                        }
                    }
                    ModelPacks.release(this, small)
                }.isSuccess
                runOnUiThread { result.success(ok) }
            }
        }
    }

    /** Private storage first, then the app's folder that a computer can copy into. */
    private fun model(name: String): File? =
        listOfNotNull(File(filesDir, name), getExternalFilesDir(null)?.let { File(it, name) })
            .firstOrNull { it.isFile && it.length() > MIN_MODEL_BYTES }

    private fun pick(
        kind: String,
        intent: Intent,
        result: MethodChannel.Result,
        then: (Uri) -> Unit,
    ) = launch(kind, intent, result) { then(it!!.data!!) }

    private fun launch(
        kind: String,
        intent: Intent,
        result: MethodChannel.Result,
        then: (Intent?) -> Unit,
    ) {
        if (pending != null) {
            result.error("busy", "A picker is already open", null)
            return
        }
        pending = result
        onPicked = then
        picking = kind
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(intent, PICK)
        } catch (e: Exception) {
            pending = null
            onPicked = null
            picking = null
            result.error("picker", e.message, null)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != PICK) return
        val uri = data?.data
        val then = onPicked
        val kind = picking
        onPicked = null
        picking = null
        // Many files come as clip data, and the camera writes to a file of ours.
        val ok = resultCode == Activity.RESULT_OK &&
            (uri != null || data?.clipData != null || kind == CAMERA)
        when {
            ok && then != null -> then(data)
            ok && kind != null -> resume(kind, uri)
            else -> {
                camera.delete()
                outgoing.delete()
                finish(null)
            }
        }
    }

    /** Android ended the app while the picker was open, so no Dart call is waiting. */
    private fun resume(kind: String, uri: Uri?) {
        camera.delete()
        thread {
            val outcome = if (kind != SAVE) "retry" else try {
                write(uri!!)
                "saved"
            } catch (e: Exception) {
                "failed"
            }
            runOnUiThread {
                lateResult = outcome
                if (::channel.isInitialized) channel.invokeMethod("lateResult", null)
            }
        }
    }

    private fun write(uri: Uri) {
        try {
            require(outgoing.length() > 0) { "Nothing to save" }
            contentResolver.openOutputStream(uri, "wt")!!.use { out ->
                outgoing.inputStream().use { it.copyTo(out) }
            }
        } catch (e: Exception) {
            // An empty file would look like a good backup.
            runCatching { DocumentsContract.deleteDocument(contentResolver, uri) }
            throw e
        } finally {
            outgoing.delete()
        }
    }

    private fun finish(value: Any?) {
        val r = pending
        pending = null
        r?.success(value)
    }

    private fun fail(e: Exception) {
        val r = pending
        pending = null
        r?.error("io", e.message, null)
    }

    private fun background(work: () -> Any?) = thread {
        try {
            val value = work()
            runOnUiThread { finish(value) }
        } catch (e: Exception) {
            runOnUiThread { fail(e) }
        }
    }

    private fun openIntent() = Intent(Intent.ACTION_OPEN_DOCUMENT)
        .addCategory(Intent.CATEGORY_OPENABLE)
        .setType("*/*")

    private fun saveFile(call: MethodCall, result: MethodChannel.Result) {
        try {
            outgoing.writeBytes(call.argument<ByteArray>("bytes")!!)
        } catch (e: Exception) {
            result.error("io", e.message, null)
            return
        }
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType(call.argument<String>("mime"))
            .putExtra(Intent.EXTRA_TITLE, call.argument<String>("name"))
        pick(SAVE, intent, result) { uri ->
            background {
                write(uri)
                true
            }
        }
    }

    private fun openFile(result: MethodChannel.Result) = pick(OPEN, openIntent(), result) { uri ->
        background {
            require(sizeOf(uri) <= MAX_BACKUP_BYTES) { "File is too large" }
            contentResolver.openInputStream(uri)!!.use { it.readBytes() }
        }
    }

    /** Photos and PDFs the user picks, as `{pdf, bytes}`. */
    private fun pickPapers(result: MethodChannel.Result) {
        val intent = openIntent()
            .putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("image/*", PDF))
            .putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true)
        launch(OPEN, intent, result) { data ->
            background {
                val clip = data?.clipData
                val all = if (clip == null) listOfNotNull(data?.data)
                else (0 until clip.itemCount).map { clip.getItemAt(it).uri }
                all.take(MAX_PAGES).map { uri ->
                    val pdf = contentResolver.getType(uri) == PDF
                    mapOf("pdf" to pdf, "bytes" to if (pdf) pdf(uri) else PhotoShrinker.shrink(contentResolver, uri))
                }
            }
        }
    }

    private fun pdf(uri: Uri): ByteArray {
        require(sizeOf(uri) <= MAX_PDF_BYTES) { "File is too large" }
        return contentResolver.openInputStream(uri)!!.use { it.readBytes() }
    }

    /** The camera app takes the photo, so this app needs no camera permission. */
    private fun takePhoto(result: MethodChannel.Result) {
        val file = camera
        val uri = FileProvider.getUriForFile(this, "$packageName.camera", file)
        val intent = Intent(MediaStore.ACTION_IMAGE_CAPTURE)
            .putExtra(MediaStore.EXTRA_OUTPUT, uri)
            .addFlags(Intent.FLAG_GRANT_WRITE_URI_PERMISSION or Intent.FLAG_GRANT_READ_URI_PERMISSION)
        launch(CAMERA, intent, result) {
            background {
                try {
                    PhotoShrinker.shrink(contentResolver, uri)
                } finally {
                    file.delete()
                }
            }
        }
    }

    private fun sizeOf(uri: Uri): Long =
        contentResolver.query(uri, arrayOf(OpenableColumns.SIZE), null, null, null)?.use {
            if (it.moveToFirst() && !it.isNull(0)) it.getLong(0) else -1L
        } ?: -1L

    private fun nameOf(uri: Uri): String? =
        contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use {
            if (it.moveToFirst()) it.getString(0) else null
        }

    private fun modelPrefs() = getSharedPreferences("model", MODE_PRIVATE)

    private fun importModel(name: String, result: MethodChannel.Result) =
        pick(OPEN, openIntent(), result) { uri ->
            background {
                val total = sizeOf(uri)
                require(total < 0 || fits(total)) { "Not a model for this phone" }
                store(name, total, nameOf(uri)) { output ->
                    contentResolver.openInputStream(uri)!!.use { copy(it, output, total) }
                }
                true
            }
        }

    /** Writes the model beside the old one and swaps them once it is whole. */
    private fun store(name: String, total: Long, from: String?, write: (java.io.OutputStream) -> Unit) {
        require(total < filesDir.usableSpace) { "Not enough space" }
        val part = File(filesDir, "$name.part")
        try {
            part.outputStream().use(write)
            require(fits(part.length()) && isModel(part)) { "Not a model for this phone" }
            check(part.renameTo(File(filesDir, name)))
            modelPrefs().edit().putString(MODEL_NAME, from).putLong(MODEL_SIZE, File(filesDir, name).length()).apply()
        } finally {
            part.delete()
        }
    }

    /** [before] bytes were copied from earlier parts, and [from] of the bar is already full. */
    private fun copy(
        input: java.io.InputStream,
        output: java.io.OutputStream,
        total: Long,
        before: Long = 0,
        from: Double = 0.0,
    ) {
        val buffer = ByteArray(1 shl 20)
        var done = before
        var shown = before
        while (true) {
            val n = input.read(buffer)
            if (n < 0) return
            output.write(buffer, 0, n)
            done += n
            if (total > 0 && done - shown > total / 100) {
                shown = done
                val p = from + (1 - from) * done / total
                runOnUiThread { channel.invokeMethod("copyProgress", p) }
            }
        }
    }

    private fun isModel(f: File) = f.inputStream().use {
        val head = ByteArray(8)
        it.read(head) == 8 && String(head, Charsets.US_ASCII) == "LITERTLM"
    }

    companion object {
        private const val PICK = 4127
        private const val PICKING = "picking"
        private const val MODEL_NAME = "name"
        private const val MODEL_SIZE = "size"
        private const val FETCH_SHARE = 0.8
        private const val SAVE = "save"
        private const val OPEN = "open"
        private const val CAMERA = "camera"
        private const val PDF = "application/pdf"
        private const val MAX_PAGES = 20
        private const val MAX_PDF_BYTES = 10_000_000L
        /** Phones sold as 8 GB report a little over 7. */
        private const val MIN_AI_MEMORY = 7_000_000_000L
        private const val PLAY_SUBSCRIPTIONS = "https://play.google.com/store/account/subscriptions"
        /** Phones sold as 4 GB report about 3.6. */
        private const val MIN_SMALL_MEMORY = 3_400_000_000L
        private const val MIN_MODEL_BYTES = 150_000_000L
        private const val SMALL_MODEL_MOST = 1_200_000_000L
        private const val MAX_BACKUP_BYTES = 100_000_000L
    }
}
