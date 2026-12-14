package com.assetly.home

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import android.widget.Toast
import org.json.JSONArray
import org.json.JSONObject
import java.time.DayOfWeek
import java.time.Instant
import java.time.LocalDate
import java.time.LocalDateTime
import java.time.ZoneId
import java.time.temporal.ChronoUnit

/**
 * Persists active medication schedules in SharedPreferences and schedules them
 * through Android's [AlarmManager] (`setAlarmClock` when permitted, with a
 * non-silent `setAndAllowWhileIdle` fallback) so alarms survive process death,
 * Doze mode, reboots, timezone changes, and permission toggles.
 */
object MedicationReminderEngine {
    const val CHANNEL_ID = "medication_exact_v2"
    const val CHANNEL_NAME = "精准服药提醒"
    const val CHANNEL_DESC = "准时服药提醒、锁屏通知与 Android 16 实况胶囊"

    const val ACTION_FIRE_REMINDER = "com.assetly.home.action.FIRE_MEDICATION_REMINDER"
    const val ACTION_MARK_TAKEN = "com.assetly.home.action.MARK_MEDICATION_TAKEN"
    const val ACTION_SNOOZE = "com.assetly.home.action.SNOOZE_MEDICATION"
    const val ACTION_OPEN_REMINDER = "com.assetly.home.action.OPEN_MEDICATION_REMINDER"

    const val EXTRA_MEDICINE_ID = "medicine_id"
    const val EXTRA_MEDICINE_NAME = "medicine_name"
    const val EXTRA_BODY = "body"
    const val EXTRA_SLOT_TIME = "slot_time"
    const val EXTRA_NOTIFICATION_ID = "notification_id"
    const val EXTRA_IS_TEST = "is_test"
    const val EXTRA_IS_SNOOZE = "is_snooze"

    private const val PREFS_NAME = "assetly_medication_reminders"
    private const val KEY_SCHEDULES_JSON = "schedules_json"
    private const val KEY_REGISTERED_IDS = "registered_ids"
    private const val KEY_PENDING_DOSES_JSON = "pending_doses_json"
    private const val REQUEST_CODE_OFFSET_TAKE = 100000
    private const val REQUEST_CODE_OFFSET_SNOOZE = 200000
    private const val REQUEST_CODE_OFFSET_CONTENT = 300000
    private const val SNOOZE_ID_OFFSET = 900000
    private const val TEST_NOTIFICATION_ID = 999991

    @Volatile
    var onDoseRecordedListener: ((String) -> Unit)? = null

    data class SyncReport(
        val scheduledCount: Int,
        val exactAllowed: Boolean,
        val nextTriggerMillis: Long?,
    )

    data class MedicinePlan(
        val id: String,
        val name: String,
        val body: String,
        val dosageInstructions: String,
        val slots: List<String>,
        val frequencyType: String,
        val frequencyDays: Int,
        val weekDays: List<Int>,
        val durationStart: String,
        val durationEnd: String,
    )

    fun stableNotificationId(medicineId: String, slotIndex: Int): Int {
        // Deterministic 32-bit FNV-1a hash so IDs stay identical across restarts.
        var hash = 0x811c9dc5.toInt()
        for (byte in medicineId.toByteArray(Charsets.UTF_8)) {
            hash = hash xor (byte.toInt() and 0xff)
            hash *= 0x01000193
        }
        val bucket = (hash and 0x7fffffff) % 9000
        return 1000 + bucket * 10 + (slotIndex.coerceIn(0, 9))
    }

    fun snoozeNotificationId(medicineId: String): Int =
        SNOOZE_ID_OFFSET + (stableNotificationId(medicineId, 0) % 90000)

