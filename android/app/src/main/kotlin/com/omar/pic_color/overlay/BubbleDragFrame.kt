package com.omar.pic_color.overlay

import android.annotation.SuppressLint
import android.content.Context
import android.view.KeyEvent
import android.view.MotionEvent
import android.view.ViewConfiguration
import android.widget.FrameLayout
import kotlin.math.abs

/**
 * Root of the overlay window. While collapsed it takes every touch itself:
 * a short touch is a tap, anything past touch slop drags the window
 * (specs/001 research R8). While expanded, touches go to Flutter.
 */
class BubbleDragFrame(context: Context, private val listener: Listener) : FrameLayout(context) {

    interface Listener {
        fun bubbleOffset(): BubbleOffset
        fun onBubbleTap()
        fun onBubbleDrag(offset: BubbleOffset)
        /** [cancelled]: the system took the gesture away, so the ✕ target never counts. */
        fun onBubbleDragEnd(cancelled: Boolean)
        fun onBack(): Boolean
    }

    var collapsed = true

    private val touchSlop = ViewConfiguration.get(context).scaledTouchSlop
    private var downRawX = 0f
    private var downRawY = 0f
    private var start = BubbleOffset(0, 0)
    private var dragging = false

    override fun onInterceptTouchEvent(event: MotionEvent): Boolean = collapsed

    @SuppressLint("ClickableViewAccessibility")
    override fun onTouchEvent(event: MotionEvent): Boolean {
        if (!collapsed) return super.onTouchEvent(event)
        when (event.actionMasked) {
            MotionEvent.ACTION_DOWN -> {
                downRawX = event.rawX
                downRawY = event.rawY
                start = listener.bubbleOffset()
                dragging = false
            }
            MotionEvent.ACTION_MOVE -> {
                val dx = event.rawX - downRawX
                val dy = event.rawY - downRawY
                if (!dragging && (abs(dx) > touchSlop || abs(dy) > touchSlop)) dragging = true
                if (dragging) {
                    listener.onBubbleDrag(BubbleOffset(start.x + dx.toInt(), start.y + dy.toInt()))
                }
            }
            MotionEvent.ACTION_UP -> if (dragging) listener.onBubbleDragEnd(cancelled = false) else listener.onBubbleTap()
            MotionEvent.ACTION_CANCEL -> if (dragging) listener.onBubbleDragEnd(cancelled = true)
        }
        return true
    }

    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        if (event.keyCode == KeyEvent.KEYCODE_BACK && !collapsed) {
            if (event.action == KeyEvent.ACTION_UP) listener.onBack()
            return true
        }
        return super.dispatchKeyEvent(event)
    }
}
