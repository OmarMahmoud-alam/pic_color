package com.omar.pic_color.tile

import android.app.PendingIntent
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.provider.Settings
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import com.omar.pic_color.MainActivity
import com.omar.pic_color.overlay.OverlayStatusBus
import com.omar.pic_color.overlay.PicColorOverlayService

/**
 * F28: a Quick Settings tile that starts and stops the bubble. Its state
 * follows [OverlayStatusBus], so it matches the service however the bubble
 * was started or stopped.
 */
class BubbleTileService : TileService() {

    override fun onStartListening() {
        super.onStartListening()
        OverlayStatusBus.tileListener = { refresh() }
        refresh()
    }

    override fun onStopListening() {
        OverlayStatusBus.tileListener = null
        super.onStopListening()
    }

    override fun onClick() {
        super.onClick()
        if (OverlayStatusBus.status != OverlayStatusBus.STOPPED) {
            PicColorOverlayService.stop(this)
            return
        }
        if (!Settings.canDrawOverlays(this)) {
            // The app walks the user through the permission first.
            openApp()
            return
        }
        PicColorOverlayService.start(this)
    }

    private fun refresh() {
        val tile = qsTile ?: return
        tile.state = when (OverlayStatusBus.status) {
            OverlayStatusBus.STOPPED -> Tile.STATE_INACTIVE
            else -> Tile.STATE_ACTIVE
        }
        tile.updateTile()
    }

    private fun openApp() {
        val intent = Intent(this, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startActivityAndCollapse(
                PendingIntent.getActivity(this, 0, intent, PendingIntent.FLAG_IMMUTABLE),
            )
        } else {
            @Suppress("DEPRECATION")
            startActivityAndCollapse(intent)
        }
    }

    companion object {
        /** Asks the system to refresh the tile while its panel is closed. */
        fun requestUpdate(context: Context) {
            TileService.requestListeningState(
                context,
                ComponentName(context, BubbleTileService::class.java),
            )
        }
    }
}
