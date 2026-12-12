# Architecture

`flutter_core` is a **feature-first Clean Architecture** Flutter app with **one Cubit + one State per feature** (a second cubit only for a totally separate concern), GetIt for DI, GoRouter for navigation, Dio behind an `ApiConsumer` interface, Flutter gen-l10n for Arabic-first localization, and `responsive_framework` for sizing.

The rules that enforce this live in [`.claude/rules/`](../.claude/rules) and the workflows in [`.claude/skills/`](../.claude/skills). This document explains *why the shape is what it is* and how a request flows through it.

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
            │  data           request/response models, data sources,     │
            │                 repository IMPLEMENTATIONS                  │
            └───────────────▲────────────────────────────────────────────┘
                            │ uses
            ┌───────────────┴────────────────────────────────────────────┐
            │  core           ApiConsumer (Dio), storage, DI, router,    │
            │                 theme, responsive, errors, translate/      │
            └────────────────────────────────────────────────────────────┘
```

**Dependency rule:** arrows point inward. `presentation → domain ← data`. `domain` imports nothing from `data` or `presentation` and nothing from Flutter. `data` and `presentation` both may use `core`.

Why this split and not less:
- **Cubit depends on the repository contract, not its implementation** — mockable, and one hop instead of a pass-through use case per method. A use case is added only when it carries logic: several repositories in one flow, a business rule (`GetStartDestinationUseCase`), or a flow shared by 2+ cubits.
- **Repository impl is the only place two data sources meet** (remote + cache). Cubits never know where data came from.
- **Data source is the only place Dio/storage is touched**, so swapping the HTTP layer or the cache touches one file per feature.

## 2. One request, end to end

`HomeView` mounts → `HomeRouter` built `HomeCubit(sl(), sl())..getHome()` inside its `BlocProvider`:

```
HomeCubit.getHome()
  emit(copyWith(status: loading))
  → HomeRepository.getHome(const HomeRequest())  (contract, domain)
      → HomeRepositoryImpl.getHome               (data)
        try
          → HomeRemoteDataSource.getHome(request)
            → ApiConsumer.get(ApiConstants.home, queryParameters: request.toJson(),
                              parser: HomeResponse.fromJson)
              → DioConsumer: add Bearer + Accept-Language → HTTP
              ← envelope {success, code, message, result}
                success:true  → return parser(result)
                success:false → throw ApiException(code, message, validation)
                401 (non-auth endpoint) → SecureStorage.clearSession() + SessionExpiryNotifier
          ← HomeResponse
          return ApiResult.success(response)
        catch (e)
          return ApiResult.failure(ErrorHandler.handleException(e))
                 // ApiException → Server/Validation/Auth/PermissionFailure
                 // DioException → NoInternet/Network/Unknown
  ← ApiResult<HomeResponse>
  result.fold(
    onSuccess: emit(copyWith(status: success, home: data)),
    onFailure: emit(copyWith(status: failure, errorMessage: failure.message)),
  )
```

`failure.message` is either a **translation key** (`errors.server`) or the **server's own localized text**; the view calls `message.tr(context)`, which translates known keys and passes anything else through.

## 3. The single-state pattern

```dart
class HomeState {
  final RequestStatus status;        // one per independent async action
  final RequestStatus logoutStatus;
  final HomeResponse? home;          // data the screen shows
  final String? errorMessage;        // key or server text
  HomeState copyWith({...});         // every field carried over; errorMessage read only on failure
}
```

Why is this the default rather than a sealed hierarchy (`HomeLoading`, `HomeLoaded`…)? A screen usually has several things in flight (list loading *and* a button submitting). With one class + a status per action, every section can `BlocSelector` on exactly the field it needs and nothing else rebuilds. Immutable `copyWith` keeps transitions explicit and testable.

A sealed hierarchy is the right shape when the screen is always in exactly one mode (checkout, wizard, call screen), and a hybrid — one class whose async fields are a sealed `AsyncValue<T>` — when several independent loads must never expose their data in the wrong phase. The decision guide is "Choosing the state shape" in `.claude/rules/20-state-management.md`.

## 4. Presentation: View → Section → Widget

```
HomeView (layout only: Scaffold + HomeListenerSection + stacked sections)
├── HomeListenerSection  BlocListener(listenWhen: logoutStatus) → navigation/toasts
├── HomeWelcomeSection   BlocSelector<…, String?>(state.home?.userName)
│   └── HomeWelcomeWidget(title:, subtitle:)        pure UI
└── HomeLogoutSection    BlocSelector<…, RequestStatus>(state.logoutStatus)
    └── AppPrimaryButton(label:, loading:, onPressed:) pure UI (core)
