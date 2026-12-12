package com.omar.pic_color.overlay

import android.content.Context
import android.graphics.PixelFormat
import android.os.Build
import android.view.Gravity
import android.view.View
import android.view.WindowInsets
import android.view.WindowManager
import com.omar.pic_color.capture.DisplaySpec
import kotlin.math.roundToInt

/**
 * The single overlay window that hosts the overlay engine's FlutterView:
 * bubble-sized while collapsed, the full real screen while expanded
 * (specs/001 research R7).
 */
class OverlayWindow(private val context: Context, private val root: View) {
    private val windowManager = context.getSystemService(WindowManager::class.java)
    private var bubbleSizePx = dp(DEFAULT_BUBBLE_DP)
    private var bubbleFraction = BubbleFraction(1.0, 0.3)
    private var attached = false

    var isExpanded = false
        private set

    private val params = WindowManager.LayoutParams(
        bubbleSizePx,
        bubbleSizePx,
        WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
        COLLAPSED_FLAGS,
        PixelFormat.TRANSLUCENT,
    ).apply {
        gravity = Gravity.TOP or Gravity.START
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            layoutInDisplayCutoutMode =
                WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) setFitInsetsTypes(0)
    }

    val bubbleOffset: BubbleOffset get() = BubbleOffset(params.x, params.y)

    fun show() {
        if (attached) return
        placeBubble()
        windowManager.addView(root, params)
        attached = true
    }

    fun remove() {
        if (!attached) return
        windowManager.removeViewImmediate(root)
        attached = false
    }

    fun expand() {
        val spec = displaySpec()
        isExpanded = true
        params.width = spec.width
        params.height = spec.height
        params.x = 0
        params.y = 0
        params.flags = EXPANDED_FLAGS
        params.alpha = 1f
        update()
    }

    fun collapse() {
        isExpanded = false
        params.width = bubbleSizePx
        params.height = bubbleSizePx
        params.flags = COLLAPSED_FLAGS
        params.alpha = 1f
        placeBubble()
        update()
    }

    /** Invisible and untouchable but still composed, so no surface is lost. */
    fun hideBubble() {
        params.alpha = 0f
        params.flags = params.flags or WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE
        update()
    }

    fun moveBubbleTo(offset: BubbleOffset) {
        if (isExpanded) return
        params.x = offset.x
        params.y = offset.y
        update()
    }

    fun setBubbleFraction(fraction: BubbleFraction) {
        bubbleFraction = fraction
        if (!isExpanded) {
            placeBubble()
            update()
        }
    }

    fun setBubbleSize(sizeDp: Int) {
        bubbleSizePx = dp(sizeDp + SHADOW_DP)
        if (!isExpanded) collapse()
    }

    /** Re-places the bubble after rotation, keeping its relative position. */
    fun onDisplayChanged() {
        if (isExpanded) expand() else {
            placeBubble()
            update()
        }
    }

    fun edgeSnap(): EdgeSnap {
        val spec = displaySpec()
        return EdgeSnap(spec.width, spec.height, bubbleSizePx, safeArea())
    }

    /** Bottom inset (navigation bar), for placing the ✕ target. */
    fun safeBottom(): Int = safeArea().bottom

    val bubbleSize: Int get() = bubbleSizePx

    fun rememberFraction(fraction: BubbleFraction) {
        bubbleFraction = fraction
    }

    fun displaySpec(): DisplaySpec {
        val density = context.resources.displayMetrics.densityDpi
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val bounds = windowManager.maximumWindowMetrics.bounds
            DisplaySpec(bounds.width(), bounds.height(), density)
        } else {
            val size = android.graphics.Point()
            @Suppress("DEPRECATION")
            windowManager.defaultDisplay.getRealSize(size)
            DisplaySpec(size.x, size.y, density)
        }
    }

    private fun placeBubble() {
        val offset = edgeSnap().fromFraction(bubbleFraction)
        params.x = offset.x
        params.y = offset.y
    }

    private fun safeArea(): SafeArea {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val insets = windowManager.maximumWindowMetrics.windowInsets
                .getInsetsIgnoringVisibility(
                    WindowInsets.Type.systemBars() or WindowInsets.Type.displayCutout(),
                )
            return SafeArea(insets.left, insets.top, insets.right, insets.bottom)
        }
        val id = context.resources.getIdentifier("status_bar_height", "dimen", "android")
        val top = if (id > 0) context.resources.getDimensionPixelSize(id) else dp(24)
        return SafeArea(0, top, 0, 0)
    }

    private fun update() {
        if (attached) windowManager.updateViewLayout(root, params)
    }

    private fun dp(value: Int): Int = (value * context.resources.displayMetrics.density).roundToInt()

    private companion object {
        /** 56dp bubble + room for its shadow (design: Bubble component). */
        const val DEFAULT_BUBBLE_DP = 64
        const val SHADOW_DP = 8

        const val COLLAPSED_FLAGS = WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
            WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS or
            WindowManager.LayoutParams.FLAG_HARDWARE_ACCELERATED

        // Focusable so the back key reaches the frozen view.
        const val EXPANDED_FLAGS = WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
            WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS or
            WindowManager.LayoutParams.FLAG_HARDWARE_ACCELERATED
    }
}
