# Feature Specification: Native Overlay Gate (Phase 1)

**Feature Branch**: `001-native-overlay-gate`

**Created**: 2026-12-11

**Status**: Draft

**Input**: User description: "Phase 1 of docs/PLAN.md §4 — the native gate: a floating bubble over
any app (F01), tap to capture and freeze the screen (F02), and the permissions onboarding (F07).
Done when tapping the bubble over Instagram shows the frozen screen full-screen in under 400 ms,
with memory measured; if it fails, the plan is revisited."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Freeze any screen with one tap (Priority: P1)

A user who has already granted the required permissions is browsing another app (e.g.
Instagram). A small round bubble floats above it. They tap the bubble: the bubble disappears, the
current screen is captured, and a full-screen view opens showing that exact screen frozen, with a
mode bar on top (modes are inactive in this phase) and actions to close or capture again. Closing
returns them to the app with the bubble back in place.

**Why this priority**: This is the risky core of the whole product. Every later mode (picker,
palette, pins, inspect) works on this frozen frame; if it is slow or unreliable, the architecture
must change before anything else is built.

**Independent Test**: Grant permissions manually (system settings), start the bubble, open any
app, tap the bubble, and confirm the frozen screen appears, matches the app screen, does not
contain the bubble, and closes cleanly.

**Acceptance Scenarios**:

1. **Given** the bubble is running over another app and screen capture was approved this session,
   **When** the user taps the bubble, **Then** a full-screen frozen copy of the app's screen
   appears without the bubble in it.
2. **Given** the bubble is running and screen capture has not been approved yet this session,
   **When** the user taps the bubble, **Then** the system capture consent appears once; after
   approval the frozen screen appears, and later taps in the same session do not ask again.
3. **Given** the system capture consent is shown, **When** the user declines it, **Then** the
   bubble stays visible and a message explains that capture is needed, with a "try again" action.
4. **Given** the frozen screen is open, **When** the user taps "capture again", **Then** the view
   closes, a fresh capture is taken, and the new frozen screen opens.
5. **Given** the frozen screen is open, **When** the user closes it (close action or system back),
   **Then** the user is back in the underlying app and the bubble is visible where it was.
6. **Given** the foreground app blocks capture or the user shared only a single app, **When** the
   user taps the bubble, **Then** instead of a black image a message explains both possible
   causes and nothing is bypassed.

---

### User Story 2 - Grant permissions with clear explanations (Priority: P2)

A first-time user opens the app and sees a single permissions screen with one card per
permission: "Display over other apps" (required), "Notifications" (required on Android 13+),
"App name / Usage access" (optional), and a note that screen capture is requested on the first
bubble tap. Each card says why it is needed and has an "Allow" action that opens the right system
screen. When the user comes back, the card updates to granted by itself. "Start" is enabled only
when both required permissions are granted, and a privacy line states that nothing leaves the
phone.

**Why this priority**: Without it, real users cannot reach Story 1; it is also where trust is
built for a tool that sees the whole screen.

**Independent Test**: Install fresh, open the app, grant each permission from its card, confirm
each card flips to granted on return and "Start" becomes enabled only after both required ones.

**Acceptance Scenarios**:

1. **Given** a fresh install, **When** the app opens, **Then** the permissions screen shows each
   step with its reason and state, and "Start" is disabled.
2. **Given** the user tapped "Allow" on a step and granted it in system settings, **When** they
   return to the app, **Then** that step shows granted without any extra action.
3. **Given** both required permissions are granted, **When** the user taps "Start", **Then** the
   bubble appears over other apps and the home screen shows the bubble as running.
4. **Given** the user later revokes a required permission in system settings, **When** they open
   the app, **Then** only the missing step is requested again.
5. **Given** the user skips the optional usage-access step, **When** they use the bubble,
   **Then** everything works and the source app is recorded as unknown.

---

### User Story 3 - Move, park and stop the bubble (Priority: P3)

The user drags the bubble anywhere; on release it slides to the nearest screen edge and stays
there across rotation, screen lock/unlock and restarts of the bubble. To stop it, they drag it
onto a ✕ target that appears at the bottom while dragging, or tap "Stop" in the persistent
notification; "Open app" in the same notification opens the main app. The home screen has an
on/off switch reflecting the bubble's real state.

**Why this priority**: Comfort and control; Story 1 works without it, but users need to move the
bubble off content and turn it off reliably.

**Independent Test**: With the bubble running, drag it around, release near each edge, rotate
and lock the phone, then stop it from the ✕ target and from the notification, and confirm the
home switch follows each change.

**Acceptance Scenarios**:

1. **Given** the bubble is running, **When** the user drags and releases it, **Then** it follows
   the finger smoothly and settles at the nearest side edge, never off-screen or under the
   camera cutout.
2. **Given** the bubble was moved, **When** the screen rotates, the phone locks and unlocks, or
   the bubble is stopped and started again, **Then** it reappears at the same relative position.
3. **Given** the bubble is being dragged, **When** it is released over the ✕ target, **Then** the
   bubble, its notification and all its background work stop.
4. **Given** the bubble is running, **When** the user taps "Stop" in the notification, **Then**
   everything stops and the home switch shows off; **When** they tap "Open app", **Then** the main
   app opens.

---

### Edge Cases

- The user picks "share one app" in the Android 14+ capture consent: captures of any other app are
  black, so the blocked-capture message must name this cause.
- A secure app (banking, streaming) is in front: the frame is black; show the message, never
  attempt to bypass.
- The user taps the bubble repeatedly while a capture is in progress: only one capture runs.
- Rotation while the frozen view is open: the frozen view closes (the captured frame no longer
  matches the screen) and the bubble stays.
