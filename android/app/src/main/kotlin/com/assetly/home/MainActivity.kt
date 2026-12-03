package com.assetly.home

import android.app.ActivityManager
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.assetly.home/reminders")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getBackgroundBatteryStatus" -> result.success(backgroundBatteryStatus())
                    "openBackgroundBatterySettings" -> result.success(openBackgroundBatterySettings())
                    else -> result.notImplemented()
                }
            }
    }

    private fun backgroundBatteryStatus(): String? {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P &&
            getSystemService(ActivityManager::class.java)?.isBackgroundRestricted == true
        ) {
            return "restricted"
        }
        val powerManager = getSystemService(PowerManager::class.java) ?: return null
        return if (powerManager.isIgnoringBatteryOptimizations(packageName)) {
            "exempt"
        } else {
            "optimized"
        }
    }

    private fun openBackgroundBatterySettings(): Boolean {
        val appDetails = Intent(
            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
            Uri.fromParts("package", packageName, null),
        )
        val batteryOptimization = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
        for (intent in listOf(appDetails, batteryOptimization)) {
            try {
                startActivity(intent)
                return true
            } catch (_: ActivityNotFoundException) {
                // Some Android builds omit one of the settings activities.
            } catch (_: SecurityException) {
                // A vendor may restrict access to one of the settings activities.
            }
        }
        return false
    }
}
