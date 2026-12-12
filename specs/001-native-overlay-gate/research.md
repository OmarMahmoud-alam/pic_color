# Research: Native Overlay Gate (Phase 1)

Each entry: Decision / Rationale / Alternatives considered. Platform facts are from the Android
developer docs (media projection guide, MediaProjectionConfig reference, FGS types). Re-check them
against the current docs during implementation.

## R1. Force whole-screen capture on Android 14+

- **Decision**: On API 34+, build the consent intent with
  `createScreenCaptureIntent(MediaProjectionConfig.createConfigForDefaultDisplay())`. Below 34, use
  the plain `createScreenCaptureIntent()`.
- **Rationale**: Android 14 lets the user share a single app by default, which makes every other
  app capture black. The default-display config restricts the choice to the whole screen and
  removes the main cause of black frames (PLAN §5 risk 1).
- **Alternatives**: Keep the user's choice and only explain black frames. Rejected because the
  bubble's whole point is reading any app. The black-frame message (FR-012) stays for
  `FLAG_SECURE` apps and for OEM builds that ignore the config.

## R2. Foreground service type

- **Decision**: Declare `android:foregroundServiceType="specialUse|mediaProjection"`. Call
  `startForeground` with `FOREGROUND_SERVICE_TYPE_SPECIAL_USE` when the bubble starts. After the
  user accepts the capture consent, call `startForeground` again with
  `SPECIAL_USE | MEDIA_PROJECTION` **before** `getMediaProjection`. Add the
  `PROPERTY_SPECIAL_USE_FGS_SUBTYPE` property ("floating color picker bubble over other apps").
  Below API 34, no type is passed for the bubble-only stage.
- **Rationale**: On Android 14+ a `mediaProjection`-type FGS may only start after the consent
  intent was accepted, but the bubble must run before the first tap.
- **Alternatives**: Ask for consent at "Start". Rejected: it is still per-session, and it shows a
  scary system dialog before the user sees any value. Consider two services (bubble, capture):
  more lifecycle to coordinate for no gain.
- **Play note**: `specialUse` needs a justification in the Play Console. Record it in the release
  checklist.

## R3. Getting consent from a service

- **Decision**: Use a transparent, `excludeFromRecents`, non-exported
  `ProjectionPermissionActivity`. It launches the consent intent, returns
  `(resultCode, data)` to the service through a bound callback, then finishes. The service keeps
  the `MediaProjection` for the whole bubble session.
- **Rationale**: Consent needs `startActivityForResult`, and services have no activity.
- **Alternatives**: Bring `MainActivity` to the front. Rejected because it pulls the user out of
  the app they were inspecting.

## R4. One fresh frame per tap without the bubble

- **Decision**: Run one `VirtualDisplay` + `ImageReader(RGBA_8888, maxImages = 2)` for the whole
  session (Android 14+ allows only one `createVirtualDisplay` per projection, and the consent
  `Intent` may be used once). Register `MediaProjection.Callback` before
  `createVirtualDisplay` (required on 14+). The capture steps are:
  1. Set the bubble view to `INVISIBLE` and record `hiddenAt = SystemClock.uptimeNanos()`.
  2. Wait for the first `Image` whose `timestamp > hiddenAt`. Hiding the bubble changes the
     screen, so a frame always arrives.
  3. Copy it, close it, and return.
  4. If no frame arrives within 300 ms, use `acquireLatestImage()` taken after `hiddenAt`, or fail
     with `CAPTURE_FAILED`.
- **Rationale**: This guarantees FR-008 and avoids a stale frame that still shows the bubble.
- **Alternatives**: `PixelCopy` or the screenshot API. Not available for other apps' windows.
  Create a new VirtualDisplay per tap: not allowed on Android 14+, and slower.

## R5. Sending the frame to Dart

- **Decision**: `RgbaPacker` copies `planes[0]` row by row into a tightly packed
  `width*height*4` `ByteArray`, dropping the `rowStride - width*4` padding. It is returned through
  the StandardMessageCodec as `Uint8List` with width, height and densityDpi. In Dart,
  `ui.decodeImageFromPixels(..., PixelFormat.rgba8888)` produces the image to draw. The same bytes
  back `ScreenFrame` for later color reads.
