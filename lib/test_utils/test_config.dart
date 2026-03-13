// =============================================================================
// TESTING DOMAIN — Test Tasks Configuration
// =============================================================================
//
// Test steps configuration for floating test menu.
//
// Update these steps when testing different features.
// This configuration is separate from the widget implementation
// to make it easy to update test scenarios without touching widget code.
// =============================================================================

// Task status enum - public for use in widget and tests
enum TaskStatus {
  /// Not yet marked.
  unchecked,

  /// Tester marked this step as PASS (green ✓).
  ok,

  /// Tester marked this step as FAIL (red ✗).
  fail,
}

/// Test steps for the current testing iteration.
///
/// Edit this list to define what you're testing. Each step will appear
/// in the floating checklist with ✓ and ✗ buttons.
///
/// ITERATION 15: Phase 1 — 21-scenario validation (includes new widgets: ARModeToggle, ARPOIMarker LOD, POILegendButton)
const List<String> kTestSteps = [
  'S1  [HOME] Both buttons visible; language switcher PT/EN/ES; theme light/dark',
  'S2  [PANORAMA] Offline pan/zoom smooth; all 30 markers visible at correct positions',
  'S3  [EPOCH LABEL] Appears on epoch change; auto-hides after 3 seconds (not permanent)',
  'S4  [POI TAP] POISummaryCard appears NEAR marker with name, badges, one-line description',
  'S5  [CARD FLIP] Marker near top → card appears BELOW marker (Y < 33% threshold)',
  'S6  [MAIS INFO] POIDetailSheet slides up; timeline hidden; survival badge correct',
  'S7  [THEN VS NOW] Visible for intact+currentPhotoUrl; absent for destroyed',
  'S8  [EPOCH DETAIL] Epoch context line in detail sheet updates immediately on change',
  'S9  [TIMELINE] All 4 epochs: label changes; destroyed POIs disappear pombalina/today; dimmed earthquake',
  'S10 [SHARE] Share button fires native share sheet with POI name + deep link placeholder',
  'S11 [BACK] Closes summary card → closes detail sheet → navigates home (3-step)',
  'S12 [I18N] Language switch mid-session: all strings update, no English fallback in PT/ES',
  'S13 [AR INDICATOR] Appears in live mode, cycles states, auto-hides after tracking',
  'S14 [MODE TOGGLE] Pill label shows CURRENT mode; switches AR↔offline correctly',
  'S15 [NARROW 360dp] Timeline slider shows epoch names only (no year subtitles)',
  'S16 [AR TOGGLE DESIGN] Toggle is in top bar (not bottom-right); track is 72×40; thumb animates left↔right',
  'S17 [AR TOGGLE BLINK] In live mode: blink dot pulses; in offline mode: blink dot absent',
  'S18 [POI LEGEND] ⓘ button visible top-right of panorama; tap opens legend sheet',
  'S19 [POI LEGEND SHEET] Sheet shows spectrum bar (Intacto→Destruído); shows all 8 type icons with names',
  'S20 [POI MARKER LOD] Zoom in: top-ranked markers grow to 48dp and show icon; zoom out: markers shrink to 24dp, icon hidden',
  'S21 [POI MARKER SELECT] Tap a marker: it scales up (1.15×); tap another: first de-selects',
];
