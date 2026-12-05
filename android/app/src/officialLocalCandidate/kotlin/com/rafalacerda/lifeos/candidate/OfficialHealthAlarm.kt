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
import android.os.Bundle
import android.os.SystemClock
import android.util.Log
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
        if (old == null && entries.size >= OfficialHealthAlarmRecord.MAX_ENTRIES) throw StartupDenied("HEALTH_REMINDER_LIMIT")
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
        val cancelled = entry.copy(phase = AlarmPhase.CANCELLED, publication = null)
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
                entries[old.id] = old.copy(phase = AlarmPhase.CANCELLED, publication = null)
                save(entries)
                finishCancellation(entries, old)
                continue
            }
            if (old.publication != null) {
                val eligible = !clockChanged && old.zone == zone.id &&
                    healthPublicationEligible(old.due, now, old.expires, zone, isRecovery = true)
                if (old.publication == HealthPublication.FINISHED || !eligible) {
                    val finished = old.copy(publication = HealthPublication.FINISHED)
                    entries[old.id] = finished
                    save(entries)
                    finishPublication(entries, finished)
                    reclaimed = true
                } else if (allowed()) {
                    // Keep work on the receiver instead of publishing every pending entry in this loop.
                    armRecovery(old, RESTORE_DELAY_MILLIS)
                    reclaimed = true
                }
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
        val recovery = intent.data == uri(current.token, recovery = true)
        val zone = ZoneId.systemDefault()
        if (!healthCallbackMatches(
                current,
                matchesToken = recovery || intent.data == uri(current.token),
                matchesNamespace = intent.getStringExtra("namespace") == state.namespace,
                matchesEpoch = intent.getLongExtra("epoch", -1) == state.epoch,
                due = intent.getLongExtra("due", -1),
                now = now,
                zone = zone,
            )
        ) throw StartupDenied("HEALTH_REMINDER_STALE")

        var work = current
        fun persist(phase: HealthPublication) {
            val updated = work.copy(publication = phase)
            entries[updated.id] = updated
            save(entries)
            work = updated
        }

        val eligible = healthPublicationEligible(current.due, now, current.expires, zone,
            isRecovery = recovery || current.publication != null)
        if (current.publication == null) {
            if (eligible && healthPublicationEligible(current.due, now, current.expires, zone, isRecovery = true)) {
                // Register the bounded wakeup first so that a persisted intent has a way to run.
                tryArmRecovery(current)
            }
            persist(if (eligible) HealthPublication.PENDING else HealthPublication.FINISHED)
        }
        val published = processHealthPublication(
            phase = checkNotNull(work.publication),
            eligible = eligible,
            allowed = ::allowed,
            isActive = { hasActivePublication(current) },
            ensureRecovery = { tryArmRecovery(current) },
            persist = ::persist,
            post = { quiet -> postNotification(current, quiet) },
        )
        if (work.publication == HealthPublication.FINISHED) finishPublication(entries, work)
        return published
    }

    private fun hasActivePublication(entry: HealthAlarmEntry): Boolean = notifications.activeNotifications.any {
        it.tag == entry.id && it.id == NOTIFICATION_ID &&
            it.notification.extras.getString(PUBLICATION_TOKEN) == entry.token
    }

    private fun postNotification(entry: HealthAlarmEntry, quiet: Boolean): HealthPostResult {
        if (!allowed()) return HealthPostResult.PERMISSION_DENIED
        return try {
            val channel = NotificationChannel(CHANNEL, "Lembretes privados", NotificationManager.IMPORTANCE_DEFAULT)
            channel.lockscreenVisibility = Notification.VISIBILITY_SECRET
            notifications.createNotificationChannel(channel)
            val open = PendingIntent.getActivity(context, NOTIFICATION_ID,
                Intent(context, OfficialStartupActivity::class.java), PendingIntent.FLAG_IMMUTABLE)
            val message = Notification.Builder(context, CHANNEL)
                .setSmallIcon(android.R.drawable.ic_popup_reminder)
                .setContentTitle("Life OS").setContentText("Você tem um lembrete.")
                .setVisibility(Notification.VISIBILITY_SECRET).setAutoCancel(true).setContentIntent(open)
                .setExtras(Bundle().apply { putString(PUBLICATION_TOKEN, entry.token) })
            if (quiet) {
                // This explicit group has no summary. Child notifications are suppressed for alerts.
                message.setOnlyAlertOnce(true)
                message.setGroup(RECOVERY_GROUP).setGroupAlertBehavior(Notification.GROUP_ALERT_SUMMARY)
            }
            if (!allowed()) return HealthPostResult.PERMISSION_DENIED
            notifications.notify(entry.id, NOTIFICATION_ID, message.build())
            Log.i(STARTUP_LOG, "HEALTH_NOTIFICATION_POST_ACCEPTED")
            HealthPostResult.SUBMITTED
        } catch (_: RuntimeException) {
            Log.i(STARTUP_LOG, "HEALTH_NOTIFICATION_POST_UNKNOWN")
            HealthPostResult.UNKNOWN
        }
    }

    private fun finishPublication(entries: MutableMap<String, HealthAlarmEntry>, current: HealthAlarmEntry) {
        val dueDate = Instant.ofEpochMilli(current.due).atZone(ZoneId.of(current.zone)).toLocalDate()
        val following = next(current.id, current.minute, current.expires, dueDate.toEpochDay())?.copy(
            // Repeating finalization after interruption must replace the same next operation.
            token = followingHealthOccurrenceToken(current.token),
        )
        if (following == null) {
            entries.remove(current.id)
        } else if (!allowed()) {
            entries[current.id] = following
        } else {
            // Keep the completed receipt on disk until Android has accepted the next occurrence.
            arm(following)
            entries[current.id] = following.copy(phase = AlarmPhase.CONFIRMED)
        }
        save(entries)
        Log.i(STARTUP_LOG, "HEALTH_OCCURRENCE_CONSUMED")
        disarm(current.token)
        current.retired?.let { disarm(it) }
    }

    private fun finishCancellation(entries: MutableMap<String, HealthAlarmEntry>, entry: HealthAlarmEntry) {
        disarm(entry.token)
        cleanRetired(entry)
        notifications.cancel(entry.id, NOTIFICATION_ID)
        entries.remove(entry.id)
        save(entries)
    }

    private fun cleanRetired(entry: HealthAlarmEntry) {
        entry.retired?.let { token ->
            disarm(token)
            notifications.cancel(entry.id, NOTIFICATION_ID)
        }
    }

    private fun reconcile(entries: MutableMap<String, HealthAlarmEntry>, entry: HealthAlarmEntry) {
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

    private fun next(id: String, minute: Int, expires: Long?, lastDate: Long?): HealthAlarmEntry? {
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
        return HealthAlarmEntry(id, minute, expires, UUID.randomUUID().toString(), due, zone.id, lastDate)
    }

    private fun load(): MutableMap<String, HealthAlarmEntry> {
        val entries = if (record.exists()) parseRecord() else linkedMapOf()
        fence.discardUnpublishedAlarmRecord(staging)
        return entries
    }

    private fun parseRecord(): MutableMap<String, HealthAlarmEntry> {
        if (record.canonicalFile != record.absoluteFile || !record.isFile || record.length() !in 1..16384) invalid()
        return OfficialHealthAlarmRecord.decode(JSONObject(record.readText()), state.namespace, state.epoch)
    }

    private fun save(entries: Map<String, HealthAlarmEntry>) {
        fence.writeRecord(record, staging, OfficialHealthAlarmRecord.encode(entries, state.namespace, state.epoch))
    }

    private fun uri(token: String, recovery: Boolean = false): Uri {
        val destination = if (recovery) "health-recovery" else "health-reminder"
        return Uri.parse("lifeos-candidate://$destination/$token")
    }

    private fun pending(token: String, flags: Int, entry: HealthAlarmEntry? = null, recovery: Boolean = false) = PendingIntent.getBroadcast(
        context, NOTIFICATION_ID, Intent(context, OfficialTaskAlarmReceiver::class.java).setAction(HEALTH_DELIVERY)
            .setData(uri(token, recovery)).also {
                if (entry != null) it.putExtra("id", entry.id).putExtra("namespace", state.namespace)
                    .putExtra("epoch", state.epoch).putExtra("due", entry.due)
            }, flags or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun disarm(token: String) {
        for (recovery in listOf(false, true)) {
            pending(token, PendingIntent.FLAG_NO_CREATE, recovery = recovery)?.let {
                alarms.cancel(it)
                it.cancel()
            }
        }
    }

    private fun armRecovery(entry: HealthAlarmEntry, delay: Long) {
        val operation = checkNotNull(pending(entry.token, PendingIntent.FLAG_UPDATE_CURRENT, entry, recovery = true))
        try {
            alarms.setAndAllowWhileIdle(AlarmManager.ELAPSED_REALTIME_WAKEUP,
                SystemClock.elapsedRealtime() + delay, operation)
        } catch (error: RuntimeException) {
            operation.cancel()
            throw error
        }
    }

    private fun tryArmRecovery(entry: HealthAlarmEntry) {
        try {
            armRecovery(entry, RECOVERY_DELAY_MILLIS)
        } catch (_: RuntimeException) {
            // Boot and Activity reconciliation can still recover authenticated pending records.
            Log.i(STARTUP_LOG, "HEALTH_RECOVERY_WAKE_UNAVAILABLE")
        }
    }

    private fun arm(entry: HealthAlarmEntry) {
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
        if (!OfficialHealthAlarmRecord.ID.matches(id)) throw StartupDenied("HEALTH_REMINDER_ID_INVALID")
    }

    private fun invalid(): Nothing = throw StartupDenied("HEALTH_REMINDER_RECORD_INVALID")

    private companion object {
        const val RECOVERY_DELAY_MILLIS = 120_000L
        const val RESTORE_DELAY_MILLIS = 2_000L
        const val RECOVERY_GROUP = "official_private_recovery"
        const val PUBLICATION_TOKEN = "lifeos.publication_token"
        const val CHANNEL = "official_local_private_reminder"
        const val NOTIFICATION_ID = 22002
    }
}
