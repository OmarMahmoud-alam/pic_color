/// The inspector's modes, in mode-bar order; names match `overlay.lastMode`
/// (docs/DATA.md §3). Element inspection (F12) was dropped: it needed an
/// Accessibility Service. `tools` holds F21–F23.
enum InspectorMode { picker, palette, pins, tools }
