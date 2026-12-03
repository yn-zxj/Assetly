package com.assetly.home

import android.Manifest
import android.content.ContentUris
import android.content.ContentValues
import android.content.Context
import android.content.pm.PackageManager
import android.provider.CalendarContract
import org.json.JSONObject
import java.time.LocalDate
import java.time.ZoneId
import java.time.ZoneOffset
import java.time.format.DateTimeFormatter
import java.util.TimeZone

/**
 * Optionally mirrors active medication schedules into the device's primary
 * writable system calendar using Android's standard [CalendarContract].
 *
 * System calendar reminders are natively surfaced on OEM live-island surfaces
 * (Xiaomi HyperOS Super Island, OPPO Fluid Cloud, vivo Atomic Island) without
 * requiring proprietary enterprise whitelists, and survive aggressive process kills.
 *
 * Only event IDs created by Assetly are tracked and updated/deleted.
 */
object MedicationCalendarSync {
    private const val PREFS_NAME = "assetly_calendar_sync"
    private const val KEY_EVENT_MAP = "event_id_map"

    fun hasCalendarPermission(context: Context): Boolean {
        val read = context.checkSelfPermission(Manifest.permission.READ_CALENDAR) ==
            PackageManager.PERMISSION_GRANTED
        val write = context.checkSelfPermission(Manifest.permission.WRITE_CALENDAR) ==
            PackageManager.PERMISSION_GRANTED
        return read && write
    }

    fun syncedEventCount(context: Context): Int = loadEventMap(context).size

    fun syncPlans(
        context: Context,
        plans: List<MedicationReminderEngine.MedicinePlan>,
    ): Int {
        if (!hasCalendarPermission(context)) return 0
        val calendarId = findPrimaryWritableCalendarId(context) ?: return 0

        val previous = loadEventMap(context).toMutableMap()
        val next = mutableMapOf<String, Long>()
        val activeKeys = mutableSetOf<String>()

        for (plan in plans) {
            if (plan.frequencyType == "as_needed") continue
            for (slot in plan.slots.take(10)) {
                val key = "${plan.id}|$slot"
                activeKeys.add(key)
                val existingEventId = previous[key]
                val eventId = upsertEvent(
                    context = context,
                    calendarId = calendarId,
                    existingEventId = existingEventId,
                    plan = plan,
                    slot = slot,
                )
                if (eventId != null) {
                    next[key] = eventId
                }
            }
        }

        // Remove events whose medicine/slot is no longer active.
        for ((key, eventId) in previous) {
            if (key !in activeKeys) {
                deleteEventById(context, eventId)
            }
        }

        saveEventMap(context, next)
        return next.size
    }

    fun clearAllSyncedEvents(context: Context): Int {
        val previous = loadEventMap(context)
        if (previous.isEmpty()) return 0
        var removed = 0
        if (hasCalendarPermission(context)) {
            for (eventId in previous.values) {
                if (deleteEventById(context, eventId)) removed++
            }
        }
        saveEventMap(context, emptyMap())
        return removed
    }

    private fun findPrimaryWritableCalendarId(context: Context): Long? {
        val projection = arrayOf(
            CalendarContract.Calendars._ID,
            CalendarContract.Calendars.IS_PRIMARY,
            CalendarContract.Calendars.CALENDAR_ACCESS_LEVEL,
            CalendarContract.Calendars.VISIBLE,
        )
        val selection = "${CalendarContract.Calendars.CALENDAR_ACCESS_LEVEL} >= ?"
        val selectionArgs = arrayOf(CalendarContract.Calendars.CAL_ACCESS_CONTRIBUTOR.toString())
        val sortOrder = "${CalendarContract.Calendars.IS_PRIMARY} DESC, ${CalendarContract.Calendars.VISIBLE} DESC, ${CalendarContract.Calendars._ID} ASC"
        return try {
            context.contentResolver.query(
                CalendarContract.Calendars.CONTENT_URI,
                projection,
                selection,
                selectionArgs,
                sortOrder,
            )?.use { cursor ->
                if (cursor.moveToFirst()) cursor.getLong(0) else null
            }
        } catch (_: SecurityException) {
            null
        } catch (_: Exception) {
            null
        }
    }

