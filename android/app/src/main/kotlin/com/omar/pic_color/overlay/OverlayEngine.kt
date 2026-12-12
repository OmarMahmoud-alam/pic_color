package com.omar.pic_color.overlay

import android.content.Context
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterTextureView
import io.flutter.embedding.android.FlutterView
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineGroup
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel

/**
 * The second Flutter engine, running `overlayMain` (lib/main.dart). Created
 * when the bubble starts so the tap never pays the engine start-up cost
 * (specs/001 research R6).
 */
class OverlayEngine(context: Context) {
    private val engine: FlutterEngine

    // TextureView keeps the collapsed window's corners transparent.
    val view: FlutterView = FlutterView(context, FlutterTextureView(context))

    val window: MethodChannel
    val capture: MethodChannel
    val overlay: MethodChannel

    init {
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(context.applicationContext)
        loader.ensureInitializationComplete(context.applicationContext, null)
        val entrypoint = DartExecutor.DartEntrypoint(loader.findAppBundlePath(), ENTRYPOINT)
        engine = FlutterEngineGroup(context).createAndRunEngine(
            FlutterEngineGroup.Options(context).setDartEntrypoint(entrypoint),
        )
        val messenger = engine.dartExecutor.binaryMessenger
        window = MethodChannel(messenger, "pic_color/window")
        capture = MethodChannel(messenger, "pic_color/capture")
        overlay = MethodChannel(messenger, "pic_color/overlay")
        view.attachToFlutterEngine(engine)
        engine.lifecycleChannel.appIsResumed()
    }

    fun popRoute() = engine.navigationChannel.popRoute()

    fun destroy() {
        window.setMethodCallHandler(null)
        capture.setMethodCallHandler(null)
        overlay.setMethodCallHandler(null)
        view.detachFromFlutterEngine()
        engine.lifecycleChannel.appIsDetached()
        engine.destroy()
    }

    private companion object {
        const val ENTRYPOINT = "overlayMain"
    }
}
