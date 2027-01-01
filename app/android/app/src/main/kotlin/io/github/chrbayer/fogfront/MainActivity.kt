package io.github.chrbayer.fogfront

import android.content.Intent
import android.os.Bundle
import android.os.PowerManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val scanner = Scanner(this)
    private var music: Music? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Android brings back an app it had ended with the link it was once opened with.
        if (savedInstanceState != null) intent = Intent(this, MainActivity::class.java)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "fogfront/scanner")
            .setMethodCallHandler { call, result ->
                if (call.method == "scan") scanner.scan(call.arguments as String, result) else result.notImplemented()
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "fogfront/files")
            .setMethodCallHandler { call, result ->
                if (call.method == "share") {
                    share(call.arguments as String)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "fogfront/audio")
            .setMethodCallHandler(Music(applicationContext).also { music = it })
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "fogfront/power")
            .setMethodCallHandler { call, result ->
                if (call.method == "saving") {
                    result.success(getSystemService(PowerManager::class.java).isPowerSaveMode)
                } else {
                    result.notImplemented()
                }
            }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        music?.release()
        super.cleanUpFlutterEngine(flutterEngine)
    }

    /** Lets the player choose the app that gets [text]. */
    private fun share(text: String) {
        val intent = Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, text)
        startActivity(Intent.createChooser(intent, null))
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(code: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(code, resultCode, data)
        if (code == Scanner.CODE) scanner.onResult(resultCode, data)
    }

    override fun onRequestPermissionsResult(code: Int, permissions: Array<out String>, results: IntArray) {
        super.onRequestPermissionsResult(code, permissions, results)
        if (code == Scanner.CODE) scanner.onPermission(results)
    }
}
