package app.fintrack.fintrack

import android.content.Context
import android.content.Intent
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivityLaunchConfigs.BackgroundMode
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** The see-through window that holds the entry form over the home screen. */
class QuickActivity : FlutterFragmentActivity() {
    override fun getBackgroundMode() = BackgroundMode.transparent

    override fun getDartEntrypointFunctionName() = "quickMain"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.fintrack/platform")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setPrivateScreen" -> secure(call.argument<Boolean>("on") == true)
                    "undim" -> window.clearFlags(WindowManager.LayoutParams.FLAG_DIM_BEHIND)
                    "close" -> finishAndRemoveTask()
                    "openApp" -> {
                        startActivity(
                            Intent(this, MainActivity::class.java)
                                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        )
                        finishAndRemoveTask()
                    }
                    else -> {
                        result.notImplemented()
                        return@setMethodCallHandler
                    }
                }
                result.success(null)
            }
    }

    private fun secure(on: Boolean) {
        val flag = WindowManager.LayoutParams.FLAG_SECURE
        if (on) window.addFlags(flag) else window.clearFlags(flag)
    }

    companion object {
        /** A second tap starts afresh. */
        fun intent(context: Context): Intent =
            Intent(context, QuickActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK)
    }
}
