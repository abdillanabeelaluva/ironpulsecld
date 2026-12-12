package com.example.ironpulse

import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private val channelName = "ironpulse/device_settings"

    // Flutter engine ready aakumpol Android security lock settings open cheyyanulla MethodChannel register cheyyan.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "openLockSettings") {
                    try {
                        startActivity(Intent(Settings.ACTION_SECURITY_SETTINGS))
                        result.success(true)
                    } catch (e: Exception) {
                        try {
                            startActivity(Intent(Settings.ACTION_SETTINGS))
                            result.success(true)
                        } catch (fallbackError: Exception) {
                            result.error(
                                "UNAVAILABLE",
                                "Unable to open device settings",
                                fallbackError.message
                            )
                        }
                    }
                } else {
                    result.notImplemented()
                }
            }
    }
}
