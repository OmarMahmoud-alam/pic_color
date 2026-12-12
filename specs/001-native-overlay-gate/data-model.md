# Data Model: Native Overlay Gate (Phase 1)

Nothing here is stored in the database. Persistent values use `LocalStorage` keys from
docs/DATA.md §3.

## OverlayStatus (exists: `lib/core/platform/overlay_status.dart`)

`stopped | starting | running`. The service is the owner and pushes changes through
`statusChanged`. Home reads it with `status` and the `statusChanges` stream.

```text
stopped --start()--> starting --engine+window ready--> running
running --stop() / ✕ / notification Stop / overlay permission revoked--> stopped
starting --failure--> stopped (error surfaced on home)
system kills service --> stopped (home re-reads `status` on resume)
```

## CaptureSession (native, in the service)

| Field | Type | Notes |
|---|---|---|
| projection | MediaProjection? | null until first consent in this bubble session |
| virtualDisplay / imageReader | — | created once per projection (R4) |
| busy | Boolean | true while a capture runs; extra taps are ignored (FR-015) |

```text
noConsent --tap--> requestingConsent --accepted--> active --(tap)--> capturing --> active
requestingConsent --declined--> noConsent (Dart gets PERMISSION_DENIED)
active --projection.onStop (system revoked)--> noConsent
any --bubble stopped--> released
```

## CapturedScreen (exists: `lib/core/platform/captured_screen.dart`)

| Field | Type | Rule |
|---|---|---|
| width, height | int | > 0, the display's real pixel size (FR-010) |
| densityDpi | int | > 0 |
| rgba | Uint8List | length == width*height*4 exactly |
| sourcePackage, sourceLabel | String? | null unless usage access is granted (FR-017) |

Converted to `ScreenFrame` (core/color) for `isBlank`. A blank frame (≥ 99% black) becomes
`CaptureOutcome.blocked`.

## BubblePosition (new value object, `core/platform/`)

| Field | Type | Rule |
|---|---|---|
| x, y | double | clamped to 0..1; x is 0 or 1 after a snap |

Persisted as `overlay.bubbleX` / `overlay.bubbleY` (defaults 1.0 / 0.3). Restored with
`moveBubble` when the overlay engine starts and after rotation.

## BubbleState (overlay_bubble cubit)

| Field | Type | Notes |
|---|---|---|
| status | RequestStatus | `loading` while capturing |
| failure | Failure? | PERMISSION_DENIED → "try again" message; CAPTURE_FAILED → generic error |
| outcome | CaptureOutcome? | `frozen(CapturedScreen)` → navigate to inspector; `blocked` → blocked message |

## InspectorState (inspector cubit, phase-1 shell)

| Field | Type | Notes |
|---|---|---|
| screen | CapturedScreen | the frozen frame; dropped when the route pops (FR-016) |
| image | ui.Image? | decoded from rgba; disposed on close |
| mode | InspectorMode | `picker/palette/pins/inspect`; all inactive in phase 1 |

## PermissionStep (permissions feature)

| Field | Type | Notes |
|---|---|---|
| kind | `overlay / notifications / capture / usageAccess` | `capture` is explanation-only |
| isRequired | bool | overlay and notifications are required |
| isGranted | bool | `capture` is always shown as "on first tap" |

`PermissionsState.canStart` is a getter: every required step is granted (FR-020).
