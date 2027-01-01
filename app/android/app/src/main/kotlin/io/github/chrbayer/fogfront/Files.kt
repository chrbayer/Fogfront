package io.github.chrbayer.fogfront

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import io.flutter.plugin.common.MethodChannel
import java.io.IOException

/** Saves a file where the player likes. [activity] passes on what Android answers to [CODE]. */
class Files(private val activity: Activity) {
    private var waiting: MethodChannel.Result? = null
    private var data = ByteArray(0)

    /** Answers whether the file was saved; false if the player goes back. */
    fun save(name: String, data: ByteArray, result: MethodChannel.Result) {
        // Only one at a time.
        if (waiting != null) return result.success(false)
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("application/json")
            .putExtra(Intent.EXTRA_TITLE, name)
        try {
            @Suppress("DEPRECATION")
            activity.startActivityForResult(intent, CODE)
            waiting = result
            this.data = data
        } catch (e: ActivityNotFoundException) {
            result.error("files", e.message, null)
        }
    }

    /** Lets the player choose the app that gets [text]. */
    fun share(text: String) {
        val intent = Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, text)
        activity.startActivity(Intent.createChooser(intent, null))
    }

    fun onResult(resultCode: Int, answer: Intent?) {
        val result = waiting ?: return
        val uri = answer?.data
        val bytes = data
        waiting = null
        data = ByteArray(0)
        if (resultCode != Activity.RESULT_OK || uri == null) return result.success(false)
        try {
            val stream = activity.contentResolver.openOutputStream(uri, "wt") ?: throw IOException("No stream")
            stream.use { it.write(bytes) }
            result.success(true)
        } catch (e: Exception) {
            // Cloud storage and full devices fail in many ways.
            result.error("files", e.message, null)
        }
    }

    companion object {
        const val CODE = 3
    }
}
