package com.rafalacerda.lifeos.candidate

import android.Manifest
import android.app.Application
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Bundle
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.view.WindowManager
import android.view.View
import android.view.Gravity
import android.widget.FrameLayout
import android.widget.TextView
import androidx.fragment.app.FragmentActivity
import io.flutter.embedding.android.FlutterFragment
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import java.lang.ref.WeakReference
import java.util.concurrent.ArrayBlockingQueue
import java.util.concurrent.RejectedExecutionException
import java.util.concurrent.ThreadPoolExecutor
import java.util.concurrent.TimeUnit

internal object CandidateWork {
    private val worker = ThreadPoolExecutor(1, 1, 15, TimeUnit.SECONDS, ArrayBlockingQueue(1))
    fun submit(work: () -> Unit): Boolean = try {
        worker.execute(work)
        true
    } catch (_: RejectedExecutionException) { false }
}

private const val ENGINE_ID = "lifeos.official_local_candidate"

class OfficialStartupActivity : FragmentActivity() {
    private var flutter: FlutterFragment? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // An Android-restored task must pass admission again before attaching an engine.
        super.onCreate(null)
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        val message = TextView(this).apply {
            text = "Verificando armazenamento local…"
            textSize = 18f
            gravity = Gravity.CENTER
            setPadding(32, 16, 32, 16)
        }
        val content = FrameLayout(this).apply {
            id = View.generateViewId()
            addView(message, FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.WRAP_CONTENT, Gravity.CENTER))
        }
        setContentView(content)
        if (!CandidateWork.submit {
            val denial = try {
                CandidateSession.prepare(applicationContext)
                null
            } catch (error: Exception) { (error as? StartupDenied)?.code ?: "STORAGE_UNAVAILABLE" }
            Log.i(STARTUP_LOG, if (denial == null) "NATIVE_ADMITTED" else "NATIVE_DENIED $denial")
            runOnUiThread {
                if (isFinishing || isDestroyed) return@runOnUiThread
                if (denial == null) {
                    CandidateSession.engine(this)
                    val fragment = FlutterFragment.withCachedEngine(ENGINE_ID)
                        .shouldAutomaticallyHandleOnBackPressed(true)
                        .build<FlutterFragment>()
                    flutter = fragment
                    content.removeView(message)
                    supportFragmentManager.beginTransaction()
                        .add(content.id, fragment)
                        .commitNowAllowingStateLoss()
                } else {
                    message.text = "Armazenamento preservado. Abertura local bloqueada.\n$denial"
                }
            }
        }) message.text = "O armazenamento local está ocupado. Tente novamente."
    }

    override fun onPostResume() {
        super.onPostResume()
        flutter?.onPostResume()
        CandidateSession.presentationVisibility(this, foreground = true)
    }

    override fun onStop() {
        if (!isChangingConfigurations) CandidateSession.presentationVisibility(this, foreground = false)
        super.onStop()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        flutter?.onNewIntent(intent)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        flutter?.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        flutter?.onActivityResult(requestCode, resultCode, data)
    }

    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        flutter?.onUserLeaveHint()
    }

    override fun onTrimMemory(level: Int) {
        super.onTrimMemory(level)
        flutter?.onTrimMemory(level)
    }
}

/** The one admitted engine lives as long as this process, including Activity recreation. */
private object CandidateSession {
    private var lease: OfficialStartupFence.Session? = null
    @Volatile private var admission: OfficialStartupFence.Admission? = null
    @Volatile private var attested = false
    private var engine: FlutterEngine? = null
    @Volatile private var shareActivity: WeakReference<OfficialStartupActivity>? = null
    private val main = Handler(Looper.getMainLooper())

    fun prepare(context: Context) {
        if (admission != null) return
        if (Build.VERSION.SDK_INT < 28 || Application.getProcessName() != OFFICIAL_PACKAGE) {
            throw StartupDenied("PROCESS_UNQUALIFIED")
        }
        if (context.checkSelfPermission(Manifest.permission.INTERNET) == PackageManager.PERMISSION_GRANTED) {
            throw StartupDenied("NETWORK_PERMISSION_PRESENT")
        }
        val pair = OfficialStartupFence(context).claimSession()
        lease = pair.first
        admission = pair.second
    }