    private fun upsertEvent(
        context: Context,
        calendarId: Long,
        existingEventId: Long?,
        plan: MedicationReminderEngine.MedicinePlan,
        slot: String,
    ): Long? {
        val parts = slot.split(":")
        if (parts.size != 2) return null
        val hour = parts[0].trim().toIntOrNull() ?: return null
        val minute = parts[1].trim().toIntOrNull() ?: return null
        if (hour !in 0..23 || minute !in 0..59) return null

        val startDate = parseDate(plan.durationStart) ?: LocalDate.now()
        val endDate = parseDate(plan.durationEnd)
        if (endDate != null && LocalDate.now().isAfter(endDate)) return null

        val startMillis = startDate.atTime(hour, minute)
            .atZone(ZoneId.systemDefault())
            .toInstant()
            .toEpochMilli()
        val description = buildString {
            append("物语服药提醒")
            if (plan.dosageInstructions.isNotBlank()) {
                append("\n用法用量：")
                append(plan.dosageInstructions)
            } else if (plan.body.isNotBlank()) {
                append("\n")
                append(plan.body)
            }
        }
        val rrule = buildRRule(plan, endDate)

        val values = ContentValues().apply {
            put(CalendarContract.Events.CALENDAR_ID, calendarId)
            put(CalendarContract.Events.TITLE, plan.name)
            put(CalendarContract.Events.DESCRIPTION, description)
            put(CalendarContract.Events.DTSTART, startMillis)
            put(CalendarContract.Events.DURATION, "PT15M")
            put(CalendarContract.Events.EVENT_TIMEZONE, TimeZone.getDefault().id)
            put(CalendarContract.Events.HAS_ALARM, 1)
            if (rrule != null) {
                put(CalendarContract.Events.RRULE, rrule)
            } else {
                putNull(CalendarContract.Events.RRULE)
            }
        }

        val resolver = context.contentResolver
        if (existingEventId != null) {
            val uri = ContentUris.withAppendedId(CalendarContract.Events.CONTENT_URI, existingEventId)
            try {
                val updated = resolver.update(uri, values, null, null)
                if (updated > 0) {
                    ensureZeroMinuteReminder(context, existingEventId)
                    return existingEventId
                }
            } catch (_: Exception) {
                // Event might have been deleted manually by user; insert a fresh one.
            }
        }

        return try {
            val inserted = resolver.insert(CalendarContract.Events.CONTENT_URI, values) ?: return null
            val newId = ContentUris.parseId(inserted)
            ensureZeroMinuteReminder(context, newId)
            newId
        } catch (_: Exception) {
            null
        }
    }

    private fun ensureZeroMinuteReminder(context: Context, eventId: Long) {
        val resolver = context.contentResolver
        try {
            resolver.delete(
                CalendarContract.Reminders.CONTENT_URI,
                "${CalendarContract.Reminders.EVENT_ID} = ?",
                arrayOf(eventId.toString()),
            )
            val reminder = ContentValues().apply {
                put(CalendarContract.Reminders.EVENT_ID, eventId)
                put(CalendarContract.Reminders.MINUTES, 0)
                put(CalendarContract.Reminders.METHOD, CalendarContract.Reminders.METHOD_ALERT)
            }
            resolver.insert(CalendarContract.Reminders.CONTENT_URI, reminder)
        } catch (_: Exception) {
            // Ignore provider-specific reminder constraints.
        }
    }

    private fun deleteEventById(context: Context, eventId: Long): Boolean {
        return try {
            val uri = ContentUris.withAppendedId(CalendarContract.Events.CONTENT_URI, eventId)
            context.contentResolver.delete(uri, null, null) > 0
        } catch (_: Exception) {
            false
        }
    }

    private fun buildRRule(
        plan: MedicationReminderEngine.MedicinePlan,
        endDate: LocalDate?,
    ): String? {
        val parts = mutableListOf<String>()
        when (plan.frequencyType) {
            "weekly" -> {
                parts.add("FREQ=WEEKLY")
                if (plan.weekDays.isNotEmpty()) {
                    val byDay = plan.weekDays.mapNotNull(::toICalDay).distinct()
                    if (byDay.isNotEmpty()) parts.add("BYDAY=${byDay.joinToString(",")}")
                }
            }
            "interval" -> {
                parts.add("FREQ=DAILY")
                val step = plan.frequencyDays.coerceAtLeast(1)
                if (step > 1) parts.add("INTERVAL=$step")
            }
            "as_needed" -> return null
            else -> parts.add("FREQ=DAILY")
        }
        if (endDate != null) {
            val until = endDate.atTime(23, 59, 59)
                .atZone(ZoneId.systemDefault())
                .withZoneSameInstant(ZoneOffset.UTC)
                .format(DateTimeFormatter.ofPattern("yyyyMMdd'T'HHmmss'Z'"))
            parts.add("UNTIL=$until")
        }
        return parts.joinToString(";")
    }

    private fun toICalDay(day: Int): String? = when (day) {
        1 -> "MO"
        2 -> "TU"
        3 -> "WE"
        4 -> "TH"
        5 -> "FR"
        6 -> "SA"
        7, 0 -> "SU"
        else -> null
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

    private fun loadEventMap(context: Context): Map<String, Long> {
        val raw = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .getString(KEY_EVENT_MAP, null) ?: return emptyMap()
        val result = mutableMapOf<String, Long>()
        try {
            val obj = JSONObject(raw)
            val keys = obj.keys()
            while (keys.hasNext()) {
                val k = keys.next()
                val v = obj.optLong(k, -1L)
                if (v > 0) result[k] = v
            }
        } catch (_: Exception) {
            return emptyMap()
        }
        return result
    }

    private fun saveEventMap(context: Context, map: Map<String, Long>) {
        val obj = JSONObject()
        for ((k, v) in map) obj.put(k, v)
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_EVENT_MAP, obj.toString())
            .apply()
    }
}
