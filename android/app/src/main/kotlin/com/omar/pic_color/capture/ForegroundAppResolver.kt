package com.omar.pic_color.capture

import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.Process

/** The app on screen when a frame was taken (FR-017). Needs Usage Access. */
object ForegroundAppResolver {
    private const val LOOKBACK_MS = 60 * 60 * 1000L

    fun hasUsageAccess(context: Context): Boolean {
        val appOps = context.getSystemService(AppOpsManager::class.java)
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                context.packageName,
            )
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                context.packageName,
            )
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    /** The app on screen: package, label and `versionName` (F34). */
    data class SourceApp(val packageName: String?, val label: String?, val version: String?)

    /** All null without access or history. */
    fun resolve(context: Context): SourceApp {
        if (!hasUsageAccess(context)) return SourceApp(null, null, null)
        val packageName = latestForegroundPackage(context) ?: return SourceApp(null, null, null)
        return SourceApp(packageName, labelOf(context, packageName), versionOf(context, packageName))
    }

    private fun versionOf(context: Context, packageName: String): String? = try {
        context.packageManager.getPackageInfo(packageName, 0).versionName
    } catch (_: PackageManager.NameNotFoundException) {
        null
    }

    private fun latestForegroundPackage(context: Context): String? {
        val usage = context.getSystemService(UsageStatsManager::class.java)
        val end = System.currentTimeMillis()
        val events = usage.queryEvents(end - LOOKBACK_MS, end)
        val event = UsageEvents.Event()
        var latest: String? = null
        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            @Suppress("DEPRECATION")
            val resumed = event.eventType == UsageEvents.Event.MOVE_TO_FOREGROUND
            if (resumed && event.packageName != context.packageName) latest = event.packageName
        }
        return latest
    }

    // Package visibility may hide other apps' labels; the package name still identifies them.
    private fun labelOf(context: Context, packageName: String): String? = try {
        val manager = context.packageManager
        manager.getApplicationLabel(manager.getApplicationInfo(packageName, 0)).toString()
    } catch (_: PackageManager.NameNotFoundException) {
        null
    }
}
