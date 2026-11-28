package com.rafalacerda.lifeos.candidate

import android.app.AlarmManager
import android.app.Application
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Process
import android.util.Log
import org.json.JSONObject
import java.io.File
import java.time.Instant
import java.time.LocalDate
import java.time.LocalTime
import java.time.ZoneId
import java.util.UUID
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicBoolean

private const val DELIVERY = "com.rafalacerda.lifeos.candidate.DELIVER_TASK_REMINDER"
private const val CHANNEL = "official_local_task_reminder"
private const val NOTIFICATION_ID = 22001

/** Only the candidate's own reminder record is writable by the native worker. */
internal class OfficialTaskAlarm(
    private val context: Context,
    private val fence: OfficialStartupFence,
    private val state: OfficialStartupFence.Admission,
) {
    private val record = File(fence.root, "reminder.json")
    private val pending = File(fence.root, "reminder.pending")
    private val alarms get() = context.getSystemService(AlarmManager::class.java)
    private val notifications get() = context.getSystemService(NotificationManager::class.java)

    private data class Schedule(
        val minute: Int,
        val token: String,
        val due: Long,
        val zone: String?,
        val lastDate: Long?,
        val phase: AlarmPhase = AlarmPhase.ARMING,
        val retired: String? = null,
    )

    fun status(): Map<String, Any?> {
        val schedule = load()
        val active = schedule?.takeUnless { it.phase == AlarmPhase.CANCELLED }
        val confirmed = active != null && notifications.areNotificationsEnabled() &&
            alarmConfirmed(active.phase, active.due > System.currentTimeMillis(),
                operation(active.token, PendingIntent.FLAG_NO_CREATE) != null)
        return mapOf("minute" to active?.minute?.takeIf { confirmed },
            "needsRecovery" to (schedule != null && !confirmed),
            "phase" to (schedule?.phase?.name ?: "DISABLED"))
    }

    fun create(minute: Int): Boolean {
        if (minute !in 0..1439) throw StartupDenied("INVALID_MINUTE")
        if (!notifications.areNotificationsEnabled()) return false
        val current = load()
        if (current?.phase == AlarmPhase.CANCELLED) finishCancellation(current)
        else if (current != null) throw StartupDenied("REMINDER_ALREADY_CONFIGURED")
        reconcile(nextSchedule(minute))
        return true
    }

    fun cancel() {
        val schedule = load()
        if (schedule == null) {
            notifications.cancel(CHANNEL, NOTIFICATION_ID)
            return
        }
        val cancelled = schedule.copy(phase = AlarmPhase.CANCELLED)
        save(cancelled)
        finishCancellation(cancelled)
    }

    fun restore(clockChanged: Boolean = false): Boolean {
        val schedule = load() ?: return false
        if (schedule.phase == AlarmPhase.CANCELLED) {
            finishCancellation(schedule)
            return false
        }
        if (!notifications.areNotificationsEnabled()) {
            disarm(schedule.token)
            cleanRetired(schedule)
            save(schedule.copy(phase = AlarmPhase.FAILED, retired = null))
            notifications.cancel(CHANNEL, NOTIFICATION_ID)
            return false
        }
        val zone = ZoneId.systemDefault()
        val now = System.currentTimeMillis()
        val recoverMissed = schedule.zone == zone.id &&
            canRecoverMissedAlarm(schedule.phase, schedule.due, now, zone)
        val current = if (clockChanged || (schedule.due <= now && !recoverMissed) ||
            (schedule.zone != null && schedule.zone != zone.id)) {
            cleanRetired(schedule)
            nextSchedule(schedule.minute, schedule.lastDate).copy(retired = schedule.token)
        } else schedule.copy(zone = zone.id)
        reconcile(current)
        return true
    }

    fun deliver(intent: Intent): Boolean {
        val schedule = load() ?: throw StartupDenied("REMINDER_NOT_REGISTERED")
        val now = Instant.now()
        if (schedule.phase == AlarmPhase.CANCELLED || schedule.phase == AlarmPhase.FAILED ||
            intent.getStringExtra("namespace") != state.namespace || intent.getLongExtra("epoch", -1) != state.epoch ||
            intent.data != uri(schedule.token) || intent.getLongExtra("due", -1) != schedule.due ||
            (schedule.zone != null && schedule.zone != ZoneId.systemDefault().id) ||
            now.toEpochMilli() < schedule.due) throw StartupDenied("STALE_REMINDER")
        val zone = ZoneId.systemDefault()
        val date = Instant.ofEpochMilli(schedule.due).atZone(zone).toLocalDate()
        val next = nextSchedule(schedule.minute, date.toEpochDay())
        return consumeAlarm(
            advance = {
                save(next)
                disarm(schedule.token)
                cleanRetired(schedule)
                Log.i(STARTUP_LOG, "TASK_OCCURRENCE_CONSUMED")
            },
            post = {
                // A failure to arm tomorrow must not suppress today's eligible occurrence.
                try { reconcile(next) } catch (_: Exception) {
                    Log.i(STARTUP_LOG, "TASK_RECURRENCE_PENDING")
                }
                if (now.atZone(zone).toLocalDate() != date || !notifications.areNotificationsEnabled()) {
                    false
                } else {
                    try {
                        postNotification()
                        Log.i(STARTUP_LOG, "TASK_NOTIFICATION_POST_ACCEPTED")
                        true
                    } catch (_: RuntimeException) {
                        Log.i(STARTUP_LOG, "TASK_NOTIFICATION_POST_FAILED")
                        false
                    }
                }
            },
        )
    }

    private fun postNotification() {
        notifications.createNotificationChannel(NotificationChannel(CHANNEL, "Lembretes de tarefas", NotificationManager.IMPORTANCE_DEFAULT))
        val open = PendingIntent.getActivity(context, NOTIFICATION_ID, Intent(context, OfficialStartupActivity::class.java), PendingIntent.FLAG_IMMUTABLE)
        val message = Notification.Builder(context, CHANNEL)
            .setSmallIcon(android.R.drawable.ic_popup_reminder)
            .setContentTitle("Life OS").setContentText("Revise suas tarefas no Life OS.")
            .setVisibility(Notification.VISIBILITY_PRIVATE).setAutoCancel(true).setContentIntent(open).build()
        notifications.notify(CHANNEL, NOTIFICATION_ID, message)
    }

    private fun finishCancellation(schedule: Schedule) {
        disarm(schedule.token)
        cleanRetired(schedule)
        notifications.cancel(CHANNEL, NOTIFICATION_ID)
        save(null)
    }

    private fun cleanRetired(schedule: Schedule) {
        schedule.retired?.let(::disarm)
    }

    private fun reconcile(schedule: Schedule) {
        confirmAlarm(persist = { phase -> save(schedule.copy(phase = phase, retired = schedule.retired.takeUnless { phase == AlarmPhase.CONFIRMED })) }, arm = {
            cleanRetired(schedule)
            val alarm = checkNotNull(operation(schedule.token, PendingIntent.FLAG_UPDATE_CURRENT, schedule.due))
            try {
                if (Build.VERSION.SDK_INT < 31 || alarms.canScheduleExactAlarms()) {
                    try {
                        alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, schedule.due, alarm)
                        return@confirmAlarm
                    } catch (error: SecurityException) {
                        if (Build.VERSION.SDK_INT < 31 || alarms.canScheduleExactAlarms()) throw error
                    }
                }
                alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, schedule.due, alarm)
            } catch (error: Exception) {
                alarm.cancel()
                throw error
            }
        })
    }

    private fun load(): Schedule? {
        val schedule = if (record.exists()) parseRecord() else null
        fence.discardUnpublishedAlarmRecord(pending)
        return schedule
    }

    private fun parseRecord(): Schedule? {
        if (record.canonicalFile != record.absoluteFile || !record.isFile || record.length() !in 1..2048) invalid()
        val data = JSONObject(record.readText())
        val version = data.opt("version")
        val epoch = number(data.opt("epoch"))
        if (version !in setOf(1, 2) || data.opt("namespace") != state.namespace || epoch != state.epoch) {
            throw StartupDenied("STALE_REMINDER")
        }
        val phase = data.opt("phase")
        if (phase == "DISABLED") {
            if (data.length() != 4) invalid()
            return null
        }
        val minute = data.opt("minute") as? Int ?: invalid()
        val token = data.opt("token") as? String ?: invalid()
        val due = number(data.opt("due"))
        if (minute !in 0..1439 || !token.matches(TOKEN_PATTERN) || due < 1) invalid()
        if (version == 1) {
            if (phase != "ACTIVE" || data.length() != 7) invalid()
            return Schedule(minute, token, due, null, null)
        }
        if (data.length() != 10) invalid()
        val zone = data.get("zone").takeUnless { it === JSONObject.NULL } as String?
        zone?.let { ZoneId.of(it) }
        val lastDate = data.get("lastDate").takeUnless { it === JSONObject.NULL }?.let(::number)
        val retired = data.get("retired").takeUnless { it === JSONObject.NULL } as String?
        if (retired != null && (!retired.matches(TOKEN_PATTERN) || retired == token)) invalid()
        if (lastDate != null && lastDate !in -365000L..365000L) invalid()
        val storedPhase = AlarmPhase.entries.singleOrNull { it.name == phase } ?: invalid()
        return Schedule(minute, token, due, zone, lastDate, storedPhase, retired)
    }

    private fun save(schedule: Schedule?) {
        val data = JSONObject().put("version", 2).put("namespace", state.namespace).put("epoch", state.epoch)
        if (schedule == null) data.put("phase", "DISABLED")
        else data.put("phase", schedule.phase.name).put("minute", schedule.minute)
            .put("token", schedule.token).put("due", schedule.due)
            .put("zone", schedule.zone ?: JSONObject.NULL).put("lastDate", schedule.lastDate ?: JSONObject.NULL)
            .put("retired", schedule.retired ?: JSONObject.NULL)
        fence.writeRecord(record, pending, data)
    }

    private fun nextSchedule(minute: Int, lastDate: Long? = null): Schedule {
        val zone = ZoneId.systemDefault()
        val now = Instant.now()
        val time = LocalTime.of(minute / 60, minute % 60)
        var day = now.atZone(zone).toLocalDate()
        if (lastDate != null && day.toEpochDay() <= lastDate) {
            day = LocalDate.ofEpochDay(lastDate).plusDays(1)
        } else if (!day.atTime(time).atZone(zone).toInstant().isAfter(now)) {
            day = day.plusDays(1)
        }
        return Schedule(minute, UUID.randomUUID().toString(), day.atTime(time).atZone(zone).toInstant().toEpochMilli(),
            zone.id, lastDate)
    }

    private fun uri(token: String) = Uri.parse("lifeos-candidate://task-reminder/$token")

    private fun operation(token: String, flags: Int, due: Long? = null): PendingIntent? = PendingIntent.getBroadcast(
        context, NOTIFICATION_ID, Intent(context, OfficialTaskAlarmReceiver::class.java).setAction(DELIVERY)
            .setData(uri(token)).putExtra("namespace", state.namespace).putExtra("epoch", state.epoch)
            .also { if (due != null) it.putExtra("due", due) }, flags or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun disarm(token: String) {
        operation(token, PendingIntent.FLAG_NO_CREATE)?.let {
            alarms.cancel(it)
            it.cancel()
        }
    }

    private fun number(value: Any?): Long = when (value) {
        is Int -> value.toLong()
        is Long -> value
        else -> invalid()
    }
    private fun invalid(): Nothing = throw StartupDenied("REMINDER_INVALID")

    private companion object {
        val TOKEN_PATTERN = Regex("[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}")
    }
}

