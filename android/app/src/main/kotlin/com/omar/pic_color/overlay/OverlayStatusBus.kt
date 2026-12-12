package com.omar.pic_color.overlay

import android.os.Handler
import android.os.Looper

/** Bubble service state, relayed to the main app's engine (DATA.md §4 `statusChanged`). */
object OverlayStatusBus {
    const val STOPPED = "stopped"
    const val STARTING = "starting"
    const val RUNNING = "running"

    private val main = Handler(Looper.getMainLooper())

    @Volatile
    var status: String = STOPPED
        private set

    /** Set by MainActivity while its engine is attached. */
    var mainAppListener: ((String) -> Unit)? = null

    /** Set by MainActivity: sends an event with no arguments to the app engine. */
    var mainAppEvents: ((String) -> Unit)? = null

    /** Relays [event] (e.g. `libraryChanged`) to the main app, if it is open. */
    fun sendToMainApp(event: String) {
        main.post { mainAppEvents?.invoke(event) }
    }

    /** Set by the service for its own overlay engine. */
    var overlayListener: ((String) -> Unit)? = null

    /** Set by the Quick Settings tile while its panel is open (F28). */
    var tileListener: (() -> Unit)? = null

    fun publish(value: String) {
        status = value
        main.post {
            mainAppListener?.invoke(value)
            overlayListener?.invoke(value)
            tileListener?.invoke()
        }
    }
}
