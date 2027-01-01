package io.github.chrbayer.fogfront

import android.app.job.JobScheduler
import android.content.Intent
import android.os.Bundle
import android.os.PowerManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Android brings back an app it had ended with the link it was once opened with.
        if (savedInstanceState != null) intent = Intent(this, MainActivity::class.java)
        super.onCreate(savedInstanceState)
        // The regular check of versions up to 0.58.1, whose class is gone.
        getSystemService(JobScheduler::class.java).cancel(1)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "fogfront/power")
            .setMethodCallHandler { call, result ->
                if (call.method == "saving") {
                    result.success(getSystemService(PowerManager::class.java).isPowerSaveMode)
                } else {
                    result.notImplemented()
                }
            }
    }
}
