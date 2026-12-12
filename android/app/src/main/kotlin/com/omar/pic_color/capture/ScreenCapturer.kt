package com.omar.pic_color.capture

import android.content.Context
import android.content.Intent
import android.graphics.PixelFormat
import android.hardware.display.DisplayManager
import android.hardware.display.VirtualDisplay
import android.media.ImageReader
import android.media.projection.MediaProjection
import android.media.projection.MediaProjectionManager
import android.os.Handler
import android.os.HandlerThread
import android.os.Looper

/** Real display size and density the virtual display mirrors. */
data class DisplaySpec(val width: Int, val height: Int, val densityDpi: Int)

/** One packed RGBA frame. */
class RawFrame(val width: Int, val height: Int, val densityDpi: Int, val rgba: ByteArray)

/**
 * Holds one MediaProjection session (one consent) and captures single
 * frames from it (specs/001 research R4).
 *
 * Android 14+ allows one `createVirtualDisplay` per projection, so the
 * display and its reader live for the whole session; a capture only waits
 * for the next frame drawn after the bubble was hidden.
 */
class ScreenCapturer(private val context: Context) {
    private val thread = HandlerThread("PicColorCapture").apply { start() }
    private val worker = Handler(thread.looper)
    private val main = Handler(Looper.getMainLooper())

    private var projection: MediaProjection? = null
    private var display: VirtualDisplay? = null
    private var reader: ImageReader? = null
    private var spec: DisplaySpec? = null
    private var pending: PendingCapture? = null

    /** Called on the main thread when the system ends the session. */
    var onSessionEnded: (() -> Unit)? = null

    val hasSession: Boolean get() = projection != null

    @Volatile
    var isBusy: Boolean = false
        private set

    fun startSession(resultCode: Int, data: Intent, displaySpec: DisplaySpec) {
        val manager = context.getSystemService(MediaProjectionManager::class.java)
        val session = manager.getMediaProjection(resultCode, data)
            ?: throw IllegalStateException("No media projection")
        // Must be registered before createVirtualDisplay on Android 14+.
        session.registerCallback(object : MediaProjection.Callback() {
            override fun onStop() {
                worker.post { releaseSession() }
                main.post { onSessionEnded?.invoke() }
            }
        }, worker)
        projection = session
        spec = displaySpec
        val imageReader = newReader(displaySpec)
        reader = imageReader
        display = session.createVirtualDisplay(
            "PicColorCapture",
            displaySpec.width,
            displaySpec.height,
            displaySpec.densityDpi,
            DisplayManager.VIRTUAL_DISPLAY_FLAG_AUTO_MIRROR,
            imageReader.surface,
            null,
            worker,
        )
    }

    /** Follows rotation: same projection and display, new size and reader. */
    fun resize(displaySpec: DisplaySpec) = worker.post {
        val virtualDisplay = display ?: return@post
        if (displaySpec == spec) return@post
        val old = reader
        val fresh = newReader(displaySpec)
        virtualDisplay.resize(displaySpec.width, displaySpec.height, displaySpec.densityDpi)
        virtualDisplay.surface = fresh.surface
        reader = fresh
        spec = displaySpec
        old?.close()
    }

    /**
     * Delivers the newest frame drawn after [hiddenAtNanos] (System.nanoTime
     * base, same as Image.timestamp), waiting [SETTLE_MS] for a later one.
     * [onResult] runs on the main thread.
     */
    fun capture(hiddenAtNanos: Long, onResult: (Result<RawFrame>) -> Unit) {
        isBusy = true
        worker.post {
            val request = PendingCapture(hiddenAtNanos) { result ->
                pending = null
                isBusy = false
                main.post { onResult(result) }
            }
            pending = request
            worker.postDelayed(request.timeout, TIMEOUT_MS)
        }
    }

    fun release() {
        worker.post {
            pending?.finish(Result.failure(IllegalStateException("Capture released")))
            projection?.stop()
            releaseSession()
            thread.quitSafely()
        }
    }

    private fun newReader(displaySpec: DisplaySpec): ImageReader =
        ImageReader.newInstance(displaySpec.width, displaySpec.height, PixelFormat.RGBA_8888, 2)
            .apply { setOnImageAvailableListener({ onImageAvailable(it) }, worker) }

    private fun onImageAvailable(source: ImageReader) {
        val image = source.acquireLatestImage() ?: return
        image.use {
            val request = pending ?: return
            if (image.timestamp <= request.hiddenAtNanos) return
            val plane = image.planes[0]
            val frameSpec = spec ?: return
            GateTrace.mark("frame")
            request.candidate = RawFrame(
                width = image.width,
                height = image.height,
                densityDpi = frameSpec.densityDpi,
                rgba = RgbaPacker.pack(
                    plane.buffer,
                    image.width,
                    image.height,
                    plane.rowStride,
                    plane.pixelStride,
                ),
            )
            GateTrace.mark("packed")
            if (!request.settleScheduled) {
                request.settleScheduled = true
                worker.postDelayed(request.settle, SETTLE_MS)
            }
        }
    }

    private fun releaseSession() {
        display?.release()
        display = null
        reader?.close()
        reader = null
        projection = null
        spec = null
    }

    private inner class PendingCapture(
        val hiddenAtNanos: Long,
        private val onDone: (Result<RawFrame>) -> Unit,
    ) {
        var candidate: RawFrame? = null
        var settleScheduled = false
        private var done = false

        val settle = Runnable { candidate?.let { finish(Result.success(it)) } }
        val timeout = Runnable {
            finish(candidate?.let { Result.success(it) }
                ?: Result.failure(IllegalStateException("No frame after ${TIMEOUT_MS}ms")))
        }

        fun finish(result: Result<RawFrame>) {
            if (done) return
            done = true
            worker.removeCallbacks(settle)
            worker.removeCallbacks(timeout)
            onDone(result)
        }
    }

    private companion object {
        /** Extra wait for a newer frame, in case the first one was composed mid-hide. */
        const val SETTLE_MS = 34L
        const val TIMEOUT_MS = 400L
    }
}
