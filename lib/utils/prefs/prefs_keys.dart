/// Central registry of SharedPreferences keys.
///
/// All keys are static constants so typos are caught at compile time.
/// One responsibility per key — add a comment explaining what each stores.
class PrefsKeys {
  // Private constructor — this class is a namespace, not instantiated.
  PrefsKeys._();

  /// Whether the user has seen the AR first-time onboarding overlay.
  /// Stored as [bool]. Default: false (overlay shown on first open).
  static const String arFirstTimeSeen = 'ar_first_time_seen';

  /// The user's preferred language code (e.g. 'pt', 'en', 'es').
  /// Stored as [String]. Default: system locale.
  static const String languageCode = 'language_code';

  /// Whether the user has interacted with the timeline slider at least once.
  /// Used to drive the first-use pulse animation on the timeline slider.
  /// Stored as [bool]. Default: false (pulse shown until first tap).
  static const String timelineOnboardingShown = 'timeline_onboarding_shown';

  /// JSON-encoded list of POI ids the user has bookmarked.
  /// Stored as [String] (JSON array of strings). Default: '[]'.
  static const String bookmarkedPOIIds = 'bookmarked_poi_ids';
}