```

- **Widget** — design only; all data via constructor. Reusable across features → `core/common/widgets/`. Inputs come from the form kit (`core/common/widgets/form/`): one `AppInputDecoration` defines the look, every `App*Field` is a `FormField` so a screen's `Form.validate()` covers text, date, file, location, dropdown and checkbox alike.
- **Section** — one logical block; the only place `BlocBuilder/BlocSelector/context.read` appear; no styling.
- **Listener section** — one per feature; the only place for navigation, toasts and dialogs (`MultiBlocListener` with `listenWhen`).
- **View** — layout only: `Scaffold` + listener section + sections. No `Bloc*`, no state checks, no logic.

This is what stops "whole page rebuilds": rebuild scope equals section scope.

## 5. Dependency injection & routing

```
main()  → setupLocator() → ServiceLocator.init()
                              ├── _registerCore()      LocalStorage, AppLocaleController, Dio,
                              │                        SecureStorage, ApiConsumer, push, …
                              └── XDI.setup() per feature   (data sources, repos, any use case: lazy singletons —
                                                             cubits are NOT registered)
AppRouter.router → [ ...SplashRouter.routes, ...LoginRouter.routes, ... ]
   each GoRoute: pageBuilder → AppPageTransitions.x(state,
                    BlocProvider(create: (_) => XCubit(sl(), sl())..load(), child: XView()))
```

Cubits live outside GetIt on purpose: the route constructs one with its repository (or use cases) pulled from `sl()`, so its lifetime is exactly the screen's (popping disposes it), route arguments go straight into the constructor (`VerifyOtpCubit(sl(), sl(), args: args)`), and no service can reach into a screen's state. GetIt holds only stateless, shareable objects. `SafeCubit` swallows emits after close so in-flight requests can't crash a popped screen.

## 6. Cross-cutting

| Concern | Mechanism |
|---|---|
| **Environment** | `.env` → `--dart-define-from-file` → `Env` (compile-time consts). `ApiConstants.baseUrl = Env.baseUrl`. |
| **Session** | `SecureStorage` holds the JWT; `AuthToken` parses expiry; `SplashCubit` decides login vs home; `DioConsumer` clears + notifies on 401; `App` listens and routes to login. |
| **Language** | `AppLocaleController` (persisted) → `MaterialApp.locale`; `AppLanguage` mirrors it into the `Accept-Language` header; `LocalizationHelper` for context-free access. |
| **Responsive** | `AppResponsiveBuilder` in `MaterialApp.builder`: `ResponsiveScaledBox(375)` on phones, `MaxWidthBox(600)` on tablets. Code writes plain design-px numbers. |
| **RTL** | Arabic default locale → `Directionality.rtl`; code uses `*Directional` geometry so LTR/RTL need no branches. |
| **Push** | `FirebaseInitializer` (single gate) → `PushNotificationService` → `taps` stream → `PushNavigator` maps payload → route. |
| **Theme** | `AppPalette` (role tokens) + `AppTextTheme` as `ThemeExtension`s; `AppThemes` registry (light only by default, `dark_palette` ready); `AppThemeController` persisted → `MaterialApp.theme`; widgets read `context.colors` / `context.textStyles`. |
| **Pagination** | `infinite_scroll_pagination` v5 state-based: `PagedResponse<T>` (data) → `AppPagingState<T>` inside the feature state (cubit: `fetchNextPage`/`refresh`) → `AppPagedListView` (shared loading/error/empty indicators). |
| **Errors → UI** | `Failure` subclasses carry a key; `AppToast.failure(context, key.tr(context))`. |

## 7. Repository layout

```
lib/
├── main.dart           bootstrap order: logger → DI (restores locale) → Firebase → push → runApp
├── app.dart            MaterialApp.router + session/locale/push listeners
├── core/               shared infrastructure (see CLAUDE.md module map); core/theme = palettes + registry, core/common/pagination = paging kit
├── translate/          l10n/*.arb → generated/, AppLocaleController, context.tr, LocaleKeys
└── features/
    ├── intro/splash, intro/onboarding (disabled)
    ├── auth/login, auth/verify_otp
    └── home            ← canonical feature template
tool/                   create_feature.dart, generate_locale_keys.dart, build.sh
.claude/rules/          enforced conventions (path-scoped)
.claude/skills/         create-feature, add-endpoint, add-translation, release-build, debug-issue
```

## 8. Disabled but kept
Location services (core) are fully present but commented out of DI/pubspec, and guest login is wired but not placed in the login view. `CLAUDE.md` A.2 lists the exact lines to flip.
