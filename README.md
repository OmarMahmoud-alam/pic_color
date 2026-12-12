<p align="center"><img src="assets/images/mainicon.png" width="96" alt="Pic Color icon"></p>

<h1 align="center">Pic Color</h1>

<p align="center">A floating color picker for Android. Tap the bubble over any app, pick a pixel, pull the screen's palette and export it as a Flutter theme.</p>

<p align="center">
  <img src="docs/screenshots/bubble.png" width="240" alt="The floating bubble over the home screen">
  <img src="docs/screenshots/picker.png" width="240" alt="The eyedropper with its magnifier and the color in HEX, RGB, HSL, Flutter and Android formats">
  <img src="docs/screenshots/home.png" width="240" alt="Home screen with the bubble switch, photo and camera sources, and recent colors">
</p>

## What it does

**Pick colors anywhere**
- A floating bubble that works over every app. Tap it, or shake the phone, to freeze the screen.
- An eyedropper with a pixel magnifier. Copy the color as HEX, RGB, HSL, Flutter `Color(0x…)` or Android `#AARRGGBB`.
- Pick from a gallery photo, or point the camera and freeze the frame.
- A Quick Settings tile and a home-screen widget with your favourite palette.

**Inspect a screen**
- Extract the whole screen's palette and see where each color is used.
- Highlight every pixel of one color (mask), drop pins, check WCAG contrast.
- A ruler for distances, an 8dp grid, gradient detection and color-blindness simulation.
- Speaks the color's name when you lift your finger (offline voices only).

**Keep and export**
- A library of saved colors, palettes and collections, with the last 50 colors in history.
- Color details: tints and shades, harmonies, ΔE comparison between two colors, palette mood.
- Export as a Flutter `ThemeData`, a Material 3 scheme from one seed color, a generated dark mode, CSS, JSON, Tailwind, Android `colors.xml`, Figma tokens, Adobe ASE or a PNG card.
- Compare an app's palette between two of its versions (what changed, what was added or removed).

## Privacy

- No network permission and no analytics. Nothing leaves the phone.
- Captured frames stay in memory. Only thumbnails of 256 px or less are stored, and photos are deleted after they are read.
- Screens that set `FLAG_SECURE` (banking apps, passwords) show up black, and the app does not try to get around that.

## Tech

- **Flutter** (Dart) for the app, **Kotlin** for the native side: the overlay window and bubble, `MediaProjection` screen capture, the Quick Settings tile, the home-screen widget, the shake detector and text-to-speech.
- Clean Architecture per feature (data / domain / presentation), one Cubit and one State per screen, GetIt, GoRouter.
- SQLite (`sqflite`) with migrations for the library.
- Arabic-first with full RTL, and English. Generated localization.
- 220 unit and widget tests.

```
lib/
  core/        color math, palette extraction, export formats, platform bridge, theme
  features/    overlay_bubble, inspector, library, color_details, export,
               camera_pick, theme_diff, settings, permissions, home, intro
android/app/src/main/kotlin/…/overlay   native overlay service, capture, tile, widget
```

## Build

Requires Android 8.0+ (API 26).

```bash
cp .env.example .env
flutter pub get
flutter test
flutter run --dart-define-from-file=.env
```

Release APK for one ABI:

```bash
tool/build.sh apk --split --env prod --target-platform android-arm64
```

Android signing: copy `android/key.properties.example` to `android/key.properties`. Without it, release builds are signed with the debug key.

## Docs

Plan in [`docs/PLAN.md`](docs/PLAN.md), every feature with its acceptance criteria in [`docs/FEATURES.md`](docs/FEATURES.md), data and native contracts in [`docs/DATA.md`](docs/DATA.md), progress log in [`docs/PROGRESS.md`](docs/PROGRESS.md) (these are in Arabic).
