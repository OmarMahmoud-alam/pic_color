# Contract delta: platform channels for Phase 1

> **Merged into docs/DATA.md §4 (T048).** The notification methods below were not built: the
> permission goes through `permission_handler` (`NotificationPermissionService`) instead.

The base contract is docs/DATA.md §4. This file lists only what phase 1 adds or changes. When the
phase lands, merge these rows into DATA.md §4, `platform_channels.dart`, both bridges, the Kotlin
handlers and `test/core/platform/platform_contract_test.dart` in one change (constitution I).

## `pic_color/overlay` (main app ↔ MainActivity / service)

| Method | Args | Returns | Change |
|---|---|---|---|
| `hasNotificationPermission` | — | `bool` | NEW. Always `true` below API 33 |
| `requestNotificationPermission` | — | `bool` | NEW. Shows the system prompt and resolves with the result |
| `start` | — | `bool` | CHANGED. `false` + `PERMISSION_DENIED` if overlay or notifications are missing |

Native → Dart, no change: `statusChanged {status}`, `libraryChanged {}`, `settingsChanged {}`.

## `pic_color/capture` (overlay engine ↔ service)

| Method | Args | Returns | Change |
|---|---|---|---|
| `capture` | — | `{width, height, densityDpi, rgba, sourcePackage?, sourceLabel?}` | CHANGED. The native side hides the bubble itself and requests consent if needed (R3/R4). Errors: `PERMISSION_DENIED` (consent declined), `CAPTURE_FAILED` (timeout/IO), `NOT_RUNNING` |
| `reportFrozenShown` | — | `void` | NEW. Called after the first inspector frame; the service logs the gate timing (FR-024) |

## `pic_color/window` (overlay engine ↔ service)

| Method | Args | Change |
|---|---|---|
| `expand` / `collapse` | — | `collapse` also makes the bubble visible again (FR-014) |
| `moveBubble` | `{x, y}` fractions | Used only to restore the saved position |

Native → Dart (NEW events on `pic_color/window`):

| Event | Payload | Meaning |
|---|---|---|
| `bubbleTapped` | `{}` | a tap below touch slop; Dart starts the capture flow |
| `bubbleMoved` | `{x: double, y: double}` | after the snap animation; Dart saves the position |
| `stopRequested` | `{}` | released over the ✕ target; Dart cleans up, then the service stops |
| `configurationChanged` | `{}` | rotation; Dart closes the inspector if it is open |

## Errors

No new error codes. `PERMISSION_DENIED`, `NOT_RUNNING`, `CAPTURE_FAILED` and `SERVICE_DISABLED`
map to `PlatformFailure` (existing).
