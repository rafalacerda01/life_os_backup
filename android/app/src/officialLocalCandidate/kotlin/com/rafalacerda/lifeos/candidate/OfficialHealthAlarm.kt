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
import android.util.Log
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
        val phase: AlarmPhase = AlarmPhase.ARMING,
        val retired: String? = null,
    )

    fun status(id: String): Map<String, Any?> {
        requireId(id)
        val entry = load()[id]
        val active = entry?.takeUnless { it.phase == AlarmPhase.CANCELLED }
        val permitted = allowed()
        return mapOf(
            "minute" to active?.minute,
            "armed" to (active != null && permitted && alarmConfirmed(active.phase,
                active.due > System.currentTimeMillis(), pending(active.token, PendingIntent.FLAG_NO_CREATE) != null)),
            "phase" to (entry?.phase?.name ?: "DISABLED"),
            "allowed" to permitted,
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
        if (old?.phase == AlarmPhase.CANCELLED) finishCancellation(entries, old)
        else if (old != null) cleanRetired(old)
        val previous = entries[id]
        val next = next(id, minute, expires, previous?.lastDate) ?: throw StartupDenied("HEALTH_REMINDER_EXPIRED")
        reconcile(entries, next.copy(retired = previous?.token))
        return true
    }

    fun cancel(id: String) {
        requireId(id)
        val entries = load()
        val entry = entries[id]
        if (entry == null) {
            notifications.cancel(id, NOTIFICATION_ID)
            return
        }
        val cancelled = entry.copy(phase = AlarmPhase.CANCELLED)
        entries[id] = cancelled
        save(entries)
        finishCancellation(entries, cancelled)
    }

    fun restore(clockChanged: Boolean): Boolean {
        val entries = load()
        val now = System.currentTimeMillis()
        val zone = ZoneId.systemDefault()
        var reclaimed = false
        for (old in entries.values.toList()) {
            if (old.phase == AlarmPhase.CANCELLED || (old.expires != null && old.expires <= now)) {
                entries[old.id] = old.copy(phase = AlarmPhase.CANCELLED)
                save(entries)
                finishCancellation(entries, old)
                continue
            }
            val replace = clockChanged || old.zone != zone.id ||
                (old.due <= now && !canRecoverMissedAlarm(old.phase, old.due, now, zone))
            if (!allowed()) {
                disarm(old.token)
                cleanRetired(old)
                entries[old.id] = old.copy(phase = AlarmPhase.FAILED, retired = null)
                save(entries)
                notifications.cancel(old.id, NOTIFICATION_ID)
            } else if (replace) {
                val next = next(old.id, old.minute, old.expires, old.lastDate)
                if (next == null) {
                    entries[old.id] = old.copy(phase = AlarmPhase.CANCELLED)
                    save(entries)
                    finishCancellation(entries, old)
                } else {
                    cleanRetired(old)
                    reconcile(entries, next.copy(retired = old.token))
                    reclaimed = true
                }
            } else {
                reconcile(entries, old)
                reclaimed = true
            }
        }
        return reclaimed
    }

    fun deliver(intent: Intent): Boolean {
        val id = intent.getStringExtra("id") ?: throw StartupDenied("HEALTH_REMINDER_STALE")
        requireId(id)
        val entries = load()
        val current = entries[id] ?: throw StartupDenied("HEALTH_REMINDER_STALE")
        val now = System.currentTimeMillis()
        if (current.phase == AlarmPhase.CANCELLED || current.phase == AlarmPhase.FAILED ||
            intent.data != uri(current.token) || intent.getStringExtra("namespace") != state.namespace ||
            intent.getLongExtra("epoch", -1) != state.epoch || intent.getLongExtra("due", -1) != current.due ||
            current.zone != ZoneId.systemDefault().id || now < current.due
        ) throw StartupDenied("HEALTH_REMINDER_STALE")

        val zone = ZoneId.of(current.zone)
        val dueDate = Instant.ofEpochMilli(current.due).atZone(zone).toLocalDate()
        val today = Instant.ofEpochMilli(now).atZone(zone).toLocalDate()
        val following = next(id, current.minute, current.expires, dueDate.toEpochDay())
        return consumeAlarm(
            advance = {
                if (following == null) entries.remove(id) else entries[id] = following
                save(entries)
                Log.i(STARTUP_LOG, "HEALTH_OCCURRENCE_CONSUMED")
            },
            post = {
                if (dueDate != today || (current.expires != null && now >= current.expires) || !allowed()) {
                    false
                } else {
                    try {
                        postNotification(id)
                        Log.i(STARTUP_LOG, "HEALTH_NOTIFICATION_POST_ACCEPTED")
                        true
                    } catch (_: RuntimeException) {
                        Log.i(STARTUP_LOG, "HEALTH_NOTIFICATION_POST_FAILED")
                        false
                    }
                }
            },
            finish = { published ->
                // A failure retiring an old operation must not prevent publishing the due one.
                // Its replacement uses the same notification tag, so preserve a successful post.
                try {
                    disarm(current.token)
                    if (published) current.retired?.let { disarm(it) } else cleanRetired(current)
                } catch (_: RuntimeException) {
                    Log.i(STARTUP_LOG, "HEALTH_ALARM_RETIREMENT_PENDING")
                }
                try {
                    if (following != null && allowed()) reconcile(entries, following)
                } catch (_: Exception) {
                    Log.i(STARTUP_LOG, "HEALTH_RECURRENCE_PENDING")
                }
            },
        )
    }

    private fun postNotification(id: String) {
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
    }

    private fun finishCancellation(entries: MutableMap<String, Entry>, entry: Entry) {
        disarm(entry.token)
        cleanRetired(entry)
        notifications.cancel(entry.id, NOTIFICATION_ID)
        entries.remove(entry.id)
        save(entries)
    }

    private fun cleanRetired(entry: Entry) {
        entry.retired?.let { token ->
            disarm(token)
            notifications.cancel(entry.id, NOTIFICATION_ID)
        }
    }

    private fun reconcile(entries: MutableMap<String, Entry>, entry: Entry) {
        confirmAlarm(persist = { phase ->
            entries[entry.id] = entry.copy(phase = phase, retired = entry.retired.takeUnless { phase == AlarmPhase.CONFIRMED })
            save(entries)
        }, arm = {
            cleanRetired(entry)
            arm(entry)
        })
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
        val entries = if (record.exists()) parseRecord() else linkedMapOf()
        fence.discardUnpublishedAlarmRecord(staging)
        return entries
    }

    private fun parseRecord(): MutableMap<String, Entry> {
        if (record.canonicalFile != record.absoluteFile || !record.isFile || record.length() !in 1..16384) invalid()
        val json = JSONObject(record.readText())
        val version = json.opt("version")
        if (json.length() != 4 || version !in setOf(1, 2)) invalid()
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
            if (item.length() != (if (version == 1) 7 else 9) || !ID.matches(id) || !ID.matches(token) || id in result || minute !in 0..1439 ||
                due < 1 || (expires != null && due >= expires) || zone.length > 64 ||
                (lastDate != null && lastDate !in -365000L..365000L)
            ) invalid()
            ZoneId.of(zone)
            val phase = if (version == 1) AlarmPhase.ARMING else
                AlarmPhase.entries.singleOrNull { it.name == item.opt("phase") } ?: invalid()
            val retired = if (version == 1 || item.get("retired") === JSONObject.NULL) null else
                item.opt("retired") as? String ?: invalid()
            if (retired != null && (!ID.matches(retired) || retired == token)) invalid()
            result[id] = Entry(id, minute, expires, token, due, zone, lastDate, phase, retired)
        }
        return result
    }

    private fun save(entries: Map<String, Entry>) {
        val items = JSONArray()
        entries.values.forEach { entry -> items.put(JSONObject().put("id", entry.id).put("minute", entry.minute)
            .put("expires", entry.expires ?: JSONObject.NULL).put("token", entry.token).put("due", entry.due)
            .put("zone", entry.zone).put("lastDate", entry.lastDate ?: JSONObject.NULL)
            .put("phase", entry.phase.name).put("retired", entry.retired ?: JSONObject.NULL)) }
        fence.writeRecord(record, staging, JSONObject().put("version", 2)
            .put("namespace", state.namespace).put("epoch", state.epoch).put("entries", items))
    }

    private fun uri(token: String) = Uri.parse("lifeos-candidate://health-reminder/$token")

    private fun pending(token: String, flags: Int, entry: Entry? = null) = PendingIntent.getBroadcast(
        context, NOTIFICATION_ID, Intent(context, OfficialTaskAlarmReceiver::class.java).setAction(HEALTH_DELIVERY)
            .setData(uri(token)).also {
                if (entry != null) it.putExtra("id", entry.id).putExtra("namespace", state.namespace)
                    .putExtra("epoch", state.epoch).putExtra("due", entry.due)
            }, flags or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun disarm(token: String) {
        pending(token, PendingIntent.FLAG_NO_CREATE)?.let {
            alarms.cancel(it)
            it.cancel()
        }
    }

    private fun arm(entry: Entry) {
        val operation = checkNotNull(pending(entry.token, PendingIntent.FLAG_UPDATE_CURRENT, entry))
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
        // Thirty medication slots and two optional cycle slots. Free quotas still live in Dart.
        const val MAX_ENTRIES = 32
        const val CHANNEL = "official_local_private_reminder"
        const val NOTIFICATION_ID = 22002
    }
}
