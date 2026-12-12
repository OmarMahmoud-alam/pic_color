package com.omar.pic_color.overlay

import android.content.Context
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.PixelFormat
import android.os.Build
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import androidx.core.content.ContextCompat
import com.omar.pic_color.R
import kotlin.math.roundToInt

/**
 * The ✕ window shown while the bubble is dragged. Dropping the bubble on it
 * stops everything (spec US3, research R8). Drawn natively: it lives only
 * for the length of a drag and must appear on the first move.
 */
class DismissTarget(private val context: Context) {
    private val windowManager = context.getSystemService(WindowManager::class.java)
    private val sizePx = dp(TARGET_DP)
    private val view = TargetView(context)
    private var attached = false
    private var shown = false
    private var zone: DismissZone? = null

    var isActive = false
        private set

    private val params = WindowManager.LayoutParams(
        sizePx,
        sizePx,
        WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
        WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
            WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
            WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
        PixelFormat.TRANSLUCENT,
    ).apply {
        gravity = Gravity.TOP or Gravity.START
        // Same coordinate space as the bubble window: the whole screen, cutout included.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            layoutInDisplayCutoutMode =
                WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) setFitInsetsTypes(0)
    }

    /**
     * Adds the (hidden) window once, before the bubble window, so the bubble
     * is always drawn above it.
     */
    fun attach() {
        if (attached) return
        view.visibility = View.INVISIBLE
        windowManager.addView(view, params)
        attached = true
    }

    /** Shows the target for a screen of [screenWidth]×[screenHeight]. */
    fun show(screenWidth: Int, screenHeight: Int, safeBottom: Int) {
        if (!attached || shown) return
        val placed = DismissZone(screenWidth, screenHeight, safeBottom, sizePx, dp(MARGIN_DP))
        zone = placed
        params.x = placed.left
        params.y = placed.top
        windowManager.updateViewLayout(view, params)
        isActive = false
        shown = true
        view.alpha = 0f
        view.scaleX = 1f
        view.scaleY = 1f
        view.visibility = View.VISIBLE
        view.animate().alpha(1f).setDuration(FADE_MS).start()
    }

    /** Updates the highlight; returns true when the active state changed. */
    fun track(bubble: BubbleOffset, bubbleSize: Int): Boolean {
        val active = zone?.contains(bubble, bubbleSize) ?: false
        if (active == isActive) return false
        isActive = active
        val scale = if (active) ACTIVE_SCALE else 1f
        view.animate().scaleX(scale).scaleY(scale).setDuration(FADE_MS).start()
        view.invalidate()
        return true
    }

    fun hide() {
        if (!shown) return
        view.animate().cancel()
        view.visibility = View.INVISIBLE
        shown = false
        zone = null
        isActive = false
    }

    fun detach() {
        hide()
        if (!attached) return
        windowManager.removeViewImmediate(view)
        attached = false
    }

    private fun dp(value: Int): Int = (value * context.resources.displayMetrics.density).roundToInt()

    private inner class TargetView(context: Context) : View(context) {
        private val fill = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.FILL }
        private val ring = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = dp(2).toFloat()
            color = ContextCompat.getColor(context, R.color.dismiss_ring)
        }
        private val cross = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = dp(3).toFloat()
            strokeCap = Paint.Cap.ROUND
            color = ContextCompat.getColor(context, R.color.dismiss_icon)
        }

        override fun onDraw(canvas: Canvas) {
            val c = width / 2f
            // Leave room for the active scale-up, or the window clips the circle.
            val radius = c / ACTIVE_SCALE - ring.strokeWidth
            fill.color = ContextCompat.getColor(
                context,
                if (isActive) R.color.dismiss_fill_active else R.color.dismiss_fill,
            )
            canvas.drawCircle(c, c, radius, fill)
            canvas.drawCircle(c, c, radius, ring)
            val arm = radius * 0.32f
            canvas.drawLine(c - arm, c - arm, c + arm, c + arm, cross)
            canvas.drawLine(c + arm, c - arm, c - arm, c + arm, cross)
        }
    }

    private companion object {
        const val TARGET_DP = 76
        const val MARGIN_DP = 40
        const val FADE_MS = 150L
        const val ACTIVE_SCALE = 1.2f
    }
}
