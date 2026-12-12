# Implementation Plan: Native Overlay Gate (Phase 1)

**Branch**: `001-native-overlay-gate` | **Date**: 2026-12-11 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/001-native-overlay-gate/spec.md`

## Summary

Prove the risky core before any feature is built on it: a Kotlin foreground service hosts a
second Flutter engine (`overlayMain`) in one `TYPE_APPLICATION_OVERLAY` window. The window is
bubble-sized while idle and expands to full screen when the user taps it. A tap hides the bubble,
grabs one RGBA frame from a session-long `MediaProjection` → `VirtualDisplay` → `ImageReader`
pipeline and sends it to Dart. Dart then shows it frozen, with the mode bar inactive. The main
app gains a permissions onboarding and a home screen with a real on/off switch. The gate is met
when tap-to-frozen is under 400 ms in 9/10 taps on a Pixel 6a-class phone and the memory cost is
recorded. The two Android 14+ rules found in research change one PLAN decision: the service
starts with FGS type `specialUse` and gains `mediaProjection` only after consent (research R2).

## Technical Context

**Language/Version**: Dart 3 / Flutter 3.47.7; Kotlin (AGP/Kotlin versions from the starter's
Gradle files); Android minSdk 26, compileSdk/targetSdk latest

**Primary Dependencies**: flutter_bloc, get_it, go_router, shared_preferences (via the starter's
`LocalStorage`). Android only: `androidx.core` (NotificationCompat). No new pub packages. No
overlay plugin (constitution I).

**Storage**: `LocalStorage` (SharedPreferences) for bubble position, size and last mode. Captured
frames stay in memory only (constitution III). No DB writes in this phase.

**Testing**: `flutter test` for cubits, platform contract and the frame/position value objects;
JUnit (Android `test/` source set) for the pure Kotlin row-stride copy and edge-snap math. Gate
checks run manually on a device per [quickstart.md](quickstart.md).

**Target Platform**: Android 8.0+ (API 26); behaviour checked on API 34/35 and on one API 29-33
device or emulator

**Project Type**: mobile-app (Flutter + Android native host)

**Performance Goals**: tap → frozen frame < 400 ms (9/10 taps); bubble drag 60 fps; capture of a
1440p frame without OOM

**Constraints**: offline, no frame written to disk, the bubble never in the frame, `FLAG_SECURE`
respected, one capture at a time, extra memory recorded (target ≤ 60 MB)

**Scale/Scope**: 4 native classes plus 1 activity; 4 Flutter features touched (`permissions` new,
`home` filled, `overlay_bubble` new, `inspector` new, phase-1 shell only); 1 new entry point

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Status | How this plan complies |
|---|---|---|
| I. Native does platform work only | PASS | Kotlin: service, windows, drag/snap of the window, capture, permissions. Dart: all UI, blank-frame detection (`ScreenFrame.isBlank`), state. Contract updated in DATA.md §4 + [contracts/](contracts/) + contract test in the same change |
| II. Snapshot-first | PASS | One frame per tap; bubble hidden and a newer frame awaited before reading (R4) |
| III. Privacy by default | PASS | No network permission added; frame lives in memory and is dropped on close; blocked frames reported, not bypassed; every permission explained first |
| IV. Starter architecture | PASS | New features generated with `create_feature.dart`; one cubit per concern; bridges are GetIt services; listener sections own side effects |
| V. Pure tested color math | PASS | Reuses `core/color` (`ScreenFrame`, `isBlank`); no new math in Kotlin |
| VI. Measured gates | PASS | FR-024 timing log + meminfo procedure in quickstart; phase 2 blocked until results are in PROGRESS.md |
| VII. Arabic-first RTL | PASS | All strings in ARB; layouts directional; screens follow the FigCraft file |
| Platform constraint "FGS type mediaProjection" | EXCEPTION | See Complexity Tracking: Android 14 forbids starting that type before consent |

Post-design re-check: still PASS. The added channel methods/events are listed in
[contracts/platform-channels.md](contracts/platform-channels.md) and will be mirrored in DATA.md §4.

## Project Structure

### Documentation (this feature)

```text
specs/001-native-overlay-gate/
├── plan.md              # This file
├── research.md          # Phase 0: decisions R1–R9
├── data-model.md        # Phase 1: entities, state machines
├── quickstart.md        # Phase 1: device validation + gate measurement
├── contracts/
│   └── platform-channels.md   # Phase-1 delta to DATA.md §4
└── tasks.md             # /speckit-tasks output
```

### Source Code (repository root)

```text
android/app/src/main/
├── AndroidManifest.xml                     # permissions + service + activity (DATA.md §6, R2)
└── kotlin/com/omar/pic_color/
    ├── MainActivity.kt                     # pic_color/overlay handler (start/stop/status/perms)
    ├── overlay/
    │   ├── PicColorOverlayService.kt       # FGS, notification, owns engine/window/capturer
    │   ├── OverlayEngine.kt                # FlutterEngineGroup → overlayMain, channels
    │   ├── OverlayWindow.kt                # WindowManager params, expand/collapse/hide
    │   ├── BubbleDragFrame.kt              # FrameLayout: drag, edge snap, ✕ target, tap
    │   └── EdgeSnap.kt                     # pure math (unit-tested)
    └── capture/
        ├── ProjectionPermissionActivity.kt # transparent; createScreenCaptureIntent (R3)
        ├── ScreenCapturer.kt               # MediaProjection/VirtualDisplay/ImageReader
        └── RgbaPacker.kt                   # strip rowStride padding (unit-tested)
