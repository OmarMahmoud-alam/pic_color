package com.omar.pic_color

import com.omar.pic_color.overlay.ColorSpeaker

import com.omar.pic_color.widget.PaletteWidgetProvider

import android.content.Intent
import android.net.Uri
import android.provider.Settings
import com.omar.pic_color.capture.ForegroundAppResolver
import com.omar.pic_color.overlay.OverlayStatusBus
import com.omar.pic_color.overlay.PicColorOverlayService
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** Main app: answers `pic_color/overlay` (docs/DATA.md §4). */
class MainActivity : FlutterActivity() {
    private var overlayChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "pic_color/overlay")
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "start" -> if (Settings.canDrawOverlays(this)) {
                    PicColorOverlayService.start(this)
                    result.success(true)
                } else {
                    result.error("PERMISSION_DENIED", "Display over other apps is off", null)
                }
                "stop" -> {
                    PicColorOverlayService.stop(this)
                    result.success(null)
                }
                "status" -> result.success(OverlayStatusBus.status)
                "canDrawOverlays" -> result.success(Settings.canDrawOverlays(this))
                "openOverlaySettings" -> {
                    startActivity(
                        Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName")),
                    )
                    result.success(null)
                }
                "hasUsageAccess" -> result.success(ForegroundAppResolver.hasUsageAccess(this))
                "openUsageAccessSettings" -> {
                    startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
                    result.success(null)
                }
                "shareText" -> {
                    val send = Intent(Intent.ACTION_SEND).apply {
                        type = "text/plain"
                        putExtra(Intent.EXTRA_TEXT, call.argument<String>("text"))
                    }
                    startActivity(Intent.createChooser(send, null))
                    result.success(null)
                }
                // The main app saves too (gallery photos, F27); its own
                // library hears the database, the overlay keeps no list.
                "notifyLibraryChanged" -> {
                    PaletteWidgetProvider.updateAll(this)
                    result.success(null)
                }
                "hasSpeechVoice" -> ColorSpeaker.hasOfflineVoice(
                    this,
                    call.argument<String>("language") ?: "ar",
                ) { found -> result.success(found) }
                "openSpeechSettings" -> {
                    runCatching { startActivity(Intent("com.android.settings.TTS_SETTINGS")) }
                        .onFailure { startActivity(Intent(Settings.ACTION_SETTINGS)) }
                    result.success(null)
                }
                "notifySettingsChanged" -> {
                    PicColorOverlayService.instance?.notifySettingsChanged()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        overlayChannel = channel
        OverlayStatusBus.mainAppListener = { status ->
            overlayChannel?.invokeMethod("statusChanged", mapOf("status" to status))
        }
        OverlayStatusBus.mainAppEvents = { event -> overlayChannel?.invokeMethod(event, null) }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        OverlayStatusBus.mainAppListener = null
        OverlayStatusBus.mainAppEvents = null
        overlayChannel?.setMethodCallHandler(null)
        overlayChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
