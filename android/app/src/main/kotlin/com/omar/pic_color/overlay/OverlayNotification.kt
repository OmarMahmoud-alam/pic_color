package com.omar.pic_color.overlay

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import androidx.core.app.NotificationCompat
import com.omar.pic_color.MainActivity
import com.omar.pic_color.R

/** The persistent notification the foreground service requires (F01). */
object OverlayNotification {
    const val ID = 4101
    private const val CHANNEL_ID = "pic_color_bubble"

    fun build(context: Context): Notification {
        ensureChannel(context)
        val flags = PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        val stop = PendingIntent.getService(
            context,
            1,
            Intent(context, PicColorOverlayService::class.java).setAction(PicColorOverlayService.ACTION_STOP),
            flags,
        )
        val open = PendingIntent.getActivity(
            context,
            2,
            Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            flags,
        )
        return NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_bubble)
            .setContentTitle(context.getString(R.string.bubble_notification_title))
            .setContentText(context.getString(R.string.bubble_notification_text))
            .setContentIntent(open)
            .setOngoing(true)
            .setSilent(true)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .addAction(0, context.getString(R.string.bubble_notification_stop), stop)
            .addAction(0, context.getString(R.string.bubble_notification_open), open)
            .build()
    }

    private fun ensureChannel(context: Context) {
        val manager = context.getSystemService(NotificationManager::class.java)
        if (manager.getNotificationChannel(CHANNEL_ID) != null) return
        manager.createNotificationChannel(
            NotificationChannel(
                CHANNEL_ID,
                context.getString(R.string.bubble_notification_channel),
                NotificationManager.IMPORTANCE_LOW,
            ),
        )
    }
}