android/app/src/test/kotlin/com/omar/pic_color/   # RgbaPackerTest, EdgeSnapTest

lib/
├── overlay_main.dart                       # @pragma entry point → OverlayApp
├── core/platform/                          # + bubble events, notification perms, trace
├── core/locator/overlay_locator.dart       # overlay engine's own GetIt setup
└── features/
    ├── permissions/                        # NEW (F07): steps, refresh on resume
    ├── home/                               # bubble card + switch (status stream)
    ├── overlay_bubble/                     # NEW (F01, overlay engine): tap → capture flow
    └── inspector/                          # NEW (F02 shell, overlay engine): frozen view
test/
├── core/platform/platform_contract_test.dart   # extended
└── features/{permissions,home,overlay_bubble,inspector}/...
```

**Structure Decision**: Single Flutter app with two Dart entry points (`main`, `overlayMain`)
sharing `lib/core`. Native code is grouped by responsibility (`overlay/`, `capture/`) as
PLAN.md §3 already lays out. `features/intro` (the starter's splash + onboarding) stays; the
splash's start destination gains a `permissions` branch.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|---|---|---|
| Service starts as FGS type `specialUse`, adds `mediaProjection` only after consent (PLAN §2 / constitution constraints say type `mediaProjection`) | Android 14+ throws `SecurityException` when an FGS of type `mediaProjection` starts before the user accepted the capture intent. Consent happens on the first bubble tap, not at service start (F02) | Asking for capture consent at "Start" would show the system dialog before the user ever saw the bubble, and it would still be needed again each session; starting without any type is not allowed when targeting 34+ |
| Bubble drag handled natively (`BubbleDragFrame`) instead of in Flutter | Moving an overlay window needs `WindowManager.updateViewLayout` per pointer move; doing it from Dart costs a channel round-trip per move and risks the 60 fps target | Flutter-side drag was the default; kept as the fallback if native drag cannot host the FlutterView cleanly |

Follow-up after this plan: amend PLAN.md §2 and the constitution's platform constraint (PATCH →
1.0.1) to say "FGS types `specialUse` + `mediaProjection`", and move the F01 long-press menu to
phase 2 in FEATURES.md.