class OfficialTaskAlarmReceiver : BroadcastReceiver() {
    companion object { private val watchdog = Executors.newSingleThreadScheduledExecutor() }

    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action ?: return
        val clockChanged = action == Intent.ACTION_TIME_CHANGED || action == Intent.ACTION_TIMEZONE_CHANGED
        val restore = action == Intent.ACTION_BOOT_COMPLETED || action == Intent.ACTION_MY_PACKAGE_REPLACED
        if (action != DELIVERY && action != HEALTH_DELIVERY && !clockChanged && !restore) return
        if (Build.VERSION.SDK_INT < 28 || Application.getProcessName() != "$OFFICIAL_PACKAGE:local_candidate_worker") return
        val completion = goAsync()
        val completed = AtomicBoolean(false)
        // The watchdog only runs in the dedicated native worker process. A timed
        // out operation must not release admission while it still has a writer.
        val timeout = watchdog.schedule({
            if (completed.compareAndSet(false, true)) {
                Log.e(STARTUP_LOG, "CALLBACK_TIMEOUT $action")
                Process.killProcess(Process.myPid())
            }
        }, 7, TimeUnit.SECONDS)
        if (!CandidateWork.submit {
            try {
                fun apply(prefix: String, work: (OfficialStartupFence, OfficialStartupFence.Admission) -> Boolean) {
                    try {
                        val fence = OfficialStartupFence(context)
                        val applied = fence.readyWork { work(fence, it) }
                        Log.i(STARTUP_LOG, "${prefix}_FINISHED $action effect=$applied")
                    } catch (error: Exception) {
                        Log.i(STARTUP_LOG, "${prefix}_DENIED $action ${(error as? StartupDenied)?.code ?: "STORAGE_UNAVAILABLE"}")
                    }
                }
                if (action == DELIVERY || restore || clockChanged) apply("CALLBACK") { fence, state ->
                    val alarm = OfficialTaskAlarm(context, fence, state)
                    if (action == DELIVERY) alarm.deliver(intent) else alarm.restore(clockChanged)
                }
                if (action == HEALTH_DELIVERY || restore || clockChanged) apply("HEALTH_CALLBACK") { fence, state ->
                    val alarm = OfficialHealthAlarm(context, fence, state)
                    if (action == HEALTH_DELIVERY) alarm.deliver(intent) else alarm.restore(clockChanged)
                }
            } finally {
                if (completed.compareAndSet(false, true)) { timeout.cancel(false); completion.finish() }
            }
        }) {
            if (completed.compareAndSet(false, true)) { timeout.cancel(false); completion.finish() }
            Log.i(STARTUP_LOG, "CALLBACK_DENIED $action WRITER_BUSY")
        }
    }
}
