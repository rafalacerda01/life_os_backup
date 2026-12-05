package com.rafalacerda.lifeos.candidate

import java.time.Instant
import java.time.ZoneId
import java.util.UUID

internal enum class HealthPublication {
    PENDING, ATTEMPTED, RETRY_ATTEMPTED, FINISHED,
}

internal enum class HealthPostResult {
    SUBMITTED, PERMISSION_DENIED, UNKNOWN,
}

internal fun healthCallbackMatches(
    entry: HealthAlarmEntry,
    matchesToken: Boolean,
    matchesNamespace: Boolean,
    matchesEpoch: Boolean,
    due: Long,
    now: Long,
    zone: ZoneId,
): Boolean =
    entry.phase != AlarmPhase.CANCELLED && entry.phase != AlarmPhase.FAILED &&
        matchesToken && matchesNamespace && matchesEpoch &&
        entry.due == due && entry.zone == zone.id && now >= entry.due

internal fun followingHealthOccurrenceToken(token: String): String =
    UUID.nameUUIDFromBytes("lifeos-health-next:$token".toByteArray(Charsets.UTF_8)).toString()

/** The journal and NotificationManager have separate commit points. */
internal fun processHealthPublication(
    phase: HealthPublication,
    eligible: Boolean,
    allowed: () -> Boolean,
    isActive: () -> Boolean,
    ensureRecovery: () -> Unit,
    persist: (HealthPublication) -> Unit,
    post: (quiet: Boolean) -> HealthPostResult,
): Boolean {
    if (phase == HealthPublication.FINISHED) return false
    if (!eligible) {
        persist(HealthPublication.FINISHED)
        return false
    }
    if (phase != HealthPublication.PENDING && isActive()) {
        persist(HealthPublication.FINISHED)
        return true
    }
    if (phase == HealthPublication.RETRY_ATTEMPTED) {
        persist(HealthPublication.FINISHED)
        return false
    }
    if (!allowed()) return false

    val retry = phase == HealthPublication.ATTEMPTED
    if (retry) ensureRecovery()
    persist(if (retry) HealthPublication.RETRY_ATTEMPTED else HealthPublication.ATTEMPTED)
    return when (post(retry)) {
        HealthPostResult.SUBMITTED -> {
            persist(HealthPublication.FINISHED)
            true
        }
        HealthPostResult.PERMISSION_DENIED -> {
            // The caller rechecked permission before touching NotificationManager.
            persist(phase)
            false
        }
        HealthPostResult.UNKNOWN -> false
    }
}

internal fun healthPublicationEligible(
    due: Long,
    now: Long,
    expires: Long?,
    zone: ZoneId,
    isRecovery: Boolean,
): Boolean {
    if (now < due || (expires != null && now >= expires)) return false
    if (isRecovery) return canRecoverMissedAlarm(AlarmPhase.CONFIRMED, due, now, zone)
    return Instant.ofEpochMilli(now).atZone(zone).toLocalDate() ==
        Instant.ofEpochMilli(due).atZone(zone).toLocalDate()
}
