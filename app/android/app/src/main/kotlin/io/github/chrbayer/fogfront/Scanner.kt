package io.github.chrbayer.fogfront

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Bundle
import android.view.View
import com.journeyapps.barcodescanner.CaptureActivity
import com.journeyapps.barcodescanner.ScanIntentResult
import com.journeyapps.barcodescanner.ScanOptions
import io.flutter.plugin.common.MethodChannel

/** Reads QR codes with the camera. [activity] passes on what Android answers to [CODE]. */
class Scanner(private val activity: Activity) {
    private var waiting: MethodChannel.Result? = null
    private var prompt = ""

    /** Answers with the text of a QR code, or null if the player goes back. */
    fun scan(prompt: String, result: MethodChannel.Result) {
        // Only one at a time.
        if (waiting != null) return result.success(null)
        waiting = result
        this.prompt = prompt
        // The library would ask as well, but stays open if the answer is no.
        if (activity.checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED) {
            open()
        } else {
            activity.requestPermissions(arrayOf(Manifest.permission.CAMERA), CODE)
        }
    }

    fun onPermission(results: IntArray) {
        if (results.firstOrNull() == PackageManager.PERMISSION_GRANTED) return open()
        waiting?.error("camera", "No permission", null)
        waiting = null
    }

    fun onResult(resultCode: Int, data: Intent?) {
        waiting?.success(ScanIntentResult.parseActivityResult(resultCode, data).contents)
        waiting = null
    }

    private fun open() {
        val options = ScanOptions()
            .setCaptureActivity(ScannerActivity::class.java)
            .setDesiredBarcodeFormats(ScanOptions.QR_CODE)
            .setPrompt(prompt)
            .setBeepEnabled(false)
            .setOrientationLocked(false)
        @Suppress("DEPRECATION")
        activity.startActivityForResult(options.createScanIntent(activity), CODE)
    }

    companion object {
        const val CODE = 2
    }
}

/** Keeps the prompt clear of the navigation bar. */
class ScannerActivity : CaptureActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val gap = (24 * resources.displayMetrics.density).toInt()
        findViewById<View>(com.google.zxing.client.android.R.id.zxing_status_view)
            .setOnApplyWindowInsetsListener { view, insets ->
                @Suppress("DEPRECATION")
                view.setPadding(gap, 0, gap, gap + insets.systemWindowInsetBottom)
                insets
            }
    }
}