    fun ensureChannel(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = context.getSystemService(NotificationManager::class.java) ?: return
        if (manager.getNotificationChannel(CHANNEL_ID) != null) return
        val soundUri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
        val audioAttrs = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ALARM)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
        val channel = NotificationChannel(
            CHANNEL_ID,
            CHANNEL_NAME,
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = CHANNEL_DESC
            enableVibration(true)
            vibrationPattern = longArrayOf(0, 280, 160, 280)
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            setSound(soundUri, audioAttrs)
            setShowBadge(true)
        }
        manager.createNotificationChannel(channel)
    }

    fun canScheduleExactAlarms(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return true
        val alarmManager = context.getSystemService(AlarmManager::class.java) ?: return false
        return alarmManager.canScheduleExactAlarms()
    }

    fun canPostPromotedNotifications(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < 36) return false
        val manager = context.getSystemService(NotificationManager::class.java) ?: return false
        return manager.canPostPromotedNotifications()
    }

    fun syncSchedules(context: Context, rawPlans: List<Map<String, Any?>>): SyncReport {
        val plans = rawPlans.mapNotNull(::parsePlan)
        savePlans(context, plans)
        return rescheduleStoredPlans(context)
    }

    fun rescheduleStoredPlans(
        context: Context,
        justFiredMedicineId: String? = null,
        justFiredSlot: String? = null,
    ): SyncReport {
        ensureChannel(context)
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val oldIds = prefs.getStringSet(KEY_REGISTERED_IDS, emptySet())
            ?.mapNotNull { it.toIntOrNull() }
            ?: emptyList()
        for (id in oldIds) {
            cancelAlarmById(context, id)
        }

        val plans = loadPlans(context)
        val exact = canScheduleExactAlarms(context)
        val now = LocalDateTime.now()
        val registeredIds = mutableSetOf<String>()
        var scheduledCount = 0
        var earliestMillis: Long? = null

        for (plan in plans) {
            if (plan.frequencyType == "as_needed") continue
            for ((index, slot) in plan.slots.take(10).withIndex()) {
                // Guard against AlarmManager firing a few milliseconds before HH:mm:00.
                val referenceNow = if (
                    plan.id == justFiredMedicineId && slot == justFiredSlot
                ) {
                    now.plusSeconds(90)
                } else {
                    now
                }
                val triggerMillis = computeNextTriggerMillis(plan, slot, referenceNow) ?: continue
                val notificationId = stableNotificationId(plan.id, index)
                scheduleAlarm(
                    context = context,
                    notificationId = notificationId,
                    triggerAtMillis = triggerMillis,
                    medicineId = plan.id,
                    medicineName = plan.name,
                    body = plan.body,
                    slotTime = slot,
                    isTest = false,
                    isSnooze = false,
                )
                registeredIds.add(notificationId.toString())
                scheduledCount++
                if (earliestMillis == null || triggerMillis < earliestMillis) {
                    earliestMillis = triggerMillis
                }
            }
        }

        prefs.edit().putStringSet(KEY_REGISTERED_IDS, registeredIds).apply()
        return SyncReport(
            scheduledCount = scheduledCount,
            exactAllowed = exact,
            nextTriggerMillis = earliestMillis,
        )
    }

    fun formatClockTime(millis: Long): String {
        val dt = Instant.ofEpochMilli(millis).atZone(ZoneId.systemDefault()).toLocalDateTime()
        return String.format("%02d:%02d", dt.hour, dt.minute)
    }

    fun scheduleSnooze(
        context: Context,
        medicineId: String,
        medicineName: String,
        body: String,
        slotTime: String,
        delayMinutes: Long = 5,
        delaySeconds: Long? = null,
        isTest: Boolean = false,
    ): Boolean {
        ensureChannel(context)
        val notificationId = snoozeNotificationId(medicineId)
        val delayMs = delaySeconds?.coerceAtLeast(1)?.times(1000L)
            ?: (delayMinutes.coerceAtLeast(1) * 60_000L)
        val triggerMillis = System.currentTimeMillis() + delayMs
        val targetSlotTime = formatClockTime(triggerMillis)
        scheduleAlarm(
            context = context,
            notificationId = notificationId,
            triggerAtMillis = triggerMillis,
            medicineId = medicineId,
            medicineName = medicineName,
            body = body,
            slotTime = targetSlotTime,
            isTest = isTest,
            isSnooze = true,
        )
        return true
    }

    fun scheduleTestReminder(
        context: Context,
        delaySeconds: Int = 5,
        medicineId: String = "test-reminder",
        medicineName: String = "测试服药提醒",
        body: String = "这是一条测试提醒，确认通知、闹钟与实况卡片链路正常",
        slotTime: String = "",
    ): Long {
        ensureChannel(context)
        val now = LocalDateTime.now()
        val resolvedSlot = slotTime.ifBlank {
            String.format("%02d:%02d", now.hour, now.minute)
        }
        val triggerMillis = System.currentTimeMillis() + delaySeconds.coerceAtLeast(1) * 1000L
        scheduleAlarm(
            context = context,
            notificationId = TEST_NOTIFICATION_ID,
            triggerAtMillis = triggerMillis,
            medicineId = medicineId,
            medicineName = medicineName,
            body = body,
            slotTime = resolvedSlot,
            isTest = true,
            isSnooze = false,
        )
        return triggerMillis
    }

    fun cancelNotification(context: Context, notificationId: Int) {
        val manager = context.getSystemService(NotificationManager::class.java) ?: return
        manager.cancel(notificationId)
    }

    fun cancelMedicineNotifications(context: Context, medicineId: String) {
        val manager = context.getSystemService(NotificationManager::class.java) ?: return
        for (i in 0 until 10) {
            val id = stableNotificationId(medicineId, i)
            manager.cancel(id)
        }
        manager.cancel(snoozeNotificationId(medicineId))
    }

    fun scheduledCount(context: Context): Int {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getStringSet(KEY_REGISTERED_IDS, emptySet())?.size ?: 0
    }

    fun enqueuePendingDose(
        context: Context,
        medicineId: String,
        slotTime: String = "",
    ) {
        if (medicineId.isBlank() || medicineId == "test-reminder") return
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val array = try {
            JSONArray(prefs.getString(KEY_PENDING_DOSES_JSON, "[]") ?: "[]")
        } catch (_: Exception) {
            JSONArray()
        }
        array.put(
            JSONObject().apply {
                put("medicineId", medicineId)
                put("slotTime", slotTime)
                put("takenAt", System.currentTimeMillis())
            },
        )
        prefs.edit().putString(KEY_PENDING_DOSES_JSON, array.toString()).apply()
        onDoseRecordedListener?.invoke(medicineId)
    }

    fun consumePendingDoses(context: Context): List<Map<String, String>> {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val raw = prefs.getString(KEY_PENDING_DOSES_JSON, null) ?: return emptyList()
        prefs.edit().remove(KEY_PENDING_DOSES_JSON).apply()
        val result = mutableListOf<Map<String, String>>()
        try {
            val array = JSONArray(raw)
            for (i in 0 until array.length()) {
                val obj = array.optJSONObject(i) ?: continue
                val id = obj.optString("medicineId").orEmpty()
                val slot = obj.optString("slotTime").orEmpty()
                if (id.isNotBlank()) {
                    result.add(mapOf("medicineId" to id, "slotTime" to slot))
                }
            }
        } catch (_: Exception) {
            return emptyList()
        }
        return result
    }

    internal fun showReminderNotification(
        context: Context,
        notificationId: Int,
        medicineId: String,
        medicineName: String,
        body: String,
        slotTime: String,
        isTest: Boolean,
        isSnooze: Boolean,
    ) {
        ensureChannel(context)
        val manager = context.getSystemService(NotificationManager::class.java) ?: return

        val openIntent = Intent(context, MainActivity::class.java).apply {
            action = ACTION_OPEN_REMINDER
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra(EXTRA_MEDICINE_ID, medicineId)
            putExtra(EXTRA_MEDICINE_NAME, medicineName)
            putExtra(EXTRA_BODY, body)
            putExtra(EXTRA_SLOT_TIME, slotTime)
            putExtra(EXTRA_NOTIFICATION_ID, notificationId)
            putExtra(EXTRA_IS_TEST, isTest)
        }
        val contentPendingIntent = PendingIntent.getActivity(
            context,
            REQUEST_CODE_OFFSET_CONTENT + (notificationId % 90000),
            openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val takeIntent = Intent(context, MedicationActionReceiver::class.java).apply {
            action = ACTION_MARK_TAKEN
            putExtra(EXTRA_MEDICINE_ID, medicineId)
            putExtra(EXTRA_MEDICINE_NAME, medicineName)
            putExtra(EXTRA_SLOT_TIME, slotTime)
            putExtra(EXTRA_NOTIFICATION_ID, notificationId)
            putExtra(EXTRA_IS_TEST, isTest)
        }
        val takePendingIntent = PendingIntent.getBroadcast(
            context,
            REQUEST_CODE_OFFSET_TAKE + (notificationId % 90000),
            takeIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val snoozeIntent = Intent(context, MedicationActionReceiver::class.java).apply {
            action = ACTION_SNOOZE
            putExtra(EXTRA_MEDICINE_ID, medicineId)
            putExtra(EXTRA_MEDICINE_NAME, medicineName)
            putExtra(EXTRA_BODY, body)
            putExtra(EXTRA_SLOT_TIME, slotTime)
            putExtra(EXTRA_NOTIFICATION_ID, notificationId)
            putExtra(EXTRA_IS_TEST, isTest)
        }
        val snoozePendingIntent = PendingIntent.getBroadcast(
            context,
            REQUEST_CODE_OFFSET_SNOOZE + (notificationId % 90000),
            snoozeIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val title = when {
            isTest -> "测试提醒 · $medicineName"
            isSnooze -> "稍后提醒 · $medicineName"
            else -> "用药提醒 · $medicineName"
        }
        val detailedText = if (slotTime.isNotBlank()) {
            "计划时间 $slotTime · $body"
        } else {
            body
        }

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }

        builder
            .setSmallIcon(R.drawable.ic_stat_medication)
            .setContentTitle(title)
            .setContentText(detailedText)
            .setStyle(Notification.BigTextStyle().bigText(detailedText))
            .setContentIntent(contentPendingIntent)
            .setCategory(Notification.CATEGORY_REMINDER)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setShowWhen(true)
            .setWhen(System.currentTimeMillis())
            .setAutoCancel(false)
            .setOngoing(true)
            .addAction(
                Notification.Action.Builder(
                    null,
                    if (isTest) "知道了" else "已服用",
                    takePendingIntent,
                ).build(),
            )
            .addAction(
                Notification.Action.Builder(
                    null,
                    "5分钟后",
                    snoozePendingIntent,
                ).build(),
            )

        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            @Suppress("DEPRECATION")
            builder.setPriority(Notification.PRIORITY_HIGH)
        }

        // Android 16 (API 36+) native Live Updates (Promoted Ongoing Notification).
        // Supported systems (Pixel, HyperOS 3+, ColorOS 16+, OriginOS 6+) elevate this
        // into a status-bar pill / island chip without proprietary OEM whitelists.
        if (Build.VERSION.SDK_INT >= 36) {
            val promotedExtras = Bundle().apply {
                putBoolean("android.requestPromotedOngoing", true)
            }
            builder.addExtras(promotedExtras)
            val chipLabel = if (slotTime.isNotBlank()) "服药 $slotTime" else "待服药"
            builder.setShortCriticalText(chipLabel)
        }

        manager.notify(notificationId, builder.build())
    }

    private fun scheduleAlarm(
        context: Context,
        notificationId: Int,
        triggerAtMillis: Long,
        medicineId: String,
        medicineName: String,
        body: String,
        slotTime: String,
        isTest: Boolean,
        isSnooze: Boolean,
    ) {
        val alarmManager = context.getSystemService(AlarmManager::class.java) ?: return
        val fireIntent = Intent(context, MedicationReminderReceiver::class.java).apply {
            action = ACTION_FIRE_REMINDER
            putExtra(EXTRA_NOTIFICATION_ID, notificationId)
            putExtra(EXTRA_MEDICINE_ID, medicineId)
            putExtra(EXTRA_MEDICINE_NAME, medicineName)
            putExtra(EXTRA_BODY, body)
            putExtra(EXTRA_SLOT_TIME, slotTime)
            putExtra(EXTRA_IS_TEST, isTest)
            putExtra(EXTRA_IS_SNOOZE, isSnooze)
        }
        val operation = PendingIntent.getBroadcast(
            context,
            notificationId,
            fireIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val showIntent = PendingIntent.getActivity(
            context,
            REQUEST_CODE_OFFSET_CONTENT + (notificationId % 90000),
            Intent(context, MainActivity::class.java).apply {
                action = ACTION_OPEN_REMINDER
                putExtra(EXTRA_MEDICINE_ID, medicineId)
                putExtra(EXTRA_SLOT_TIME, slotTime)
            },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        if (canScheduleExactAlarms(context)) {
            try {
                // setAlarmClock has the highest Doze/OEM wake-up priority on Android.
                alarmManager.setAlarmClock(
                    AlarmManager.AlarmClockInfo(triggerAtMillis, showIntent),
                    operation,
                )
                return
            } catch (_: SecurityException) {
                // Fall back to inexact alarm if revoked concurrently.
            }
        }
        alarmManager.setAndAllowWhileIdle(
            AlarmManager.RTC_WAKEUP,
            triggerAtMillis,
            operation,
        )
    }

    private fun cancelAlarmById(context: Context, notificationId: Int) {
        val alarmManager = context.getSystemService(AlarmManager::class.java) ?: return
        val fireIntent = Intent(context, MedicationReminderReceiver::class.java).apply {
            action = ACTION_FIRE_REMINDER
        }
        val existing = PendingIntent.getBroadcast(
            context,
            notificationId,
            fireIntent,
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
        )
        if (existing != null) {
            alarmManager.cancel(existing)
            existing.cancel()
        }
    }

    private fun computeNextTriggerMillis(
        plan: MedicinePlan,
        slot: String,
        now: LocalDateTime,
    ): Long? {
        val parts = slot.split(":")
        if (parts.size != 2) return null
        val hour = parts[0].trim().toIntOrNull() ?: return null
        val minute = parts[1].trim().toIntOrNull() ?: return null
        if (hour !in 0..23 || minute !in 0..59) return null

        val startDate = parseDate(plan.durationStart)
        val endDate = parseDate(plan.durationEnd)
        val today = now.toLocalDate()
        if (endDate != null && today.isAfter(endDate)) return null

        var candidateDate = if (startDate != null && startDate.isAfter(today)) startDate else today
        if (candidateDate == today) {
            val todayFire = candidateDate.atTime(hour, minute)
            if (!todayFire.isAfter(now)) {
                candidateDate = candidateDate.plusDays(1)
            }
        }

        // Advance candidateDate up to 366 days to satisfy weekly or interval rules.
        for (offset in 0..366) {
            val date = candidateDate.plusDays(offset.toLong())
            if (endDate != null && date.isAfter(endDate)) return null
            if (matchesFrequency(plan, startDate, date)) {
                return date.atTime(hour, minute)
                    .atZone(ZoneId.systemDefault())
                    .toInstant()
                    .toEpochMilli()
            }
        }
        return null
    }

    private fun matchesFrequency(
        plan: MedicinePlan,
        startDate: LocalDate?,
        date: LocalDate,
    ): Boolean = when (plan.frequencyType) {
        "weekly" -> {
            if (plan.weekDays.isEmpty()) {
                true
            } else {
                val dow = date.dayOfWeek.value // Monday=1 .. Sunday=7
                plan.weekDays.contains(dow) || (dow == DayOfWeek.SUNDAY.value && plan.weekDays.contains(0))
            }
        }
        "interval" -> {
            val step = plan.frequencyDays.coerceAtLeast(1)
            if (startDate == null || step == 1) {
                true
            } else {
                val diff = ChronoUnit.DAYS.between(startDate, date)
                diff >= 0 && diff % step == 0L
            }
        }
        "as_needed" -> false
        else -> true
    }

    private fun parseDate(raw: String): LocalDate? {
        val text = raw.trim()
        if (text.length < 10) return null
        return try {
            LocalDate.parse(text.substring(0, 10))
        } catch (_: Exception) {
            null
        }
    }

    private fun parsePlan(raw: Map<String, Any?>): MedicinePlan? {
        val id = raw["id"]?.toString()?.trim().orEmpty()
        val name = raw["name"]?.toString()?.trim().orEmpty()
        if (id.isEmpty() || name.isEmpty()) return null
        val slotsRaw = raw["slots"] as? List<*> ?: emptyList<Any?>()
        val slots = slotsRaw.mapNotNull { it?.toString()?.trim()?.takeIf(String::isNotEmpty) }
        if (slots.isEmpty()) return null
        val weekDaysRaw = raw["weekDays"]?.toString().orEmpty()
        val weekDays = weekDaysRaw.split(",").mapNotNull { it.trim().toIntOrNull() }
        return MedicinePlan(
            id = id,
            name = name,
            body = raw["body"]?.toString().orEmpty(),
            dosageInstructions = raw["dosageInstructions"]?.toString().orEmpty(),
            slots = slots,
            frequencyType = raw["frequencyType"]?.toString()?.ifBlank { "daily" } ?: "daily",
            frequencyDays = (raw["frequencyDays"] as? Number)?.toInt() ?: 1,
            weekDays = weekDays,
            durationStart = raw["durationStart"]?.toString().orEmpty(),
            durationEnd = raw["durationEnd"]?.toString().orEmpty(),
        )
    }

    private fun savePlans(context: Context, plans: List<MedicinePlan>) {
        val array = JSONArray()
        for (plan in plans) {
            array.put(
                JSONObject().apply {
                    put("id", plan.id)
                    put("name", plan.name)
                    put("body", plan.body)
                    put("dosageInstructions", plan.dosageInstructions)
                    put("slots", JSONArray(plan.slots))
                    put("frequencyType", plan.frequencyType)
                    put("frequencyDays", plan.frequencyDays)
                    put("weekDays", plan.weekDays.joinToString(","))
                    put("durationStart", plan.durationStart)
                    put("durationEnd", plan.durationEnd)
                },
            )
        }
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_SCHEDULES_JSON, array.toString())
            .apply()
    }

    fun loadPlans(context: Context): List<MedicinePlan> {
        val raw = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .getString(KEY_SCHEDULES_JSON, null) ?: return emptyList()
        val result = mutableListOf<MedicinePlan>()
        try {
            val array = JSONArray(raw)
            for (i in 0 until array.length()) {
                val obj = array.optJSONObject(i) ?: continue
                val slotsArray = obj.optJSONArray("slots") ?: continue
                val slots = mutableListOf<String>()
                for (j in 0 until slotsArray.length()) {
                    val s = slotsArray.optString(j).trim()
                    if (s.isNotEmpty()) slots.add(s)
                }
                if (slots.isEmpty()) continue
                val weekDays = obj.optString("weekDays")
                    .split(",")
                    .mapNotNull { it.trim().toIntOrNull() }
                result.add(
                    MedicinePlan(
                        id = obj.optString("id"),
                        name = obj.optString("name"),
                        body = obj.optString("body"),
                        dosageInstructions = obj.optString("dosageInstructions"),
                        slots = slots,
                        frequencyType = obj.optString("frequencyType", "daily"),
                        frequencyDays = obj.optInt("frequencyDays", 1),
                        weekDays = weekDays,
                        durationStart = obj.optString("durationStart"),
                        durationEnd = obj.optString("durationEnd"),
                    ),
                )
            }
        } catch (_: Exception) {
            return emptyList()
        }
        return result
    }
}

class MedicationReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val powerManager = context.getSystemService(PowerManager::class.java)
        val wakeLock = try {
            powerManager?.newWakeLock(
                PowerManager.PARTIAL_WAKE_LOCK,
                "assetly:MedicationReminderWakeLock",
            )?.apply {
                setReferenceCounted(false)
                acquire(10_000L)
            }
        } catch (_: SecurityException) {
            null
        }
        try {
            when (intent.action) {
                MedicationReminderEngine.ACTION_FIRE_REMINDER -> {
                    val notificationId = intent.getIntExtra(
                        MedicationReminderEngine.EXTRA_NOTIFICATION_ID,
                        1001,
                    )
                    val medicineId = intent.getStringExtra(
                        MedicationReminderEngine.EXTRA_MEDICINE_ID,
                    ).orEmpty()
                    val medicineName = intent.getStringExtra(
                        MedicationReminderEngine.EXTRA_MEDICINE_NAME,
                    ).orEmpty().ifBlank { "服药提醒" }
                    val body = intent.getStringExtra(
                        MedicationReminderEngine.EXTRA_BODY,
                    ).orEmpty()
                    val slotTime = intent.getStringExtra(
                        MedicationReminderEngine.EXTRA_SLOT_TIME,
                    ).orEmpty()
                    val isTest = intent.getBooleanExtra(
                        MedicationReminderEngine.EXTRA_IS_TEST,
                        false,
                    )
                    val isSnooze = intent.getBooleanExtra(
                        MedicationReminderEngine.EXTRA_IS_SNOOZE,
                        false,
                    )

                    MedicationReminderEngine.showReminderNotification(
                        context = context,
                        notificationId = notificationId,
                        medicineId = medicineId,
                        medicineName = medicineName,
                        body = body,
                        slotTime = slotTime,
                        isTest = isTest,
                        isSnooze = isSnooze,
                    )
                    MedicationOverlayService.show(
                        context = context,
                        notificationId = notificationId,
                        medicineId = medicineId,
                        medicineName = medicineName,
                        body = body,
                        slotTime = slotTime,
                        isTest = isTest,
                    )

                    // Immediately arm the next recurring occurrence for regular plans.
                    if (!isTest && !isSnooze) {
                        MedicationReminderEngine.rescheduleStoredPlans(
                            context = context,
                            justFiredMedicineId = medicineId,
                            justFiredSlot = slotTime,
                        )
                    }
                }
                Intent.ACTION_BOOT_COMPLETED,
                Intent.ACTION_MY_PACKAGE_REPLACED,
                Intent.ACTION_TIME_CHANGED,
                Intent.ACTION_TIMEZONE_CHANGED,
                AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED,
                "android.intent.action.QUICKBOOT_POWERON",
                "com.htc.intent.action.QUICKBOOT_POWERON" -> {
                    MedicationReminderEngine.rescheduleStoredPlans(context)
                }
            }
        } finally {
            try {
                if (wakeLock?.isHeld == true) wakeLock.release()
            } catch (_: Exception) {}
        }
    }
}

class MedicationActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val notificationId = intent.getIntExtra(
            MedicationReminderEngine.EXTRA_NOTIFICATION_ID,
            -1,
        )
        val medicineId = intent.getStringExtra(
            MedicationReminderEngine.EXTRA_MEDICINE_ID,
        ).orEmpty()
        val medicineName = intent.getStringExtra(
            MedicationReminderEngine.EXTRA_MEDICINE_NAME,
        ).orEmpty()
        val body = intent.getStringExtra(
            MedicationReminderEngine.EXTRA_BODY,
        ).orEmpty()
        val slotTime = intent.getStringExtra(
            MedicationReminderEngine.EXTRA_SLOT_TIME,
        ).orEmpty()
        val isTest = intent.getBooleanExtra(
            MedicationReminderEngine.EXTRA_IS_TEST,
            false,
        )

        if (notificationId != -1) {
            MedicationReminderEngine.cancelNotification(context, notificationId)
        }
        MedicationOverlayService.dismiss(context)

        when (intent.action) {
            MedicationReminderEngine.ACTION_MARK_TAKEN -> {
                if (!isTest && medicineId.isNotBlank()) {
                    MedicationReminderEngine.enqueuePendingDose(
                        context = context,
                        medicineId = medicineId,
                        slotTime = slotTime,
                    )
                }
            }
            MedicationReminderEngine.ACTION_SNOOZE -> {
                if (medicineId.isNotBlank()) {
                    if (isTest) {
                        MedicationReminderEngine.scheduleSnooze(
                            context = context,
                            medicineId = medicineId,
                            medicineName = medicineName.ifBlank { "测试服药提醒" },
                            body = body,
                            slotTime = slotTime,
                            delaySeconds = 10,
                            isTest = true,
                        )
                        Toast.makeText(
                            context.applicationContext,
                            "测试稍后提醒：10 秒后将再次提醒",
                            Toast.LENGTH_SHORT,
                        ).show()
                    } else {
                        val triggerMillis = System.currentTimeMillis() + 5 * 60_000L
                        MedicationReminderEngine.scheduleSnooze(
                            context = context,
                            medicineId = medicineId,
                            medicineName = medicineName.ifBlank { "服药提醒" },
                            body = body,
                            slotTime = slotTime,
                            delayMinutes = 5,
                            isTest = false,
                        )
                        val targetTime = MedicationReminderEngine.formatClockTime(triggerMillis)
                        Toast.makeText(
                            context.applicationContext,
                            "已推迟，将在 $targetTime（5 分钟后）再次提醒",
                            Toast.LENGTH_SHORT,
                        ).show()
                    }
                }
            }
        }
    }
}