    // This channel only reports the admitted Activity's visual lifecycle.
    fun presentationVisibility(activity: OfficialStartupActivity, foreground: Boolean) {
        if (shareActivity?.get() !== activity) return
        val current = engine ?: return
        MethodChannel(current.dartExecutor.binaryMessenger, "lifeos.official_local_entry")
            .invokeMethod(if (foreground) "foreground" else "background", null)
    }

    fun engine(activity: OfficialStartupActivity): FlutterEngine {
        val context = activity.applicationContext
        shareActivity = WeakReference(activity)
        checkNotNull(lease)
        checkNotNull(admission)
        return engine ?: FlutterEngine(context, null, false).also { flutter ->
            flutter.plugins.add(io.flutter.plugins.flutter_plugin_android_lifecycle.FlutterAndroidLifecyclePlugin())
            flutter.plugins.add(com.it_nomads.fluttersecurestorage.FlutterSecureStoragePlugin())
            flutter.plugins.add(com.github.dart_lang.jni.JniPlugin())
            flutter.plugins.add(com.github.dart_lang.jni_flutter.JniFlutterPlugin())
            flutter.plugins.add(io.flutter.plugins.sharedpreferences.SharedPreferencesPlugin())
            flutter.plugins.add(io.flutter.plugins.localauth.OfficialLifecycleLocalAuthPlugin())
            flutter.plugins.add(com.baseflow.permissionhandler.PermissionHandlerPlugin())
            MethodChannel(flutter.dartExecutor.binaryMessenger, "lifeos.official_local_candidate").setMethodCallHandler { call, result ->
                if (call.method == "admission") {
                    val state = checkNotNull(admission)
                    result.success(mapOf("epoch" to state.epoch, "uid" to state.uid, "namespace" to state.namespace))
                } else if (!CandidateWork.submit {
                    try {
                        val fence = OfficialStartupFence(context)
                        val answer = when (call.method) {
                            "opened" -> {
                                val previous = checkNotNull(admission)
                                admission = fence.attest(previous, call.argument<String>("uid") ?: throw StartupDenied("IDENTITY_MISSING"),
                                    call.argument<String>("namespace") ?: throw StartupDenied("IDENTITY_MISSING"))
                                attested = true
                                fun restore(label: String, reconcile: (OfficialStartupFence.Admission) -> Unit) {
                                    try {
                                        fence.readyWork { state ->
                                            if (state != admission) throw StartupDenied("STALE_SESSION")
                                            reconcile(state)
                                        }
                                    } catch (error: Exception) {
                                        Log.i(STARTUP_LOG, "${label}_RESTORE_DENIED ${(error as? StartupDenied)?.code ?: "STORAGE_UNAVAILABLE"}")
                                    }
                                }
                                restore("TASK") { OfficialTaskAlarm(context, fence, it).restore() }
                                restore("HEALTH") { OfficialHealthAlarm(context, fence, it).restore(false) }
                                Log.i(STARTUP_LOG, "DART_SESSION_READY epoch=${admission!!.epoch}")
                                true
                            }
                            "reminderStatus", "createReminder", "cancelReminder" -> {
                                if (!attested) throw StartupDenied("DART_IDENTITY_UNATTESTED")
                                fence.readyWork { state ->
                                    if (state != admission) throw StartupDenied("STALE_SESSION")
                                    val reminder = OfficialTaskAlarm(context, fence, state)
                                    when (call.method) {
                                        "reminderStatus" -> reminder.status()
                                        "createReminder" -> reminder.create(call.arguments as? Int ?: throw StartupDenied("INVALID_MINUTE"))
                                        else -> {
                                            reminder.cancel()
                                            null
                                        }
                                    }
                                }
                            }
                            "healthReminderStatus", "scheduleHealthReminder", "cancelHealthReminder" -> {
                                if (!attested) throw StartupDenied("DART_IDENTITY_UNATTESTED")
                                fence.readyWork { state ->
                                    if (state != admission) throw StartupDenied("STALE_SESSION")
                                    val epoch = when (val value = call.argument<Any>("epoch")) {
                                        is Int -> value.toLong()
                                        is Long -> value
                                        else -> null
                                    }
                                    if (epoch != state.epoch || call.argument<String>("namespace") != state.namespace) {
                                        throw StartupDenied("HEALTH_REMINDER_IDENTITY_MISMATCH")
                                    }
                                    val id = call.argument<String>("id") ?: throw StartupDenied("HEALTH_REMINDER_ID_INVALID")
                                    val reminder = OfficialHealthAlarm(context, fence, state)
                                    when (call.method) {
                                        "healthReminderStatus" -> reminder.status(id)
                                        "scheduleHealthReminder" -> reminder.schedule(id,
                                            call.argument<Int>("minute") ?: throw StartupDenied("HEALTH_REMINDER_TIME_INVALID"),
                                            call.argument<Long>("expires"))
                                        else -> { reminder.cancel(id); null }
                                    }
                                }
                            }
                            "composeSupportEmail" -> {
                                if (!attested) throw StartupDenied("DART_IDENTITY_UNATTESTED")
                                val subject = when (call.arguments) {
                                    "problem" -> "Life OS — Relato de problema"
                                    "suggestion" -> "Life OS — Sugestão de melhoria"
                                    else -> throw StartupDenied("INVALID_SUPPORT_PURPOSE")
                                }
                                fence.readyWork { state ->
                                    if (state != admission) throw StartupDenied("STALE_SESSION")
                                }
                                val target = shareActivity
                                val admitted = admission
                                main.post {
                                    try {
                                        val activity = target?.get() ?: throw StartupDenied("SUPPORT_UI_UNAVAILABLE")
                                        if (target !== shareActivity || admitted != admission || activity.isFinishing ||
                                            activity.isDestroyed || !activity.hasWindowFocus()) throw StartupDenied("SUPPORT_UI_UNAVAILABLE")
                                        val address = "mailto:suportelifeos318@gmail.com?subject=" +
                                            android.net.Uri.encode(subject)
                                        activity.startActivity(Intent(Intent.ACTION_SENDTO, android.net.Uri.parse(address)))
                                        result.success(true)
                                    } catch (_: android.content.ActivityNotFoundException) {
                                        result.success(false)
                                    } catch (_: Exception) {
                                        result.error("SUPPORT_UI_UNAVAILABLE", "Mail composer unavailable", null)
                                    }
                                }
                                return@submit
                            }
                            "shareMarketList" -> {
                                if (!attested) throw StartupDenied("DART_IDENTITY_UNATTESTED")
                                val text = call.arguments as? String ?: throw StartupDenied("INVALID_SHARE_TEXT")
                                if (text.isBlank() || text.toByteArray(Charsets.UTF_8).size > 48_000) {
                                    throw StartupDenied("INVALID_SHARE_TEXT")
                                }
                                fence.readyWork { state ->
                                    if (state != admission) throw StartupDenied("STALE_SESSION")
                                }
                                val target = shareActivity
                                val admitted = admission
                                main.post {
                                    try {
                                        val activity = target?.get() ?: throw StartupDenied("SHARE_UI_UNAVAILABLE")
                                        if (target !== shareActivity || admitted != admission || activity.isFinishing ||
                                            activity.isDestroyed || !activity.hasWindowFocus()) throw StartupDenied("SHARE_UI_UNAVAILABLE")
                                        val send = Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, text)
                                        activity.startActivity(Intent.createChooser(send, null))
                                        result.success(null)
                                    } catch (error: Exception) {
                                        result.error((error as? StartupDenied)?.code ?: "SHARE_UI_UNAVAILABLE", "Sharing unavailable", null)
                                    }
                                }
                                return@submit
                            }
                            else -> throw StartupDenied("METHOD_UNQUALIFIED")
                        }
                        main.post { result.success(answer) }
                    } catch (error: Exception) {
                        main.post { result.error((error as? StartupDenied)?.code ?: "STORAGE_UNAVAILABLE", "Native operation refused", null) }
                    }
                }) result.error("WRITER_BUSY", "Native operation busy", null)
            }
            engine = flutter
            FlutterEngineCache.getInstance().put(ENGINE_ID, flutter)
            Log.i(STARTUP_LOG, "STARTING_DART")
            flutter.dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint.createDefault())
        }
    }
}
