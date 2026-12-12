package com.omar.pic_color.capture

import android.os.SystemClock
import android.util.Log

/**
 * Phase-1 gate timing (FR-024): bubble tap → first frame of the frozen view,
 * with a per-stage breakdown. Read with `adb logcat -s PicColorGate`.
 */
object GateTrace {
    private const val TAG = "PicColorGate"
    private var tapAt = 0L
    private val marks = LinkedHashMap<String, Long>()

    @Synchronized
    fun tap() {
        tapAt = SystemClock.elapsedRealtime()
        marks.clear()
    }

    /** Keeps the first time each stage is reached. */
    @Synchronized
    fun mark(stage: String) {
        if (tapAt == 0L || marks.containsKey(stage)) return
        marks[stage] = SystemClock.elapsedRealtime() - tapAt
    }

    @Synchronized
    fun frozenShown() {
        if (tapAt == 0L) return
        val total = SystemClock.elapsedRealtime() - tapAt
        val stages = marks.entries.joinToString(" ") { "${it.key}=${it.value}" }
        Log.i(TAG, "tapToFrozen=$total $stages")
        tapAt = 0L
    }

    /** Drops a measurement that never reached the frozen view. */
    @Synchronized
    fun cancel() {
        tapAt = 0L
    }
}
