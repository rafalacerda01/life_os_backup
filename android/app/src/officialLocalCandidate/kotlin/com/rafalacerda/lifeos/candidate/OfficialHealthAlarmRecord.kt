package com.rafalacerda.lifeos.candidate

import org.json.JSONArray
import org.json.JSONObject
import java.time.ZoneId

internal data class HealthAlarmEntry(
    val id: String,
    val minute: Int,
    val expires: Long?,
    val token: String,
    val due: Long,
    val zone: String,
    val lastDate: Long?,
    val phase: AlarmPhase = AlarmPhase.ARMING,
    val retired: String? = null,
    val publication: HealthPublication? = null,
)

internal object OfficialHealthAlarmRecord {
    val ID = Regex("[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}")
    // Thirty medication slots and two optional cycle slots. Free quotas still live in Dart.
    const val MAX_ENTRIES = 32

    fun decode(json: JSONObject, namespace: String?, epoch: Long): MutableMap<String, HealthAlarmEntry> {
        val version = json.opt("version")
        if (json.length() != 4 || version !in setOf(1, 2, 3)) invalid()
        if (json.opt("namespace") != namespace || number(json.opt("epoch")) != epoch) {
            throw StartupDenied("HEALTH_REMINDER_IDENTITY_MISMATCH")
        }
        val entries = json.optJSONArray("entries") ?: invalid()
        if (entries.length() > MAX_ENTRIES) invalid()
        val result = linkedMapOf<String, HealthAlarmEntry>()
        for (index in 0 until entries.length()) {
            val item = entries.getJSONObject(index)
            val id = item.opt("id") as? String ?: invalid()
            val token = item.opt("token") as? String ?: invalid()
            val minute = item.opt("minute") as? Int ?: invalid()
            val due = number(item.opt("due"))
            val expires = optionalNumber(item, "expires")
            val lastDate = optionalNumber(item, "lastDate")
            val zone = item.opt("zone") as? String ?: invalid()
            val fields = when (version) {
                1 -> 7
                2 -> 9
                else -> 10
            }
            if (item.length() != fields || !ID.matches(id) || !ID.matches(token) || id in result || minute !in 0..1439 ||
                due < 1 || (expires != null && due >= expires) || zone.length > 64 ||
                (lastDate != null && lastDate !in -365000L..365000L)
            ) invalid()
            ZoneId.of(zone)
            val phase = if (version == 1) AlarmPhase.ARMING else
                AlarmPhase.entries.singleOrNull { it.name == item.opt("phase") } ?: invalid()
            val retired = if (version == 1 || item.get("retired") === JSONObject.NULL) null else
                item.opt("retired") as? String ?: invalid()
            if (retired != null && (!ID.matches(retired) || retired == token)) invalid()
            val publication = if (version != 3 || item.get("publication") === JSONObject.NULL) null else
                HealthPublication.entries.singleOrNull { it.name == item.opt("publication") } ?: invalid()
            if (publication != null && phase != AlarmPhase.CONFIRMED && phase != AlarmPhase.ARMING) invalid()
            result[id] = HealthAlarmEntry(id, minute, expires, token, due, zone, lastDate, phase, retired, publication)
        }
        return result
    }

    fun encode(entries: Map<String, HealthAlarmEntry>, namespace: String?, epoch: Long): JSONObject {
        val items = JSONArray()
        entries.values.forEach { entry -> items.put(JSONObject().put("id", entry.id).put("minute", entry.minute)
            .put("expires", entry.expires ?: JSONObject.NULL).put("token", entry.token).put("due", entry.due)
            .put("zone", entry.zone).put("lastDate", entry.lastDate ?: JSONObject.NULL)
            .put("phase", entry.phase.name).put("retired", entry.retired ?: JSONObject.NULL)
            .put("publication", entry.publication?.name ?: JSONObject.NULL)) }
        return JSONObject().put("version", 3).put("namespace", namespace)
            .put("epoch", epoch).put("entries", items)
    }

    private fun number(value: Any?): Long = when (value) {
        is Int -> value.toLong()
        is Long -> value
        else -> invalid()
    }

    private fun optionalNumber(item: JSONObject, key: String): Long? =
        if (item.get(key) == JSONObject.NULL) null else number(item.get(key))

    private fun invalid(): Nothing = throw StartupDenied("HEALTH_REMINDER_RECORD_INVALID")

}
