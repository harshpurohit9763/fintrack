package app.fintrack.fintrack

import androidx.activity.ComponentActivity
import androidx.activity.result.contract.ActivityResultContracts.StartIntentSenderForResult
import com.google.android.play.core.aipacks.AiPackManagerFactory
import com.google.android.play.core.aipacks.AiPackState
import com.google.android.play.core.aipacks.AiPackStateUpdateListener
import com.google.android.play.core.aipacks.model.AiPackStatus
import java.io.File

/**
 * Asks the Google Play app for the AI model. Play downloads it, as it does the
 * app itself: this app still has no internet permission.
 */
object ModelPacks {
    const val AVAILABLE = true
    private fun names(small: Boolean) =
        if (small) listOf("ai_model_small") else listOf("ai_model_a", "ai_model_b")

    /** Gives the parts in order, or null when Play could not deliver them. */
    fun fetch(activity: ComponentActivity, small: Boolean, progress: (Double) -> Unit, done: (List<File>?) -> Unit) {
        val manager = AiPackManagerFactory.getInstance(activity.applicationContext)
        val names = names(small)
        fun parts() = names.map { n ->
            manager.getPackLocation(n)?.assetsPath()?.let { File(it, "$n.bin") }?.takeIf { it.isFile }
        }.takeIf { null !in it }?.filterNotNull()
        parts()?.let { return done(it) }

        val states = mutableMapOf<String, AiPackState>()
        var listener: AiPackStateUpdateListener? = null
        var over = false
        var asked = false
        // Play's own question about mobile data, when there is no Wi-Fi.
        val launcher = activity.activityResultRegistry.register("ai_packs", StartIntentSenderForResult()) {}
        fun end(files: List<File>?) {
            if (over) return
            over = true
            listener?.let(manager::unregisterListener)
            launcher.unregister()
            done(files)
        }
        fun update(s: AiPackState) {
            if (over || s.name() !in names) return
            states[s.name()] = s
            when (s.status()) {
                AiPackStatus.FAILED, AiPackStatus.CANCELED -> return end(null)
                AiPackStatus.REQUIRES_USER_CONFIRMATION, AiPackStatus.WAITING_FOR_WIFI ->
                    if (!asked) {
                        asked = true
                        manager.showConfirmationDialog(launcher)
                    }
            }
            val total = states.values.sumOf { it.totalBytesToDownload() }
            if (total > 0 && states.size == names.size) {
                progress(states.values.sumOf { it.bytesDownloaded() }.toDouble() / total)
            }
            if (states.size == names.size && states.values.all { it.status() == AiPackStatus.COMPLETED }) {
                end(parts())
            }
        }
        listener = AiPackStateUpdateListener { update(it) }
        manager.registerListener(listener)
        manager.fetch(names)
            .addOnSuccessListener { all -> all.packStates().values.forEach(::update) }
            .addOnFailureListener { end(null) }
    }

    /** The parts are not needed once joined in private storage. */
    fun release(activity: ComponentActivity, small: Boolean) {
        val manager = AiPackManagerFactory.getInstance(activity.applicationContext)
        names(small).forEach(manager::removePack)
    }
}