- The system kills the bubble's service (low memory): the home switch shows off on next open, and
  starting again works.
- The capture consent is revoked mid-session (system ends the projection): the next tap asks again
  instead of failing silently.
- The main app is removed from recents while the bubble runs: the bubble keeps running.
- Display-over-apps is revoked while the bubble is running: the bubble stops and the home screen
  asks for that step again.

## Requirements *(mandatory)*

### Functional Requirements

**Bubble (F01)**

- **FR-001**: The system MUST show a round bubble (default 56 dp, using the bubble design) above
  all other apps while the bubble service runs.
- **FR-002**: The bubble MUST be draggable, MUST settle at the nearest side edge on release with
  an animation, and MUST stay within the safe area (not off-screen, not under cutouts).
- **FR-003**: The bubble's position MUST be saved as a fraction of the screen and restored after
  rotation, lock/unlock and restart.
- **FR-004**: While the bubble runs, a persistent notification MUST be shown with "Stop" and
  "Open app" actions.
- **FR-005**: Dragging the bubble MUST reveal a ✕ stop target; releasing over it MUST stop the
  bubble.
- **FR-006**: Stopping (✕, notification, or home switch) MUST end the notification, the overlay
  windows, the capture session and the overlay UI runtime, leaving nothing running.
- **FR-007**: The home screen MUST show the bubble's actual state (stopped / starting / running)
  and let the user start and stop it.

**Capture and freeze (F02)**

- **FR-008**: Tapping the bubble MUST hide it before capturing so it never appears in the frame.
- **FR-009**: The first tap in a session MUST ask for system screen-capture consent; further taps
  in the same session MUST NOT ask again.
- **FR-010**: The captured frame MUST have the device's real screen size in pixels and carry the
  screen density so later phases can convert to dp.
- **FR-011**: After capture, the system MUST show the frame frozen full-screen with a mode bar
  (modes shown but inactive in this phase), a close action, and a "capture again" action.
- **FR-012**: A frame that is at least 99% pure black MUST be treated as blocked, and the user MUST
  see a message naming both causes (app blocks capture; only one app was shared).
- **FR-013**: Declining the capture consent MUST keep the bubble running and show a message with
  a "try again" action.
- **FR-014**: Closing the frozen view MUST return the bubble to its previous position.
- **FR-015**: Only one capture MAY be in progress at a time; extra taps during a capture MUST be
  ignored.
- **FR-016**: The captured frame MUST be kept in memory only and discarded when the frozen view
  closes; it MUST NOT be written to storage.
- **FR-017**: When usage access is granted, the capture MUST record the foreground app's package
  name and label; otherwise the source is unknown.

**Permissions onboarding (F07)**

- **FR-018**: First launch MUST show a permissions screen with steps for display-over-apps
  (required), notifications (required on Android 13+, auto-granted below), screen capture
  (explanation only) and usage access (optional), each with its reason and state.
- **FR-019**: Each "Allow" action MUST open the matching system screen (or system prompt for
  notifications), and each step's state MUST refresh automatically when the user returns.
- **FR-020**: "Start" MUST be enabled only when every required permission is granted.
- **FR-021**: If a required permission is later revoked, opening the app MUST show only the
  missing steps.
- **FR-022**: The screen MUST show a privacy statement that nothing leaves the phone.
- **FR-023**: All text MUST be Arabic-first with English available, laid out right-to-left in
  Arabic.

**Gate measurement**

- **FR-024**: The app MUST log, in debug and profile builds, the time from bubble tap to first
  frame of the frozen view, so the gate can be measured on a device.

### Key Entities

- **Bubble state**: stopped / starting / running; owned by the background service and mirrored on
  the home screen.
- **Bubble position**: horizontal and vertical fractions of the screen (0–1), plus size.
- **Captured screen**: width and height in pixels, density, pixel data, and optional source app
  (package, label); lives only while the frozen view is open.
- **Capture session**: whether consent was granted in the current bubble session; ends when the
  bubble stops or the system revokes it.
- **Permission step**: kind, required/optional, granted state.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: On a mid-range phone (Pixel 6a class), the frozen screen appears less than 400 ms
  after the bubble tap in at least 9 of 10 consecutive taps (session consent already given).
- **SC-002**: The bubble never appears in a captured frame across 20 captures in different apps.
- **SC-003**: The captured frame's size equals the display's real pixel size on every tested
  device.
- **SC-004**: Dragging the bubble shows no visible stutter (60 fps target, no frames over 32 ms
  in a 10-second drag on the test phone).
- **SC-005**: After "Stop", no bubble process, notification or capture session remains (checked
  in system running services).
- **SC-006**: The extra memory used by the running bubble and frozen view is measured and recorded
  in docs/PROGRESS.md; target at most 60 MB above the app's baseline.
- **SC-007**: A first-time user can grant the required permissions and start the bubble in under
  1 minute without outside help.

## Assumptions

- Target devices run Android 8.0 (API 26) or newer; the gate is measured on one mid-range phone
  and one emulator, with results recorded in docs/PROGRESS.md.
- The long-press radial mode menu from F01 is deferred to phase 2, when the modes it opens exist;
  in phase 1 the mode bar on the frozen view shows the modes as inactive.
- The overlay UI runs in its own Flutter runtime inside the bubble service, as decided in
  docs/PLAN.md §2; if SC-001 or SC-006 fails, work stops and PLAN.md is revisited (fallback:
  native-view overlay) before phase 2.
- Settings such as bubble size and haptics use their defaults from docs/DATA.md §3; the settings
  screen itself is phase 2.
- Visuals follow design/pic_color.figcraft (screens 01 Onboarding, 02 Home, O1 Bubble, O2 frozen
  view without the picker loupe).
