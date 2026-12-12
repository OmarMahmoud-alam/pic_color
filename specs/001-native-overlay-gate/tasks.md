---

description: "Task list for Native Overlay Gate (Phase 1)"
---

# Tasks: Native Overlay Gate (Phase 1)

**Input**: Design documents from `/specs/001-native-overlay-gate/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/, quickstart.md

**Tests**: Included. Constitution V and the quality gates require unit tests for pure logic
(Kotlin packers and snap math, Dart cubits, and the channel contract). Device behaviour is checked
with quickstart.md.

**Organization**: Tasks are grouped by user story so each story can be built and checked on its
own.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: US1 freeze, US2 onboarding, US3 bubble handling

## Path Conventions

Flutter code lives in `lib/` and `test/`. Native code lives in
`android/app/src/main/kotlin/com/omar/pic_color/`, abbreviated `kt/` below, and native tests in
`android/app/src/test/kotlin/com/omar/pic_color/`, abbreviated `kt-test/`.

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Manifest, Gradle test support and the empty feature folders

- [x] T001 Add permissions `SYSTEM_ALERT_WINDOW`, `POST_NOTIFICATIONS`, `FOREGROUND_SERVICE`,
  `FOREGROUND_SERVICE_SPECIAL_USE` and `FOREGROUND_SERVICE_MEDIA_PROJECTION`, plus `<service>`
  (`foregroundServiceType="specialUse|mediaProjection"` with the special-use subtype property) and
  the transparent `ProjectionPermissionActivity`, in `android/app/src/main/AndroidManifest.xml`
  (DATA.md §6, research R2)
- [x] T002 [P] Add the JUnit test dependency and the `src/test/kotlin` source set in
  `android/app/build.gradle.kts`
- [x] T003 [P] Generate features `permissions`, `overlay_bubble` and `inspector` with
  `dart run tool/create_feature.dart <name> --local --no-remote`, then delete the generator
  placeholders that phase 1 does not use
- [x] T004 [P] Add the phase-1 ARB keys (permission steps, privacy line, bubble status, blocked
  capture, consent declined, try again, capture again, notification texts) to `lib/translate/l10n/app_ar.arb`
  and `lib/translate/l10n/app_en.arb`, then run
  `flutter gen-l10n && dart run tool/generate_locale_keys.dart`
- [x] T005 [P] Add the notification channel strings and the ✕ target drawable in
  `android/app/src/main/res/values/strings.xml`, `values-ar/strings.xml` and
  `res/drawable/stop_target.xml`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: The service, the second engine, the window and the channel contract. Every story
needs these.

**⚠️ CRITICAL**: No user story work can begin until this phase is complete.

- [x] T006 Update `lib/core/platform/platform_channels.dart` with the new method and event names
  from `contracts/platform-channels.md`
- [x] T007 [P] Add `BubblePosition` (fractions, clamp, defaults 1.0/0.3) in
  `lib/core/platform/bubble_position.dart` and export it from `platform.dart`
- [x] T008 [P] Extend `OverlayWindow` with `bubbleTaps`, `bubbleMoves`, `stopRequests` and
  `configurationChanges` streams fed by native events in `lib/core/platform/overlay_window.dart`
- [x] T009 [P] Extend `OverlayBridge` with `hasNotificationPermission` and
  `requestNotificationPermission` in `lib/core/platform/overlay_bridge.dart`
- [x] T010 [P] Add `reportFrozenShown` to `ScreenCaptureService` in
  `lib/core/platform/screen_capture_service.dart`
- [x] T011 Extend `test/core/platform/platform_contract_test.dart` for every new method and event
  (mocked channels), including the `BubblePosition` round-trip
- [x] T012 Create the overlay engine's own DI in `lib/core/locator/overlay_locator.dart`
  (LocalStorage, OverlayWindow, ScreenCaptureService, OverlayBridge; no network or session)
- [x] T013 Create `lib/overlay_main.dart` with `@pragma('vm:entry-point') overlayMain()`:
  - init the logger,
  - `setupOverlayLocator`,
  - `runApp(OverlayApp)`, its own `GoRouter` with the bubble route `/` and the inspector route,
    using the theme, locale and RTL setup the main app uses.
- [x] T014 Create `kt/overlay/OverlayEngine.kt`:
  - a `FlutterEngineGroup`-backed engine running `overlayMain`,
  - registration of the `window`/`capture`/`overlay` channels,
  - lifecycle resumed/paused (research R6).
- [x] T015 Create `kt/overlay/OverlayWindow.kt`:
  - `TYPE_APPLICATION_OVERLAY` params,
  - `collapse` (bubble size, not focusable, at the saved position),
  - `expand` (match parent, focusable, back key goes to Flutter),
  - `hideBubble` / `showBubble` (research R7).
- [x] T016 Create `kt/overlay/PicColorOverlayService.kt`:
  - foreground notification with Stop / Open app actions,
  - `startForeground(SPECIAL_USE)` on API 34+,
  - owns the engine and window,
  - `statusChanged` broadcast to both engines,
  - `stop` releases everything (FR-006, research R2).
- [x] T017 Implement the `pic_color/overlay` handler in `kt/MainActivity.kt`:
  - `start`, `stop`, `status`,
  - `canDrawOverlays`, `openOverlaySettings`,
  - `hasNotificationPermission`, `requestNotificationPermission`,
  - `hasUsageAccess`, `openUsageAccessSettings`,
  - `notifySettingsChanged`.
- [x] T018 Smoke check: `flutter build apk --debug`, then start the service from a debug call;
  an empty overlay window appears and stops cleanly

**Checkpoint**: The service, engine and window run and stop. User stories can start.

---

## Phase 3: User Story 1 - Freeze any screen with one tap (Priority: P1) 🎯 MVP

**Goal**: A tap on the bubble shows the current screen frozen full-screen, without the bubble, in
under 400 ms.

**Independent Test**: Grant permissions in system settings, start the bubble from a debug call,
then run quickstart.md Scenario B.

### Tests for User Story 1

- [x] T019 [P] [US1] `RgbaPackerTest`: padded rowStride, no padding, 1×1 and odd widths in
  `kt-test/capture/RgbaPackerTest.kt`
- [x] T020 [P] [US1] Overlay bubble cubit tests in
  `test/features/overlay_bubble/overlay_bubble_cubit_test.dart`:
  - tap → loading → frozen,
  - blank frame → blocked,
  - PERMISSION_DENIED → failure with retry,
  - second tap while busy is ignored.
- [x] T021 [P] [US1] Inspector cubit tests in `test/features/inspector/inspector_cubit_test.dart`:
  - decodes the frame,
  - drops the image on close,
  - closes on `configurationChanged`.

### Implementation for User Story 1

- [x] T022 [P] [US1] Create `RgbaPacker` (strip rowStride padding into a packed
  `width*height*4` array) in `kt/capture/RgbaPacker.kt`
- [x] T023 [P] [US1] Create `ProjectionPermissionActivity` in
  `kt/capture/ProjectionPermissionActivity.kt`:
  - uses `createConfigForDefaultDisplay()` on API 34+ and the plain intent below,
  - returns the result to the service, then finishes (research R1, R3).
- [x] T024 [US1] Create `ScreenCapturer` in `kt/capture/ScreenCapturer.kt`:
  - session projection, registering its callback before `createVirtualDisplay`,
  - one VirtualDisplay + ImageReader per session,
  - capture: hide → wait for a frame newer than `hiddenAt` (300 ms timeout) → pack → show;
    a busy flag blocks parallel captures,
  - resize on rotation,
  - release on stop or when `onStop` revokes the projection (research R4; depends on T022, T023).
- [x] T025 [US1] Wire the `pic_color/capture` handler in `PicColorOverlayService`:
  - on first consent, call `startForeground(SPECIAL_USE | MEDIA_PROJECTION)` before
    `getMediaProjection`,
  - map consent declined → `PERMISSION_DENIED`, timeout or IO → `CAPTURE_FAILED`,
  - add the foreground package and label when usage access is granted (FR-017).
- [x] T026 [US1] Add gate tracing to `PicColorOverlayService`: store `tapAt` on `bubbleTapped`;
  on `reportFrozenShown` log `PicColorGate tapToFrozen=<ms>` with the hide, wait, pack, channel,
  decode and first-frame stages (FR-024)
- [x] T027 [US1] Build the overlay_bubble data and domain layers:
  - `domain/repositories/overlay_bubble_repository.dart`,
  - `data/repositories/overlay_bubble_repository_impl.dart`, which wraps `ScreenCaptureService`
    and `ScreenFrame.isBlank` via `ErrorHandler.guard` and returns
    `CaptureOutcome.frozen | blocked`.
- [x] T028 [US1] Build the overlay bubble cubit and state in
  `lib/features/overlay_bubble/presentation/cubit/`:
  - listens to `bubbleTaps` and ignores taps while loading,
  - emits the outcome (data-model BubbleState).
- [x] T029 [US1] Build the overlay bubble presentation (sections and widgets, no logic in views):
  - `BubbleView`: spectrum ring and eyedropper as in FigCraft O1, using `AppPalette` roles,
  - listener section: on frozen it calls `expand` and then pushes the inspector; on blocked or
    failure it shows a toast/sheet with "try again".
- [x] T030 [US1] Build the inspector shell in `lib/features/inspector/`:
  - **Cubit:** decodes rgba → `ui.Image` with `decodeImageFromPixels`, and disposes it on close.
  - **Frozen view:** `RawImage` fitted 1:1, with a mode bar whose four items are inactive, a
    close action and a capture-again action (FigCraft O2 without the loupe).
  - **Back/close:** pops and calls `collapse`.
  - **First frame:** after it, call `reportFrozenShown` (FR-011, FR-014, FR-016).
- [x] T031 [US1] Close the inspector on `configurationChanged` and collapse back to the bubble
  (edge case: rotation)
- [x] T032 [US1] Run quickstart.md Scenario B on the device and record the 10 timings and the
  breakdown in `docs/PROGRESS.md`. **Gate:** if fewer than 9 are under 400 ms, stop and apply the
  research R5/R7 fallbacks before continuing.

**Checkpoint**: The gate is measured. US1 works with permissions granted by hand.

---

## Phase 4: User Story 2 - Grant permissions with clear explanations (Priority: P2)

**Goal**: A first-time user grants the required permissions from one screen and starts the
bubble.

**Independent Test**: quickstart.md Scenario A on a fresh install.

### Tests for User Story 2

- [x] T033 [P] [US2] Permissions cubit tests in
  `test/features/permissions/permissions_cubit_test.dart`:
  - initial load,
  - refresh on resume flips a step to granted,
  - `canStart` only when overlay and notifications are granted,
  - a revoked step comes back.
- [x] T034 [P] [US2] Extend `test/start_destination_test.dart`: missing required permission →
  `StartDestination.permissions`

### Implementation for User Story 2

- [x] T035 [US2] Build the permissions data and domain layers:
  - `domain/repositories/permissions_repository.dart` (load steps, open the system screen per step,
    request notifications),
  - `data/repositories/permissions_repository_impl.dart` over `OverlayBridge`.
- [x] T036 [US2] Build the permissions cubit and state in
  `lib/features/permissions/presentation/cubit/` (data-model PermissionStep, `canStart` getter)
- [x] T037 [US2] Build the permissions view in `lib/features/permissions/presentation/`
  (FigCraft 01): header, `PermissionCard` widget (pending/granted), capture note, privacy line,
  and a Start button disabled until `canStart`
- [x] T038 [US2] Add a listener section using `AppLifecycleListener` (`resumed` → `refresh()`);
  Start calls `OverlayBridge.start`, then routes home
- [x] T039 [US2] Add `StartDestination.permissions` to the splash use case and the
  `splash_listener_section` routing in `lib/features/intro/splash/`, and register the route in
  `lib/core/Router/app_router.dart`
- [x] T040 [US2] Fill the home feature (FigCraft 02):
  - bubble card with an on/off switch bound to `OverlayBridge.status` and `statusChanges`,
  - status chip,
  - an empty "recent colors" state for phase 2,
  - re-checks permissions on resume and routes to the permissions screen if one was revoked
    (FR-007, FR-021).

**Checkpoint**: A fresh install reaches a running bubble through the app alone.

---

## Phase 5: User Story 3 - Move, park and stop the bubble (Priority: P3)

**Goal**: The bubble can be dragged, snaps to an edge, keeps its place and stops reliably.

**Independent Test**: quickstart.md Scenario D.

### Tests for User Story 3

- [x] T041 [P] [US3] `EdgeSnapTest`: nearest edge, clamp to safe insets, cutout avoidance,
  fraction ↔ pixel round-trip in `kt-test/overlay/EdgeSnapTest.kt`
- [x] T042 [P] [US3] Test that `bubbleMoved` saves `overlay.bubbleX`/`overlay.bubbleY` and that
  the saved position is restored with `moveBubble` on start, in
  `test/features/overlay_bubble/bubble_position_persistence_test.dart`

### Implementation for User Story 3

- [x] T043 [P] [US3] Create `EdgeSnap` (pure: target x, clamped y, fraction conversion) in
  `kt/overlay/EdgeSnap.kt`
- [x] T044 [US3] Create `BubbleDragFrame` in `kt/overlay/BubbleDragFrame.kt`:
  - intercepts after touch slop and moves the window on vsync,
  - snaps with a `ValueAnimator`,
  - shows the ✕ target window while dragging,
  - sends `bubbleTapped`, `bubbleMoved` and `stopRequested`
  (research R8; depends on T043).
- [x] T045 [US3] Persist and restore the position in the overlay bubble repository and cubit
  (`bubbleMoves` → LocalStorage; on start → `moveBubble`)
- [x] T046 [US3] Handle `stopRequested` and notification Stop end-to-end (Dart cleanup → service
  `stop`) and confirm home's switch follows `statusChanged`
- [x] T047 [US3] Re-apply the saved position after rotation and screen-on in
  `PicColorOverlayService` (listening to configuration changes and `ACTION_SCREEN_ON`)

**Checkpoint**: All three stories work independently.

---

## Phase 6: Polish & Cross-Cutting Concerns

- [x] T048 [P] Merge `contracts/platform-channels.md` into `docs/DATA.md` §4. Update
  `docs/PLAN.md` §2 (FGS types per research R2; Accessibility = phase 4) and `docs/FEATURES.md`
  (F01 long-press menu → phase 2), and bump the constitution to 1.0.1.
- [x] T049 [P] Handle the edge cases from spec.md:
  - overlay permission revoked while running → stop + home prompt,
  - service killed → home shows stopped,
  - main app swiped from recents → bubble keeps running.
- [x] T050 Run quickstart.md Scenario C (meminfo) and record the PSS values in
  `docs/PROGRESS.md`; compare with SC-006
- [x] T051 Run `dart format .`, `dart analyze`, `flutter test`,
  `./gradlew :app:testDebugUnitTest` and `flutter build apk --debug`. All must be clean.
- [x] T052 Run the flutter-reviewer agent on the changed Dart files and fix the rule violations it
  finds
- [x] T053 Record the gate decision (pass, or fail plus the chosen fallback) in
  `docs/PROGRESS.md` and mark F01, F02 and F07 acceptance boxes in `docs/FEATURES.md`

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: no dependencies.
- **Foundational (Phase 2)**: depends on Setup and blocks all stories.
- **US1 (Phase 3)**: depends on Foundational. T032 is the gate: US2 and US3 may be built in
  parallel, but phase 2 of the product does not start until T032 and T050 pass.
- **US2 (Phase 4)**: depends on Foundational only. It can run in parallel with US1.
- **US3 (Phase 5)**: depends on Foundational. T044 replaces the plain tap handling used for US1,
  so merge after T029.
- **Polish (Phase 6)**: after the stories you intend to ship.

### Within Each User Story

- Tests are written first and must fail before implementation.
- Kotlin pure classes come before the classes that use them (T022 → T024, T043 → T044).
- Repository → cubit → presentation → listener.

### Parallel Opportunities

- Setup: T002, T003, T004 and T005 together.
- Foundational: T007, T008, T009 and T010 together after T006.
- US1: T019, T020, T021, T022 and T023 together.
- US2 and US3 can be built by different people once Phase 2 is done.

## Parallel Example: User Story 1

```bash
Task: "RgbaPackerTest in kt-test/capture/RgbaPackerTest.kt"
Task: "OverlayBubble cubit tests in test/features/overlay_bubble/overlay_bubble_cubit_test.dart"
Task: "Inspector cubit tests in test/features/inspector/inspector_cubit_test.dart"
Task: "RgbaPacker in kt/capture/RgbaPacker.kt"
Task: "ProjectionPermissionActivity in kt/capture/ProjectionPermissionActivity.kt"
```

## Implementation Strategy

### MVP First (User Story 1 = the gate)

1. Phase 1 Setup, then Phase 2 Foundational.
2. Phase 3 (US1) with permissions granted by hand.
3. **Stop and measure** (T032). If the gate fails, apply the research fallbacks before anything
   else.

### Incremental Delivery

1. Gate passes → US2 (real onboarding) → demo to users.
2. US3 (drag, snap, stop) → full phase 1.
3. Polish → phase 1 is done when PROGRESS.md has the gate numbers and the F01/F02/F07 boxes are
   ticked.
