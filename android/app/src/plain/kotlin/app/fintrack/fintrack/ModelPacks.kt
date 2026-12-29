package app.fintrack.fintrack

import androidx.activity.ComponentActivity
import java.io.File

/** This build did not come from Google Play, so the user picks the model file. */
object ModelPacks {
    const val AVAILABLE = false
    fun fetch(activity: ComponentActivity, small: Boolean, progress: (Double) -> Unit, done: (List<File>?) -> Unit) =
        done(null)
    fun release(activity: ComponentActivity, small: Boolean) = Unit
}
