package com.rafalacerda.lifeos.candidate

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
internal fun consumeAlarm(advance: () -> Unit, post: () -> Boolean): Boolean {
    advance()
    return post()
}
