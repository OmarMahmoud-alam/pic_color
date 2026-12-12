# Architecture

Pic Color is a **feature-first Clean Architecture** Flutter app with **one Cubit + one State per feature** (a second cubit only for a totally separate concern), GetIt for DI, GoRouter for navigation, Flutter gen-l10n for Arabic-first localization and `responsive_framework` for sizing. It has **no backend and no network**: data comes from sqflite, `SharedPreferences` and the Kotlin side over platform channels.

The rules that enforce this live in [`.claude/rules/`](../.claude/rules) and the workflows in [`.claude/skills/`](../.claude/skills). This document explains *why the shape is what it is* and how a call flows through it. Product decisions are in [`PLAN.md`](PLAN.md), data and the native contract in [`DATA.md`](DATA.md).

---

## 1. Layers and the dependency rule

```
            ┌────────────────────────────────────────────────────────────┐
            │  presentation   views → sections → widgets   +  ONE cubit  │
            └───────────────▲────────────────────────────────────────────┘
                            │ depends on (contracts only)
            ┌───────────────┴────────────────────────────────────────────┐
            │  domain         repository CONTRACTS (+ use cases if needed)│
            └───────────────▲────────────────────────────────────────────┘
                            │ implemented by
            ┌───────────────┴────────────────────────────────────────────┐
            │  data           request models, data sources,              │
            │                 repository IMPLEMENTATIONS                  │
            └───────────────▲────────────────────────────────────────────┘
                            │ uses
            ┌───────────────┴────────────────────────────────────────────┐
            │  core           color math, database, storage, platform    │
            │                 bridge, DI, router, theme, errors          │
            └────────────────────────────────────────────────────────────┘
```

**Dependency rule:** arrows point inward. `presentation → domain ← data`. `domain` imports nothing from `data` or `presentation` and nothing from Flutter. `data` and `presentation` both may use `core`.

Why this split:
- **Cubit depends on the repository contract, not its implementation**: mockable with hand-written fakes, and one hop instead of a pass-through use case per method. A use case is added only when it carries logic (`GetStartDestinationUseCase`).
- **Repository impl is where sources meet** (the database, settings, the platform bridge). Cubits never know where data came from.
- **Data sources and the platform bridge are the only places storage and native channels are touched.**

## 2. Two Flutter engines

```
lib/main.dart          the app: home, library, settings, inspector for photos/camera
lib/overlay_main.dart  the bubble engine, started by the Kotlin PicColorOverlayService
                       in a TYPE_APPLICATION_OVERLAY window
```

Both engines share `core/` (color math, library, settings) and the same database. Native code only does permissions, capture (`MediaProjection`), windows, the tile, the widget, shake and text-to-speech; all color logic is Dart in `core/color/`.

## 3. One call, end to end

Saving a picked color from the inspector:

```
PickerCubit.save()
  emit(copyWith(saveStatus: loading))
  → PickerRepository.save(SavePickRequest(screen, x, y))     (contract, domain)
      → PickerRepositoryImpl.save                            (data)
          ErrorHandler.guard(() => ColorLibraryDataSource.saveColor(SaveColorRequest(...)))   // sqflite
  ← ApiResult<bool>
  result.fold(
    onSuccess: emit(copyWith(saveStatus: success)),
    onFailure: emit(copyWith(saveStatus: failure)),
  )
```

`ApiResult` keeps its starter name but wraps every repository result: storage, platform channel or computation. `ErrorHandler` maps `PlatformException` codes to `PlatformFailure`; anything else is `UnknownFailure`. `failure.message` is a translation key the listener section shows with `key.tr(context)`.

## 4. The single-state pattern

One state class with a status per independent async action and every field the screen shows. Several things can be in flight at once (a list loading *and* a button saving), and each section `BlocSelector`s exactly the field it needs, so nothing else rebuilds. A sealed hierarchy is used when a screen is always in exactly one mode. The decision guide is "Choosing the state shape" in `.claude/rules/20-state-management.md`.

