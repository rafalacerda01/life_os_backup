package com.rafalacerda.lifeos.candidate

import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.io.FileOutputStream
import java.nio.file.Files
import java.nio.file.StandardCopyOption
import java.time.Instant
import java.time.ZoneId
import java.util.concurrent.Executors

// Adapter for the production record codec, which uses the Android admission exception.
internal class StartupDenied(val code: String) : RuntimeException(code)

private val due = Instant.parse("2026-12-05T15:30:00Z").toEpochMilli()
private val zone = ZoneId.of("UTC")
private const val scope = "synthetic-local-authority"
private const val epoch = 5L
private val entry = HealthAlarmEntry(
    id = "8af159c0-902f-4db0-8a1e-25449c88d245", minute = 930, expires = null,
    token = "d5ba449e-ce19-4077-8b40-50522ae5d32b", due = due, zone = zone.id,
    lastDate = null, phase = AlarmPhase.CONFIRMED,
)

private class Fixture(private val directory: File) {
    val journal = directory.resolve("journal.json")
    val notification = directory.resolve("synthetic-notification")
    val calls = directory.resolve("publication-calls")
    var quiet = mutableListOf<Boolean>()
    var recoveryWakeups = 0
    var permitted = true

    fun entryOrNull(): HealthAlarmEntry? = if (!journal.exists()) null else
        OfficialHealthAlarmRecord.decode(JSONObject(journal.readText()), scope, epoch)[entry.id]

    fun persist(value: HealthAlarmEntry) {
        val staging = directory.resolve("fixture-staging")
        FileOutputStream(staging).use {
            it.write(OfficialHealthAlarmRecord.encode(mapOf(value.id to value), scope, epoch).toString().toByteArray())
            it.fd.sync()
        }
        Files.move(staging.toPath(), journal.toPath(), StandardCopyOption.ATOMIC_MOVE, StandardCopyOption.REPLACE_EXISTING)
    }

    fun run(
        eligible: Boolean = true,
        beforePersist: (HealthPublication) -> Unit = {},
        afterPersist: (HealthPublication) -> Unit = {},
        publication: (Boolean) -> HealthPostResult = {
            notification.writeText(entry.token)
            HealthPostResult.SUBMITTED
        },
    ): Boolean {
        val original = entryOrNull() ?: error("Fixture not initialized")
        return processHealthPublication(
            checkNotNull(original.publication), eligible, { permitted },
            { notification.isFile && notification.readText() == original.token },
            { recoveryWakeups++ },
            { phase ->
                beforePersist(phase)
                persist(original.copy(publication = phase))
                afterPersist(phase)
            },
            { silent ->
                quiet += silent
                calls.appendText("attempt\n")
                publication(silent)
            },
        )
    }
}

private fun prepare(directory: File, phase: HealthPublication = HealthPublication.PENDING): Fixture =
    Fixture(directory).also { it.persist(entry.copy(publication = phase)) }

private fun crashChild(args: Array<String>) {
    val fixture = Fixture(File(args[1]))
    when (args[0]) {
        "after-journal" -> {
            fixture.persist(entry.copy(publication = HealthPublication.PENDING))
            Runtime.getRuntime().halt(76)
        }
        "after-acceptance" -> {
            fixture.run(beforePersist = { if (it == HealthPublication.FINISHED) Runtime.getRuntime().halt(76) })
        }
        else -> error("Unexpected fixture mode")
    }
    error("Expected interruption did not occur")
}

private fun runChild(mode: String, directory: File) {
    val java = File(System.getProperty("java.home"), "bin/java").absolutePath
    val result = ProcessBuilder(java, "-cp", System.getProperty("java.class.path"),
        "com.rafalacerda.lifeos.candidate.HealthPublicationQualificationKt", mode, directory.absolutePath)
        .inheritIO().start().waitFor()
    check(result == 76)
}

