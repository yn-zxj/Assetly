package com.assetly.home

import android.Manifest
import android.app.ActivityManager
import android.app.NotificationManager
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "com.assetly.home/reminders"
        private const val REQ_CALENDAR_PERMISSION = 4102
    }

    private var remindersChannel: MethodChannel? = null
    private var pendingCalendarPermissionResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        remindersChannel = channel

        MedicationReminderEngine.onDoseRecordedListener = { medicineId ->
            runOnUiThread {
                remindersChannel?.invokeMethod("onDoseRecorded", medicineId)
            }
        }

        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "getBackgroundBatteryStatus" -> result.success(backgroundBatteryStatus())
                "openBackgroundBatterySettings" -> result.success(openBackgroundBatterySettings())
                "getReminderDiagnostics" -> result.success(reminderDiagnostics())
                "openNotificationSettings" -> result.success(openNotificationSettings())
                "openExactAlarmSettings" -> result.success(openExactAlarmSettings())
                "openPromotedNotificationSettings" -> result.success(openPromotedNotificationSettings())
                "openOverlayPermissionSettings" -> result.success(openOverlayPermissionSettings())
                "requestCalendarPermission" -> requestCalendarPermission(result)
                "syncReminders" -> {
                    @Suppress("UNCHECKED_CAST")
                    val plans = call.argument<List<Map<String, Any?>>>("plans") ?: emptyList()
                    val syncCalendar = call.argument<Boolean>("syncCalendar") ?: false
                    val clearCalendar = call.argument<Boolean>("clearCalendar") ?: false
                    val report = MedicationReminderEngine.syncSchedules(applicationContext, plans)
                    val calendarCount = when {
                        syncCalendar && MedicationCalendarSync.hasCalendarPermission(applicationContext) -> {
                            MedicationCalendarSync.syncPlans(
                                applicationContext,
                                MedicationReminderEngine.loadPlans(applicationContext),
                            )
                        }
                        clearCalendar -> {
                            MedicationCalendarSync.clearAllSyncedEvents(applicationContext)
                            0
                        }
                        else -> MedicationCalendarSync.syncedEventCount(applicationContext)
                    }
                    result.success(
                        mapOf(
                            "scheduledCount" to report.scheduledCount,
                            "exactAllowed" to report.exactAllowed,
                            "nextTriggerMillis" to report.nextTriggerMillis,
                            "calendarSyncedCount" to calendarCount,
                        ),
                    )
                }
                "scheduleSnooze" -> {
                    val medicineId = call.argument<String>("medicineId").orEmpty()
                    val medicineName = call.argument<String>("medicineName").orEmpty()
                    val body = call.argument<String>("body").orEmpty()
                    val slotTime = call.argument<String>("slotTime").orEmpty()
                    val delayMinutes = (call.argument<Number>("delayMinutes")?.toLong() ?: 5L)
                    if (medicineId.isNotBlank()) {
                        MedicationReminderEngine.cancelMedicineNotifications(applicationContext, medicineId)
                        MedicationReminderEngine.scheduleSnooze(
                            context = applicationContext,
                            medicineId = medicineId,
                            medicineName = medicineName,
                            body = body,
                            slotTime = slotTime,
                            delayMinutes = delayMinutes,
                        )
                        result.success(true)
                    } else {
                        result.success(false)
                    }
                }
                "scheduleTestReminder" -> {
                    val delaySeconds = call.argument<Int>("delaySeconds") ?: 5
                    val medicineName = call.argument<String>("medicineName") ?: "测试服药提醒"
                    val body = call.argument<String>("body") ?: "这是一条测试提醒，确认通知与实况胶囊正常触发"
                    val slotTime = call.argument<String>("slotTime") ?: ""
                    val triggerMillis = MedicationReminderEngine.scheduleTestReminder(
                        context = applicationContext,
                        delaySeconds = delaySeconds,
                        medicineName = medicineName,
                        body = body,
                        slotTime = slotTime,
                    )
                    result.success(
                        mapOf(
                            "triggerAtMillis" to triggerMillis,
                            "exactAllowed" to MedicationReminderEngine.canScheduleExactAlarms(applicationContext),
                            "promotedAllowed" to MedicationReminderEngine.canPostPromotedNotifications(applicationContext),
                            "overlayAllowed" to MedicationOverlayService.canDrawOverlays(applicationContext),
                        ),
                    )
                }
                "cancelMedicineNotifications" -> {
                    val medicineId = call.argument<String>("medicineId").orEmpty()
                    if (medicineId.isNotBlank()) {
                        MedicationReminderEngine.cancelMedicineNotifications(applicationContext, medicineId)
                    }
                    MedicationOverlayService.dismiss(applicationContext)
                    result.success(true)
                }
                "consumePendingDoses" -> {
                    result.success(MedicationReminderEngine.consumePendingDoses(applicationContext))
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        MedicationReminderEngine.onDoseRecordedListener = null
        remindersChannel = null
        super.onDestroy()
    }

    private fun requestCalendarPermission(result: MethodChannel.Result) {
        if (MedicationCalendarSync.hasCalendarPermission(applicationContext)) {
            result.success(true)
            return
        }
        if (pendingCalendarPermissionResult != null) {
            result.success(false)
            return
        }
        pendingCalendarPermissionResult = result
        requestPermissions(
            arrayOf(Manifest.permission.READ_CALENDAR, Manifest.permission.WRITE_CALENDAR),
            REQ_CALENDAR_PERMISSION,
        )
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        if (requestCode == REQ_CALENDAR_PERMISSION) {
            val granted = grantResults.isNotEmpty() &&
                grantResults.all { it == PackageManager.PERMISSION_GRANTED }
            pendingCalendarPermissionResult?.success(granted)
            pendingCalendarPermissionResult = null
            return
        }
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    private fun reminderDiagnostics(): Map<String, Any?> {
        val manager = getSystemService(NotificationManager::class.java)
        val notificationsEnabled = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            manager?.areNotificationsEnabled() ?: true
        } else {
            true
        }
        val postPermGranted = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
                PackageManager.PERMISSION_GRANTED
        } else {
            true
        }
        return mapOf(
            "notificationsEnabled" to (notificationsEnabled && postPermGranted),
            "exactAlarmAllowed" to MedicationReminderEngine.canScheduleExactAlarms(applicationContext),
            "promotedNotificationsSupported" to (Build.VERSION.SDK_INT >= 36),
            "promotedNotificationsAllowed" to MedicationReminderEngine.canPostPromotedNotifications(applicationContext),
            "overlayPermissionGranted" to MedicationOverlayService.canDrawOverlays(applicationContext),
            "calendarPermissionGranted" to MedicationCalendarSync.hasCalendarPermission(applicationContext),
            "scheduledCount" to MedicationReminderEngine.scheduledCount(applicationContext),
            "calendarSyncedCount" to MedicationCalendarSync.syncedEventCount(applicationContext),
            "sdkInt" to Build.VERSION.SDK_INT,
            "manufacturer" to Build.MANUFACTURER,
        )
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

    private fun openBackgroundBatterySettings(): Boolean = startFirstAvailable(
        Intent(
            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
            Uri.fromParts("package", packageName, null),
        ),
        Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS),
    )

    private fun openNotificationSettings(): Boolean = startFirstAvailable(
        Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
            putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
        },
        Intent(
            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
            Uri.fromParts("package", packageName, null),
        ),
    )

    private fun openExactAlarmSettings(): Boolean {
        val intents = mutableListOf<Intent>()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            intents.add(
                Intent(
                    Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM,
                    Uri.fromParts("package", packageName, null),
                ),
            )
        }
        intents.add(
            Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.fromParts("package", packageName, null),
            ),
        )
        return startFirstAvailable(*intents.toTypedArray())
    }

    private fun openPromotedNotificationSettings(): Boolean {
        val intents = mutableListOf<Intent>()
        if (Build.VERSION.SDK_INT >= 36) {
            intents.add(
                Intent(Settings.ACTION_APP_NOTIFICATION_PROMOTION_SETTINGS).apply {
                    putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                },
            )
        }
        intents.add(
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
            },
        )
        intents.add(
            Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.fromParts("package", packageName, null),
            ),
        )
        return startFirstAvailable(*intents.toTypedArray())
    }

    private fun openOverlayPermissionSettings(): Boolean {
        val intents = mutableListOf<Intent>()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            intents.add(
                Intent(
                    Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                    Uri.fromParts("package", packageName, null),
                ),
            )
        }
        intents.add(
            Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.fromParts("package", packageName, null),
            ),
        )
        return startFirstAvailable(*intents.toTypedArray())
    }

    private fun startFirstAvailable(vararg intents: Intent): Boolean {
        for (intent in intents) {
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
