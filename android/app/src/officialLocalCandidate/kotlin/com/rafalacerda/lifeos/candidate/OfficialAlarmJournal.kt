package com.rafalacerda.lifeos.candidate

import java.time.Instant
import java.time.ZoneId

/** CONFIRMED means that AlarmManager accepted this occurrence in a completed transaction. */
internal enum class AlarmPhase {
    ARMING, CONFIRMED, FAILED, CANCELLED,
}

internal fun alarmConfirmed(phase: AlarmPhase, future: Boolean, hasOperation: Boolean) =
    phase == AlarmPhase.CONFIRMED && future && hasOperation

internal fun confirmAlarm(persist: (AlarmPhase) -> Unit, arm: () -> Unit) {
    persist(AlarmPhase.ARMING)
    try {
        arm()
    } catch (error: Exception) {
        persist(AlarmPhase.FAILED)
        throw error
    }
    persist(AlarmPhase.CONFIRMED)
}

/** Advancing the durable occurrence first allows an interrupted delivery to be missed, never replayed. */
internal fun consumeAlarm(
    advance: () -> Unit,
    post: () -> Boolean,
    finish: (Boolean) -> Unit = {},
): Boolean {
    advance()
    var published = false
    try {
        published = post()
        return published
    } finally {
        finish(published)
    }
}

private const val MISSED_OCCURRENCE_GRACE_MILLIS = 15 * 60 * 1000L

/** Only a confirmed occurrence can be recovered shortly after its original time. */
internal fun canRecoverMissedAlarm(phase: AlarmPhase, due: Long, now: Long, zone: ZoneId): Boolean {
    if (phase != AlarmPhase.CONFIRMED || due > now || due < now - MISSED_OCCURRENCE_GRACE_MILLIS) {
        return false
    }
    return Instant.ofEpochMilli(due).atZone(zone).toLocalDate() ==
        Instant.ofEpochMilli(now).atZone(zone).toLocalDate()
}
