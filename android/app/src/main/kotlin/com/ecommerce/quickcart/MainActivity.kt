// android/app/src/main/kotlin/com/ecommerce/quickcart/MainActivity.kt

package com.ecommerce.quickcart

import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.ecommerce.quickcart/downloads"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startForegroundService" -> {
                    startDownloadForegroundService()
                    result.success(true)
                }
                "stopForegroundService" -> {
                    stopDownloadForegroundService()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun startDownloadForegroundService() {
        val serviceIntent = Intent(this, DownloadForegroundService::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(serviceIntent)
        } else {
            startService(serviceIntent)
        }
    }

    private fun stopDownloadForegroundService() {
        val serviceIntent = Intent(this, DownloadForegroundService::class.java)
        stopService(serviceIntent)
    }
}