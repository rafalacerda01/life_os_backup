package com.rafalacerda.lifeos.candidate

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.time.Instant
import java.time.LocalDate
import java.time.LocalTime
import java.time.ZoneId
import java.util.UUID

internal const val HEALTH_DELIVERY = "$OFFICIAL_PACKAGE.candidate.DELIVER_HEALTH_REMINDER"

/** Called only inside readyWork. The background process never opens Drift or reads a medication name. */
internal class OfficialHealthAlarm(
    private val context: Context,
    private val fence: OfficialStartupFence,
    private val state: OfficialStartupFence.Admission,
) {
    private val record = File(fence.root, "health-reminders.json")
    private val staging = File(fence.root, "health-reminders.pending")
    private val alarms get() = context.getSystemService(AlarmManager::class.java)
    private val notifications get() = context.getSystemService(NotificationManager::class.java)

    private data class Entry(
        val id: String,
        val minute: Int,
        val expires: Long?,
        val token: String,
        val due: Long,
        val zone: String,
        val lastDate: Long?,
    )

    fun status(id: String): Map<String, Any?> {
        requireId(id)
        val entry = load()[id]
        return mapOf(
            "minute" to entry?.minute,
            "armed" to (entry != null && entry.due > System.currentTimeMillis() && pending(entry, PendingIntent.FLAG_NO_CREATE) != null),
            "allowed" to allowed(),
            "exact" to exact(),
        )
    }

    fun schedule(id: String, minute: Int, expires: Long?): Boolean {
        requireId(id)
        if (minute !in 0..1439 || (expires != null && expires < 1)) throw StartupDenied("HEALTH_REMINDER_TIME_INVALID")
        val entries = load()
        if (!allowed()) return false
        val old = entries[id]
        if (old == null && entries.size >= MAX_ENTRIES) throw StartupDenied("HEALTH_REMINDER_LIMIT")
        val next = next(id, minute, expires, old?.lastDate) ?: throw StartupDenied("HEALTH_REMINDER_EXPIRED")
        entries[id] = next
        save(entries)
        old?.let(::disarm)
        notifications.cancel(id, NOTIFICATION_ID)
        arm(next)
        return true
    }

    fun cancel(id: String) {
        requireId(id)
        val entries = load()
        entries.remove(id)?.let {
            save(entries)
            disarm(it)
        }
        notifications.cancel(id, NOTIFICATION_ID)
    }

    fun restore(clockChanged: Boolean): Boolean {
        val entries = load()
        val now = System.currentTimeMillis()
        val zone = ZoneId.systemDefault()
        val today = Instant.ofEpochMilli(now).atZone(zone).toLocalDate()
        val replacements = entries.values.filter {
            clockChanged || it.zone != zone.id || (it.expires != null && it.expires <= now) ||
                Instant.ofEpochMilli(it.due).atZone(zone).toLocalDate().isBefore(today)
        }
        for (old in replacements) {
            val updated = next(old.id, old.minute, old.expires, old.lastDate)
            if (updated == null) entries.remove(old.id) else entries[old.id] = updated
        }
        if (replacements.isNotEmpty()) {
            save(entries)
            replacements.forEach(::disarm)
        }
        entries.values.forEach(::arm)
        return entries.isNotEmpty()
    }

    fun deliver(intent: Intent): Boolean {
        val id = intent.getStringExtra("id") ?: throw StartupDenied("HEALTH_REMINDER_STALE")
        requireId(id)
        val entries = load()
        val current = entries[id] ?: throw StartupDenied("HEALTH_REMINDER_STALE")
        val now = System.currentTimeMillis()
        if (intent.data != uri(current) || intent.getStringExtra("namespace") != state.namespace ||
            intent.getLongExtra("epoch", -1) != state.epoch || intent.getLongExtra("due", -1) != current.due ||
            current.zone != ZoneId.systemDefault().id || now < current.due
        ) throw StartupDenied("HEALTH_REMINDER_STALE")

        val zone = ZoneId.of(current.zone)
        val dueDate = Instant.ofEpochMilli(current.due).atZone(zone).toLocalDate()
        val today = Instant.ofEpochMilli(now).atZone(zone).toLocalDate()
        val following = next(id, current.minute, current.expires, dueDate.toEpochDay())
        if (following == null) entries.remove(id) else entries[id] = following
        // Persist consumption before the visible side effect. An interrupted delivery is never replayed.
        save(entries)
        disarm(current)
        following?.let(::arm)
        if (dueDate != today || (current.expires != null && now >= current.expires) || !allowed()) return false
        val channel = NotificationChannel(CHANNEL, "Lembretes privados", NotificationManager.IMPORTANCE_DEFAULT)
        channel.lockscreenVisibility = Notification.VISIBILITY_SECRET
        notifications.createNotificationChannel(channel)
        val open = PendingIntent.getActivity(context, NOTIFICATION_ID,
            Intent(context, OfficialStartupActivity::class.java), PendingIntent.FLAG_IMMUTABLE)
        val message = Notification.Builder(context, CHANNEL)
            .setSmallIcon(android.R.drawable.ic_popup_reminder)
            .setContentTitle("Life OS").setContentText("Você tem um lembrete.")
            .setVisibility(Notification.VISIBILITY_SECRET).setAutoCancel(true).setContentIntent(open).build()
        notifications.notify(id, NOTIFICATION_ID, message)
        return true
    }

    private fun allowed() = notifications.areNotificationsEnabled() &&
        notifications.getNotificationChannel(CHANNEL)?.importance != NotificationManager.IMPORTANCE_NONE

    private fun exact() = Build.VERSION.SDK_INT < 31 || alarms.canScheduleExactAlarms()

    private fun next(id: String, minute: Int, expires: Long?, lastDate: Long?): Entry? {
        val now = Instant.now()
        val zone = ZoneId.systemDefault()
        val time = LocalTime.of(minute / 60, minute % 60)
        var day = now.atZone(zone).toLocalDate()
        if (lastDate != null && day.toEpochDay() <= lastDate) {
            day = LocalDate.ofEpochDay(lastDate).plusDays(1)
        } else if (!day.atTime(time).atZone(zone).toInstant().isAfter(now)) {
            day = day.plusDays(1)
        }
        val due = day.atTime(time).atZone(zone).toInstant().toEpochMilli()
        if (expires != null && due >= expires) return null
        return Entry(id, minute, expires, UUID.randomUUID().toString(), due, zone.id, lastDate)
    }

    private fun load(): MutableMap<String, Entry> {
        if (staging.exists()) throw StartupDenied("HEALTH_REMINDER_JOURNAL_PENDING")
        if (!record.exists()) return linkedMapOf()
        if (record.canonicalFile != record.absoluteFile || !record.isFile || record.length() !in 1..8192) invalid()
        val json = JSONObject(record.readText())
        if (json.length() != 4 || json.opt("version") != 1) invalid()
        if (json.opt("namespace") != state.namespace || number(json.opt("epoch")) != state.epoch) {
            throw StartupDenied("HEALTH_REMINDER_IDENTITY_MISMATCH")
        }
        val entries = json.optJSONArray("entries") ?: invalid()
        if (entries.length() > MAX_ENTRIES) invalid()
        val result = linkedMapOf<String, Entry>()
        for (index in 0 until entries.length()) {
            val item = entries.getJSONObject(index)
            val id = item.opt("id") as? String ?: invalid()
            val token = item.opt("token") as? String ?: invalid()
            val minute = item.opt("minute") as? Int ?: invalid()
            val due = number(item.opt("due"))
            val expires = optionalNumber(item, "expires")
            val lastDate = optionalNumber(item, "lastDate")
            val zone = item.opt("zone") as? String ?: invalid()
            if (item.length() != 7 || !ID.matches(id) || !ID.matches(token) || id in result || minute !in 0..1439 ||
                due < 1 || (expires != null && due >= expires) || zone.length > 64 ||
                (lastDate != null && lastDate !in -365000L..365000L)
            ) invalid()
            ZoneId.of(zone)
            result[id] = Entry(id, minute, expires, token, due, zone, lastDate)
        }
        return result
    }

    private fun save(entries: Map<String, Entry>) {
        val items = JSONArray()
        entries.values.forEach { entry -> items.put(JSONObject().put("id", entry.id).put("minute", entry.minute)
            .put("expires", entry.expires ?: JSONObject.NULL).put("token", entry.token).put("due", entry.due)
            .put("zone", entry.zone).put("lastDate", entry.lastDate ?: JSONObject.NULL)) }
        fence.writeRecord(record, staging, JSONObject().put("version", 1)
            .put("namespace", state.namespace).put("epoch", state.epoch).put("entries", items))
    }

    private fun uri(entry: Entry) = Uri.parse("lifeos-candidate://health-reminder/${entry.token}")

    private fun pending(entry: Entry, flags: Int) = PendingIntent.getBroadcast(
        context, NOTIFICATION_ID, Intent(context, OfficialTaskAlarmReceiver::class.java).setAction(HEALTH_DELIVERY)
            .setData(uri(entry)).putExtra("id", entry.id).putExtra("namespace", state.namespace)
            .putExtra("epoch", state.epoch).putExtra("due", entry.due), flags or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun disarm(entry: Entry) {
        pending(entry, PendingIntent.FLAG_NO_CREATE)?.let {
            alarms.cancel(it)
            it.cancel()
        }
    }

    private fun arm(entry: Entry) {
        val operation = checkNotNull(pending(entry, PendingIntent.FLAG_UPDATE_CURRENT))
        try {
            if (exact()) {
                try {
                    alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, entry.due, operation)
                    return
                } catch (error: SecurityException) {
                    if (Build.VERSION.SDK_INT < 31 || exact()) throw error
                }
            }
            alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, entry.due, operation)
        } catch (error: Exception) {
            operation.cancel()
            throw error
        }
    }

    private fun requireId(id: String) {
        if (!ID.matches(id)) throw StartupDenied("HEALTH_REMINDER_ID_INVALID")
    }

    private fun number(value: Any?): Long = when (value) {
        is Int -> value.toLong()
        is Long -> value
        else -> invalid()
    }

    private fun optionalNumber(item: JSONObject, key: String): Long? =
        if (item.get(key) == JSONObject.NULL) null else number(item.get(key))

    private fun invalid(): Nothing = throw StartupDenied("HEALTH_REMINDER_RECORD_INVALID")

    private companion object {
        val ID = Regex("[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}")
        const val MAX_ENTRIES = 3
        const val CHANNEL = "official_local_private_reminder"
        const val NOTIFICATION_ID = 22002
    }
}
