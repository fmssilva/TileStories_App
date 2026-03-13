import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/time_period.dart';

// Session-level UI state — which epoch the user has selected.
// No persistence — resets to pre1755 on app launch.
// StateProvider is banned in this codebase; NotifierProvider is always used.
class TimelineNotifier extends Notifier<TimePeriod> {
  @override
  TimePeriod build() => TimePeriod.pre1755; // painting shows Lisbon c.1700

  /// Switch to a different epoch. Called from [TimelineSlider] on segment tap.
  void setEpoch(TimePeriod epoch) => state = epoch;
}

/// Provides the current [TimePeriod] epoch.
///
/// Watched by:
///   - [TimelineSlider] — renders the segmented button
///   - [EpochLabel] — displays current epoch name + subtitle
///   - [POIVisibilityService] (via PanoramaARController) — epoch filtering
final timelineProvider = NotifierProvider<TimelineNotifier, TimePeriod>(
  TimelineNotifier.new,
);
