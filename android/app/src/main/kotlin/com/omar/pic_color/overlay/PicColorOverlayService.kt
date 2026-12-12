package com.omar.pic_color.overlay

import com.omar.pic_color.tile.BubbleTileService
import com.omar.pic_color.widget.PaletteWidgetProvider

import android.animation.ValueAnimator
import android.app.Activity
import android.app.AppOpsManager
import android.app.Service
import android.content.ClipData
import android.content.BroadcastReceiver
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.content.res.Configuration
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.provider.Settings
import android.view.HapticFeedbackConstants
import android.view.animation.DecelerateInterpolator
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat
import com.omar.pic_color.MainActivity
import com.omar.pic_color.capture.ForegroundAppResolver
import com.omar.pic_color.capture.GateTrace
import com.omar.pic_color.capture.ProjectionPermissionActivity
import com.omar.pic_color.capture.RawFrame
import com.omar.pic_color.capture.ScreenCapturer
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Foreground service that owns the bubble: the overlay engine, its window and
 * the capture session (docs/PLAN.md §2, specs/001 plan).
 */
class PicColorOverlayService : Service(), BubbleDragFrame.Listener {

    private val main = Handler(Looper.getMainLooper())
    private var engine: OverlayEngine? = null
    private var frame: BubbleDragFrame? = null
    private var window: OverlayWindow? = null
    private var capturer: ScreenCapturer? = null
    private var snapAnimator: ValueAnimator? = null
    private var dismissTarget: DismissTarget? = null
    private var stopFallback: Runnable? = null
    private val shake by lazy {
        // Only from the bubble: not while the inspector is open.
        ShakeDetector(this) { if (frame?.collapsed != false) onBubbleTap() }
    }
    private val speaker by lazy { ColorSpeaker(this) }

    /** The display may have changed while it was off (rotated on the lock screen). */
    /**
     * "Display over other apps" turned off while running: the system only hides
     * our windows, so stop for real; the app asks for the step again (spec edge case).
     */
    private val overlayOpListener = AppOpsManager.OnOpChangedListener { _, packageName ->
        if (packageName != this.packageName) return@OnOpChangedListener
        main.post { if (engine != null && !Settings.canDrawOverlays(this)) shutdown() }
    }