fun main(args: Array<String>) {
    if (args.firstOrNull() in listOf("after-journal", "after-acceptance")) {
        crashChild(args)
        return
    }
    val work = File(args.single())
    check(work.isDirectory)
    fun checkCase(name: String, function: (File) -> Unit) {
        val directory = work.resolve(name.substringBefore(' '))
        check(directory.mkdir())
        function(directory)
        println("PASS $name")
    }
    fun phase(fixture: Fixture) = fixture.entryOrNull()?.publication
    fun matches(
        value: HealthAlarmEntry = entry,
        token: Boolean = true, namespace: Boolean = true, generation: Boolean = true,
    ) = healthCallbackMatches(value, token, namespace, generation, due, due, zone)

    checkCase("R01 publicação normal") { dir ->
        val fixture = prepare(dir)
        check(fixture.run() && phase(fixture) == HealthPublication.FINISHED && fixture.quiet == listOf(false))
    }
    checkCase("R02 interrupção antes do commit da tentativa") { dir ->
        val fixture = prepare(dir)
        check(runCatching { fixture.run(beforePersist = { error("fixture before commit") }) }.isFailure)
        check(!fixture.calls.exists() && phase(fixture) == HealthPublication.PENDING)
    }
    checkCase("R03 morte depois da intenção durável") { dir ->
        runChild("after-journal",dir)
        val fixture = Fixture(dir)
        check(phase(fixture) == HealthPublication.PENDING && !fixture.calls.exists())
    }
    checkCase("R04 retomada em novo processo e mesma autoridade") { dir ->
        runChild("after-journal",dir)
        val fixture = Fixture(dir)
        check(fixture.entryOrNull()?.token == entry.token && fixture.run())
        check(fixture.notification.readText() == entry.token && fixture.calls.readLines().size == 1)
    }
    checkCase("R05 resposta ambígua com tentativa silenciosa única") { dir ->
        val fixture = prepare(dir)
        check(!fixture.run(publication = { HealthPostResult.UNKNOWN }))
        check(phase(fixture) == HealthPublication.ATTEMPTED)
        check(fixture.run() && fixture.quiet == listOf(false,true) && fixture.recoveryWakeups == 1)
    }
    checkCase("R06 morte após aceitação reconcilia aviso ativo") { dir ->
        val fixture = prepare(dir)
        runChild("after-acceptance",dir)
        check(phase(fixture) == HealthPublication.ATTEMPTED && fixture.notification.isFile)
        check(fixture.run() && phase(fixture) == HealthPublication.FINISHED)
        check(fixture.calls.readLines().size == 1)
    }
    checkCase("R07 recusa cancelamento") {
        check(!matches(entry.copy(phase = AlarmPhase.CANCELLED)))
    }
    checkCase("R08 recusa troca da ocorrência") {
        check(!matches(entry.copy(due = due + 60_000)))
    }
    checkCase("R09 rejeita epoch antigo no callback e no codec") {
        check(!matches(generation = false))
        val encoded = OfficialHealthAlarmRecord.encode(mapOf(entry.id to entry),scope,epoch)
        check(runCatching { OfficialHealthAlarmRecord.decode(encoded,scope,epoch+1) }.isFailure)
    }
    checkCase("R10 rejeita outro namespace") {
        check(!matches(namespace = false))
        val encoded = OfficialHealthAlarmRecord.encode(mapOf(entry.id to entry),scope,epoch)
        check(runCatching { OfficialHealthAlarmRecord.decode(encoded,"different-synthetic-scope",epoch) }.isFailure)
    }
    checkCase("R11 rejeita token antigo e mudança de fuso") {
        check(!matches(token = false))
        check(!matches(entry.copy(zone = "America/Sao_Paulo")))
        check(matches())
    }
    checkCase("R12 janela civil e vencimento impedem recuperação tardia") { dir ->
        check(healthPublicationEligible(due,due+900_000,null,zone,true))
        check(!healthPublicationEligible(due,due+900_001,null,zone,true))
        check(!healthPublicationEligible(due,due+6000,due+2000,zone,true))
        check(!healthPublicationEligible(due,due-1,null,zone,false))
        val fixture = prepare(dir,HealthPublication.ATTEMPTED)
        check(!fixture.run(eligible = false) && phase(fixture)==HealthPublication.FINISHED)
        check(!fixture.calls.exists())
    }
    checkCase("R13 permissão negada preserva intenção sem chamada") { dir ->
        val fixture = prepare(dir)
        fixture.permitted = false
        check(!fixture.run() && phase(fixture)==HealthPublication.PENDING && !fixture.calls.exists())
        fixture.permitted = true
        check(!fixture.run(publication = { HealthPostResult.PERMISSION_DENIED }))
        check(phase(fixture)==HealthPublication.PENDING)
    }
    checkCase("R14 duas tentativas no máximo em resultado desconhecido") { dir ->
        val fixture = prepare(dir)
        repeat(3) { check(!fixture.run(publication = { HealthPostResult.UNKNOWN })) }
        check(phase(fixture)==HealthPublication.FINISHED && fixture.calls.readLines().size==2)
    }
    checkCase("R15 concorrência sob exclusão mantém um efeito") { dir ->
        prepare(dir)
        val lock = Any()
        val pool = Executors.newFixedThreadPool(4)
        try {
            val results = (1..16).map {
                pool.submit<Boolean> { synchronized(lock) { Fixture(dir).run() } }
            }
            check(results.count { it.get() } == 1)
            check(Fixture(dir).calls.readLines().size==1)
        } finally {
            pool.shutdownNow()
        }
    }
    checkCase("R16 codec mantém registros independentes") {
        val second = entry.copy(id = "c1d11d4f-ad60-4473-aaf2-59af01fcf823",
            token = "cc838d15-76a3-4fae-9dd7-5b8add357ada",publication = HealthPublication.ATTEMPTED)
        val entries = linkedMapOf(entry.id to entry,second.id to second)
        check(OfficialHealthAlarmRecord.decode(OfficialHealthAlarmRecord.encode(entries,scope,epoch),scope,epoch)==entries)
    }
    checkCase("R17 finalização repetida usa a mesma próxima identidade") {
        val first = followingHealthOccurrenceToken(entry.token)
        check(first != entry.token && OfficialHealthAlarmRecord.ID.matches(first))
        check(first == followingHealthOccurrenceToken(entry.token))
        check(first != followingHealthOccurrenceToken("cc838d15-76a3-4fae-9dd7-5b8add357ada"))
    }
    checkCase("R19 leitura de v1 e v2 mantém autoridade e não inventa pendências") {
        val encoded = OfficialHealthAlarmRecord.encode(mapOf(entry.id to entry),scope,epoch)
        val row = encoded.getJSONArray("entries").getJSONObject(0)
        row.remove("publication")
        encoded.put("version",2)
        check(OfficialHealthAlarmRecord.decode(encoded,scope,epoch)[entry.id] == entry)
        for (phase in AlarmPhase.entries) {
            row.put("phase",phase.name)
            check(OfficialHealthAlarmRecord.decode(encoded,scope,epoch)[entry.id] == entry.copy(phase = phase))
        }
        row.remove("retired")
        row.remove("phase")
        encoded.put("version",1).put("entries",JSONArray().put(row))
        check(OfficialHealthAlarmRecord.decode(encoded,scope,epoch)[entry.id] == entry.copy(phase = AlarmPhase.ARMING))
    }
}
