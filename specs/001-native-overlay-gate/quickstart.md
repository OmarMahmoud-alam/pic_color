# Quickstart: validate Phase 1 and measure the gate

## Prerequisites

- A Pixel 6a-class phone on Android 14+, plus one emulator on API 29–33.
- USB debugging. Run every command from the repo root.

## Automated checks

```bash
dart format . && dart analyze
```

```bash
flutter test
```

```bash
cd android && ./gradlew :app:testDebugUnitTest && cd ..
```

Expected: no analyzer issues, every test passes, and `RgbaPackerTest` / `EdgeSnapTest` are green.

## Install (profile build for timing)

```bash
flutter run --profile
```

## Scenario A: onboarding (US2)

1. Clear the app data and open the app. The permissions screen shows its steps, and "Start" is
   disabled.
2. Allow display-over-apps, then come back. That step shows granted with no extra tap.
3. Allow notifications. "Start" becomes enabled.
4. Revoke display-over-apps in system settings and reopen the app. Only that step is asked again.

## Scenario B: freeze (US1) and the gate

1. Tap "Start". The bubble appears and the home switch shows "running".
2. Open Instagram and tap the bubble. The system consent appears once, with no "single app"
   choice on 14+. Accept it. The frozen screen appears, and the bubble is not in it.
3. Close it, then tap 10 more times on different screens. Read the timing:

   ```bash
   adb logcat -s PicColorGate
   ```

   Pass when at least 9 of the 10 `tapToFrozen=` values are under 400.
4. Open a banking or Netflix app and tap. The blocked message appears instead of a black image.
5. Rotate while the frozen view is open. It closes, and the bubble stays.

## Scenario C: memory

Run this with the bubble stopped, then running, then while the frozen view is open:

```bash
adb shell dumpsys meminfo com.omar.pic_color
```

Record the `TOTAL PSS` values in docs/PROGRESS.md. The target is running minus stopped ≤ 60 MB.

## Scenario D: bubble handling (US3)

1. Drag the bubble around for 10 s. It shows no visible stutter (optional: GPU rendering bars).
2. Release it near each edge. It snaps to the side and stays out of the cutout.
3. Lock and unlock, rotate, and stop/start. The position is kept.
4. Drag it onto ✕. Everything stops. Check:

   ```bash
   adb shell dumpsys activity services com.omar.pic_color
   ```

   The output shows no service.
5. Start it again and use the notification's "Stop" and "Open app" actions.

## Gate decision

Record the results in docs/PROGRESS.md (device, Android version, the 10 timings, PSS values).
If SC-001 or SC-006 fails, stop and revisit PLAN.md §2 before phase 2. The fallbacks are in
research R5, R7 and R8.