    private val screenOnReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            window?.onDisplayChanged()
        }
    }
    private var orientation = Configuration.ORIENTATION_UNDEFINED

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_STOP -> shutdown()
            else -> startBubble()
        }
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        shutdown()
        super.onDestroy()
    }

    override fun onConfigurationChanged(newConfig: Configuration) {
        super.onConfigurationChanged(newConfig)
        val currentWindow = window ?: return
        currentWindow.onDisplayChanged()
        capturer?.resize(currentWindow.displaySpec())
        if (newConfig.orientation != orientation) {
            orientation = newConfig.orientation
            engine?.window?.invokeMethod("configurationChanged", null)
        }
    }

    private fun startBubble() {
        if (engine != null) return
        if (!Settings.canDrawOverlays(this)) {
            stopSelf()
            return
        }
        OverlayStatusBus.publish(OverlayStatusBus.STARTING)
        startForegroundAs(capturing = false)
        orientation = resources.configuration.orientation

        val overlayEngine = OverlayEngine(this)
        val root = BubbleDragFrame(this, this).apply { addView(overlayEngine.view) }
        val overlayWindow = OverlayWindow(this, root)
        engine = overlayEngine
        frame = root
        window = overlayWindow
        capturer = ScreenCapturer(this).apply { onSessionEnded = { /* next tap asks again */ } }
        dismissTarget = DismissTarget(this).apply { attach() }
        ContextCompat.registerReceiver(
            this,
            screenOnReceiver,
            IntentFilter(Intent.ACTION_SCREEN_ON),
            ContextCompat.RECEIVER_NOT_EXPORTED,
        )
        getSystemService(AppOpsManager::class.java).startWatchingMode(
            AppOpsManager.OPSTR_SYSTEM_ALERT_WINDOW,
            packageName,
            overlayOpListener,
        )

        overlayEngine.window.setMethodCallHandler(::onWindowCall)
        overlayEngine.capture.setMethodCallHandler(::onCaptureCall)
        overlayEngine.overlay.setMethodCallHandler(::onOverlayCall)
        OverlayStatusBus.overlayListener = { status ->
            engine?.overlay?.invokeMethod("statusChanged", mapOf("status" to status))
        }
        overlayWindow.show()
        instance = this
        OverlayStatusBus.publish(OverlayStatusBus.RUNNING)
        BubbleTileService.requestUpdate(this)
    }

    private fun shutdown() {
        if (engine == null) {
            stopSelf()
            return
        }
        instance = null
        shake.setEnabled(false)
        speaker.shutdown()
        snapAnimator?.cancel()
        stopFallback?.let(main::removeCallbacks)
        stopFallback = null
        dismissTarget?.detach()
        dismissTarget = null
        runCatching { unregisterReceiver(screenOnReceiver) }
        getSystemService(AppOpsManager::class.java).stopWatchingMode(overlayOpListener)
        capturer?.release()
        window?.remove()
        engine?.destroy()
        OverlayStatusBus.overlayListener = null
        engine = null
        frame = null
        window = null
        capturer = null
        GateTrace.cancel()
        ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
        stopSelf()
        OverlayStatusBus.publish(OverlayStatusBus.STOPPED)
        BubbleTileService.requestUpdate(this)
    }

    /** specialUse while idle; mediaProjection is added only after consent (research R2). */
    private fun startForegroundAs(capturing: Boolean) {
        val type = when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE ->
                if (capturing) {
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE or
                        ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROJECTION
                } else {
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
                }
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q ->
                ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROJECTION
            else -> 0
        }
        ServiceCompat.startForeground(this, OverlayNotification.ID, OverlayNotification.build(this), type)
    }

    // region Window channel

    private fun onWindowCall(call: MethodCall, result: MethodChannel.Result) {
        val overlayWindow = window ?: return result.error(NOT_RUNNING, null, null)
        when (call.method) {
            "expand" -> {
                frame?.collapsed = false
                overlayWindow.expand()
                result.success(null)
            }
            "collapse" -> {
                frame?.collapsed = true
                overlayWindow.collapse()
                result.success(null)
            }
            "moveBubble" -> {
                overlayWindow.setBubbleFraction(
                    BubbleFraction(call.argument<Double>("x") ?: 1.0, call.argument<Double>("y") ?: 0.3),
                )
                result.success(null)
            }
            "setBubbleSize" -> {
                overlayWindow.setBubbleSize(call.argument<Int>("dp") ?: DEFAULT_BUBBLE_DP)
                result.success(null)
            }
            "setShakeEnabled" -> {
                shake.setEnabled(call.argument<Boolean>("enabled") == true)
                result.success(null)
            }
            "setSpeechEnabled" -> {
                speaker.setEnabled(call.argument<Boolean>("enabled") == true)
                result.success(null)
            }
            "speak" -> {
                speaker.speak(
                    call.argument<String>("text").orEmpty(),
                    call.argument<String>("language") ?: "ar",
                )
                result.success(null)
            }
            "copyToClipboard" -> {
                val clipboard = getSystemService(ClipboardManager::class.java)
                clipboard.setPrimaryClip(ClipData.newPlainText("color", call.argument<String>("text")))
                result.success(null)
            }
            "haptic" -> {
                val effect = if (call.argument<String>("kind") == "medium") {
                    HapticFeedbackConstants.LONG_PRESS
                } else {
                    HapticFeedbackConstants.CLOCK_TICK
                }
                frame?.performHapticFeedback(effect)
                result.success(null)
            }
            "openApp" -> {
                startActivity(Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    // endregion

    // region Capture channel

    private fun onCaptureCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "capture" -> capture(result)
            "reportFrozenShown" -> {
                GateTrace.frozenShown()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun capture(result: MethodChannel.Result) {
        val currentCapturer = capturer ?: return result.error(NOT_RUNNING, null, null)
        if (currentCapturer.isBusy) return result.error(CAPTURE_FAILED, "Capture in progress", null)
        if (currentCapturer.hasSession) {
            captureFrame(currentCapturer, result)
            return
        }
        ProjectionPermissionActivity.request(this) { resultCode, data ->
            if (resultCode != Activity.RESULT_OK || data == null || capturer !== currentCapturer) {
                GateTrace.cancel()
                result.error(PERMISSION_DENIED, "Screen capture was declined", null)
                return@request
            }
            try {
                startForegroundAs(capturing = true)
                currentCapturer.startSession(resultCode, data, window!!.displaySpec())
            } catch (error: RuntimeException) {
                GateTrace.cancel()
                result.error(CAPTURE_FAILED, error.message, null)
                return@request
            }
            // Let the consent dialog finish leaving the screen before the first frame.
            main.postDelayed({ captureFrame(currentCapturer, result) }, CONSENT_SETTLE_MS)
        }
    }

    private fun captureFrame(currentCapturer: ScreenCapturer, result: MethodChannel.Result) {
        val overlayWindow = window ?: return result.error(NOT_RUNNING, null, null)
        overlayWindow.hideBubble()
        GateTrace.mark("hidden")
        currentCapturer.capture(System.nanoTime()) { outcome ->
            outcome.fold(
                onSuccess = { rawFrame ->
                    result.success(rawFrame.toReply())
                    GateTrace.mark("replied")
                },
                onFailure = { error ->
                    GateTrace.cancel()
                    if (window != null) {
                        frame?.collapsed = true
                        overlayWindow.collapse()
                    }
                    result.error(CAPTURE_FAILED, error.message, null)
                },
            )
        }
    }

    private fun RawFrame.toReply(): Map<String, Any?> {
        val source = ForegroundAppResolver.resolve(this@PicColorOverlayService)
        return mapOf(
            "width" to width,
            "height" to height,
            "densityDpi" to densityDpi,
            "rgba" to rgba,
            "sourcePackage" to source.packageName,
            "sourceLabel" to source.label,
            "sourceVersion" to source.version,
        )
    }

    // endregion

    // region Overlay channel (overlay engine side)

    private fun onOverlayCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "status" -> result.success(OverlayStatusBus.status)
            "notifyLibraryChanged" -> {
                OverlayStatusBus.sendToMainApp("libraryChanged")
                PaletteWidgetProvider.updateAll(this)
                result.success(null)
            }
            "stop" -> {
                result.success(null)
                main.post { shutdown() }
            }
            else -> result.notImplemented()
        }
    }

    fun notifySettingsChanged() {
        engine?.overlay?.invokeMethod("settingsChanged", null)
    }

    // endregion

    // region BubbleDragFrame.Listener

    override fun bubbleOffset(): BubbleOffset = window?.bubbleOffset ?: BubbleOffset(0, 0)

    override fun onBubbleTap() {
        if (capturer?.isBusy == true) return
        GateTrace.tap()
        engine?.window?.invokeMethod("bubbleTapped", null)
    }

    override fun onBubbleDrag(offset: BubbleOffset) {
        snapAnimator?.cancel()
        val overlayWindow = window ?: return
        val clamped = overlayWindow.edgeSnap().clamp(offset)
        overlayWindow.moveBubbleTo(clamped)
        val target = dismissTarget ?: return
        val spec = overlayWindow.displaySpec()
        target.show(spec.width, spec.height, overlayWindow.safeBottom())
        if (target.track(clamped, overlayWindow.bubbleSize) && target.isActive) {
            frame?.performHapticFeedback(HapticFeedbackConstants.LONG_PRESS)
        }
    }

    override fun onBubbleDragEnd(cancelled: Boolean) {
        val overlayWindow = window ?: return
        val dropped = !cancelled && dismissTarget?.isActive == true
        dismissTarget?.hide()
        if (dropped) {
            requestStop(overlayWindow)
            return
        }
        val snap = overlayWindow.edgeSnap()
        val from = overlayWindow.bubbleOffset
        val to = snap.snap(from)
        snapAnimator = ValueAnimator.ofFloat(0f, 1f).apply {
            duration = SNAP_MS
            interpolator = DecelerateInterpolator()
            addUpdateListener {
                val t = it.animatedFraction
                overlayWindow.moveBubbleTo(
                    BubbleOffset(
                        (from.x + (to.x - from.x) * t).toInt(),
                        (from.y + (to.y - from.y) * t).toInt(),
                    ),
                )
            }
            doOnEnd {
                val fraction = snap.toFraction(to)
                overlayWindow.rememberFraction(fraction)
                engine?.window?.invokeMethod("bubbleMoved", mapOf("x" to fraction.x, "y" to fraction.y))
            }
            start()
        }
    }

    /**
     * Dropped on ✕: Dart cleans up and then calls `stop`. The saved position
     * is the one from before this drag. If the overlay engine does not answer,
     * stop anyway.
     */
    private fun requestStop(overlayWindow: OverlayWindow) {
        overlayWindow.hideBubble()
        engine?.window?.invokeMethod("stopRequested", null)
        val fallback = Runnable { shutdown() }
        stopFallback = fallback
        main.postDelayed(fallback, STOP_FALLBACK_MS)
    }

    override fun onBack(): Boolean {
        engine?.popRoute()
        return true
    }

    // endregion

    private fun ValueAnimator.doOnEnd(action: () -> Unit) {
        addListener(object : android.animation.AnimatorListenerAdapter() {
            private var cancelled = false
            override fun onAnimationCancel(animation: android.animation.Animator) {
                cancelled = true
            }

            override fun onAnimationEnd(animation: android.animation.Animator) {
                if (!cancelled) action()
            }
        })
    }

    companion object {
        const val ACTION_START = "com.omar.pic_color.action.START_BUBBLE"
        const val ACTION_STOP = "com.omar.pic_color.action.STOP_BUBBLE"

        private const val PERMISSION_DENIED = "PERMISSION_DENIED"
        private const val NOT_RUNNING = "NOT_RUNNING"
        private const val CAPTURE_FAILED = "CAPTURE_FAILED"
        private const val DEFAULT_BUBBLE_DP = 56
        private const val SNAP_MS = 220L
        private const val CONSENT_SETTLE_MS = 300L
        private const val STOP_FALLBACK_MS = 1500L

        var instance: PicColorOverlayService? = null
            private set

        fun start(context: Context) {
            ContextCompat.startForegroundService(
                context,
                Intent(context, PicColorOverlayService::class.java).setAction(ACTION_START),
            )
        }

        fun stop(context: Context) {
            val running = instance
            if (running != null) running.shutdown() else {
                context.stopService(Intent(context, PicColorOverlayService::class.java))
            }
        }
    }
}