## 5. Presentation: View → Section → Widget

- **Widget**: design only; all data via constructor. Reusable across features → `core/common/widgets/`.
- **Section**: one logical block; the only place `BlocBuilder/BlocSelector/context.read` appear; no styling.
- **Listener section**: one per feature; the only place for navigation, snackbars and dialogs (`MultiBlocListener` with `listenWhen`).
- **View**: layout only: `Scaffold` + listener section + sections. No `Bloc*`, no state checks, no logic.

Rebuild scope equals section scope.

## 6. Dependency injection & routing

```
main()  → setupLocator() → ServiceLocator.init()
                              ├── _registerCore()   LocalStorage, locale + theme controllers, library,
                              │                     settings, OverlayBridge, OverlayWindow, permissions
                              └── XDI.setup() per feature   (data sources, repos, any use case — cubits are NOT registered)
overlay_main() → the overlay locator (the same core pieces, the real window and capture service)
AppRouter.router → [ ...SplashRouter.routes, ...PermissionsRouter.routes, ...HomeRouter.routes, ... ]
   each GoRoute: pageBuilder → AppPageTransitions.x(state,
                    BlocProvider(create: (_) => XCubit(sl(), sl())..load(), child: XView()))
```

Cubits live outside GetIt on purpose: the route builds one, so its lifetime is exactly the screen's and route arguments go straight into the constructor. `SafeCubit` drops emits after close.

## 7. Cross-cutting

| Concern | Mechanism |
|---|---|
| **Privacy** | No INTERNET permission, no analytics. Frames stay in memory; only thumbnails of 256 px or less are stored. `FLAG_SECURE` is never bypassed. |
| **Storage** | sqflite (`core/database/`, schema and migrations in `DATA.md` §2) for the library; `LocalStorage` (SharedPreferences) for settings (`DATA.md` §3). The overlay reloads settings on `settingsChanged`. |
| **Start** | `GetStartDestinationUseCase`: required permissions granted → home, else the permissions screen. |
| **Language** | `AppLocaleController` (persisted) → `MaterialApp.locale`; `LocalizationHelper` for context-free access. |
| **Responsive** | `AppResponsiveBuilder` in `MaterialApp.builder`. Code writes plain design-px numbers. |
| **RTL** | Arabic default locale → `Directionality.rtl`; code uses `*Directional` geometry. Numbers inside Arabic text are wrapped in LRI/PDI. |
| **Theme** | `AppPalette` (role tokens) + `AppTextTheme` as `ThemeExtension`s; `AppThemes` registry; `AppThemeController` persisted; widgets read `context.colors` / `context.textStyles`. |
| **Pagination** | `infinite_scroll_pagination` v5: `PagedResponse<T>` → `AppPagingState<T>` in the feature state (`fetchNextPage`/`refresh`) → `AppPagedListView`. |
| **Errors → UI** | `Failure` subclasses carry a key; the listener section shows `key.tr(context)`. |

## 8. Repository layout

```
lib/
├── main.dart           the app: logger → DI (restores locale) → runApp
├── overlay_main.dart   the bubble engine
├── app.dart            MaterialApp.router + locale/theme listeners
├── core/               shared infrastructure (module map in CLAUDE.md)
├── translate/          l10n/*.arb → generated/, AppLocaleController, context.tr, LocaleKeys
└── features/           overlay_bubble, inspector, library, collections, color_details,
                        export, camera_pick, theme_diff, settings, permissions, home, intro/splash
android/app/src/main/kotlin/…   overlay service, capture, tile, widget, shake, speech
tool/                   create_feature.dart, generate_locale_keys.dart, make_icon.py, build.sh
.claude/rules/          enforced conventions (path-scoped)
.claude/skills/         create-feature, add-translation, add-theme, release-build, debug-issue, clean-cubit, clean-code
```