- **Rationale**: One copy each way is about 10 MB for 1080×2400, an estimated 20–40 ms. The
  stride bug is the classic source of skewed images, so it gets a unit test.
- **Alternatives**: Share memory with a `Texture` or `SurfaceProducer`. That is faster to draw,
  but Dart still needs the pixels for color math in phase 2, so revisit only if the gate fails on
  the copy cost.

## R6. Second engine startup cost

- **Decision**: Create the overlay engine through `FlutterEngineGroup` when the service starts
  (warm-up), run `overlayMain`, and attach it to a `FlutterView` in the overlay window. Keep it
  alive until the bubble stops. Mark the engine lifecycle resumed while the window is shown.
- **Rationale**: The engine cold start (hundreds of ms) then happens at "Start", not on the tap.
  `FlutterEngineGroup` shares the VM and isolate snapshot with the main engine, which keeps the
  extra memory lower (PLAN §5 risk 3).
- **Alternatives**: Use `FlutterEngine` directly, which costs more memory. Create the engine on
  tap: that misses the 400 ms gate.

## R7. One window that resizes vs two windows

- **Decision**: Use one overlay window holding one `FlutterView`. `collapse` gives it bubble size
  at the stored position with `FLAG_NOT_FOCUSABLE`. `expand` gives it `MATCH_PARENT`, focusable,
  so system back works. Dart renders the bubble route or the inspector route in the same engine.
- **Rationale**: Flutter on Android draws one view per engine reliably, and a second engine
  doubles memory.
- **Alternatives**: A native `ImageView` bubble plus a Flutter window only for the inspector.
  This is cheaper while idle, but the bubble design (spectrum ring, menu in phase 2) lives in
  Flutter. Kept as a fallback if idle memory misses SC-006.

## R8. Bubble drag, snap and stop target

- **Decision**: `BubbleDragFrame` wraps the `FlutterView` and intercepts touches after touch slop.
  - **Drag:** moves the window with `updateViewLayout`, throttled to the display's vsync by
    `Choreographer`.
  - **Release:** snaps to the nearest side edge with a `ValueAnimator` (≈200 ms, decelerate),
    clamped to `WindowInsets` safe area/cutouts.
  - **Stop target:** shows a small native ✕ window at the bottom while dragging; a release inside
    it sends `stopRequested`.
  - **Tap:** a tap below touch slop is sent to Dart as `bubbleTapped`.
  - **After the snap:** sends `bubbleMoved {x, y}` as fractions, and Dart saves them.
- **Rationale**: It hits 60 fps without channel traffic per pointer move, and position math stays
  testable (`EdgeSnap`).
- **Alternatives**: Drag in Flutter with a `moveBubble` call per pointer move. Rejected for
  latency and jank risk; kept as the fallback.

## R9. Permissions checks and the gate measurement

- **Decision**:
  - **Overlay:** check with `Settings.canDrawOverlays`, open `ACTION_MANAGE_OVERLAY_PERMISSION`.
  - **Notifications** (API 33+): `MainActivity` handles `requestNotificationPermission` with
    `ActivityCompat.requestPermissions` and returns the result. Below 33 it is reported as granted.
  - **Usage access:** check with `AppOpsManager.OPSTR_GET_USAGE_STATS`.
  - **Refresh:** the permissions cubit reloads all states on `AppLifecycleState.resumed`.
  - **Timing:** the native side stores `tapAt` when sending `bubbleTapped`. Dart calls
    `reportFrozenShown` after the first inspector frame (`WidgetsBinding.endOfFrame`), and the
    service logs `PicColorGate tapToFrozen=<ms>` plus a stage breakdown (hide, frame wait, pack,
    channel, decode, first frame).
  - **Memory:** `adb shell dumpsys meminfo com.omar.pic_color` with the bubble stopped, running,
    and expanded.
- **Rationale**: No `permission_handler` dependency is needed for three checks. The breakdown
  tells us which stage to fix if the gate fails.
- **Alternatives**: `permission_handler`. Rejected as an extra dependency for one runtime
  permission.
