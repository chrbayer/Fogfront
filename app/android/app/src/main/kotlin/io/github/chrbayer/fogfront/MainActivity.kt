package io.github.chrbayer.fogfront

import android.Manifest
import android.app.NotificationManager
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.unifiedpush.android.connector.UnifiedPush

class MainActivity : FlutterActivity() {
    private var asking: MethodChannel.Result? = null
    private val scanner = Scanner(this)
    private val files = Files(this)
    private var music: Music? = null

    /** A link that arrived while the app was starting and may have been missed. */
    private var link: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Android brings back an app it had ended with the link it was once opened with.
        if (savedInstanceState != null) intent = Intent(this, MainActivity::class.java)
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        link = intent.dataString
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "fogfront/alerts")
        channel.setMethodCallHandler(::handle)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "fogfront/scanner")
            .setMethodCallHandler { call, result ->
                if (call.method == "scan") scanner.scan(call.arguments as String, result) else result.notImplemented()
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "fogfront/files")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "save" -> files.save(call.argument("name")!!, call.argument("data")!!, result)
                    "share" -> {
                        files.share(call.arguments as String)
                        result.success(null)
                    }
                    else -> result.notImplemented()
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
        Alerts.onChange = { channel.invokeMethod("changed", state()) }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        Alerts.onChange = null
        music?.release()
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onStart() {
        super.onStart()
        Alerts.visible = true
    }

    override fun onStop() {
        Alerts.visible = false
        super.onStop()
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "games" -> {
                Alerts.setGames(this, call.argument("games")!!, call.argument("version")!!)
                if (Alerts.isEnabled(this)) Alerts.check(this)
                result.success(null)
            }
            "state" -> {
                if (Alerts.isEnabled(this)) {
                    Alerts.schedule(this)
                    connectPush(ask = false)
                }
                result.success(state())
            }
            "link" -> result.success(link)
            "enable" -> enable(result)
            "disable" -> {
                Alerts.setEnabled(this, false)
                UnifiedPush.unregister(this)
                Alerts.setAddress(this, null)
                result.success(state())
            }
            "seen" -> {
                Alerts.seen(this, call.argument("ticket")!!, call.argument("turn")!!)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(code: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(code, resultCode, data)
        if (code == Scanner.CODE) scanner.onResult(resultCode, data)
        if (code == Files.CODE) files.onResult(resultCode, data)
    }

    private val permitted
        get() = Build.VERSION.SDK_INT < 24 ||
            getSystemService(NotificationManager::class.java).areNotificationsEnabled()

    private fun state(): Map<String, Any?> = mapOf(
        "decided" to Alerts.isDecided(this),
        "enabled" to Alerts.isEnabled(this),
        "permitted" to permitted,
        "service" to UnifiedPush.getAckDistributor(this)?.let(::nameOf),
    )

    private fun nameOf(app: String) = try {
        packageManager.getApplicationLabel(packageManager.getApplicationInfo(app, 0)).toString()
    } catch (e: PackageManager.NameNotFoundException) {
        app
    }

    private fun enable(result: MethodChannel.Result) {
        if (permitted || Build.VERSION.SDK_INT < 33) return enabled(result, permitted)
        // Only one question at a time.
        if (asking != null) return result.success(state())
        asking = result
        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1)
    }

    override fun onRequestPermissionsResult(code: Int, permissions: Array<out String>, results: IntArray) {
        super.onRequestPermissionsResult(code, permissions, results)
        if (code == Scanner.CODE) return scanner.onPermission(results)
        val result = asking ?: return
        asking = null
        enabled(result, results.firstOrNull() == PackageManager.PERMISSION_GRANTED)
    }

    private fun enabled(result: MethodChannel.Result, allowed: Boolean) {
        Alerts.setEnabled(this, allowed)
        if (allowed) {
            connectPush(ask = true)
            Alerts.check(this)
        }
        result.success(state())
    }

    /** Uses the push app of the player, if there is one. With several, Android may [ask] which. */
    private fun connectPush(ask: Boolean) {
        if (UnifiedPush.getSavedDistributor(this) != null) return UnifiedPush.register(this)
        val apps = UnifiedPush.getDistributors(this)
        if (apps.isEmpty() || apps.size > 1 && !ask) return
        if (apps.size == 1) {
            UnifiedPush.saveDistributor(this, apps.single())
            return UnifiedPush.register(this)
        }
        UnifiedPush.tryUseDefaultDistributor(this) { if (it) UnifiedPush.register(this) }
    }
}
