package app.fintrack.fintrack

import android.content.ContentResolver
import android.graphics.Bitmap
import android.graphics.ImageDecoder
import android.net.Uri
import java.io.ByteArrayOutputStream
import kotlin.math.max

/** Makes a photo small enough to keep many, and still easy to read. Location data is lost with it. */
object PhotoShrinker {
    private const val LONGEST = 2000
    private const val QUALITY = 82

    fun shrink(resolver: ContentResolver, uri: Uri): ByteArray {
        val photo = decode(resolver, uri)
        return ByteArrayOutputStream().use {
            check(photo.compress(Bitmap.CompressFormat.JPEG, QUALITY, it)) { "Not a photo" }
            photo.recycle()
            it.toByteArray()
        }
    }

    private fun decode(resolver: ContentResolver, uri: Uri): Bitmap =
        ImageDecoder.decodeBitmap(ImageDecoder.createSource(resolver, uri)) { d, info, _ ->
            d.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
            val long = max(info.size.width, info.size.height)
            if (long > LONGEST) {
                d.setTargetSize(
                    max(1, info.size.width * LONGEST / long),
                    max(1, info.size.height * LONGEST / long),
                )
            }
        }
}
