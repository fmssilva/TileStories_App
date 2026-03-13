import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/poi.dart';
import '../repositories/pois_repository.dart';

// =============================================================================
// POIDisplayMode
// =============================================================================

/// How a selected POI is currently displayed.
///
/// - [none]    — no POI UI open
/// - [summary] — compact [POISummaryCard] visible near the tapped marker
/// - [sheet]   — full [POIDetailSheet] modal open
///
/// These states are **mutually exclusive**: the [PoiDisplayModeNotifier]
/// enforces this — opening [sheet] automatically replaces [summary].
/// Back-button / PopScope only needs to check `!= none`.
enum POIDisplayMode { none, summary, sheet }

/// Notifier that owns [POIDisplayMode] transitions.
///
/// Single responsibility: track which UI tier is showing a POI.
/// [selectedPOIProvider] tracks *which* POI; this tracks *how* it is shown.
class PoiDisplayModeNotifier extends Notifier<POIDisplayMode> {
  @override
  POIDisplayMode build() => POIDisplayMode.none;

  /// Open [mode] — replaces any currently open mode (mutual exclusivity).
  void open(POIDisplayMode mode) {
    if (kDebugMode) debugPrint('[POI] displayMode → ${mode.name}');
    state = mode;
  }

  /// Collapse to [POIDisplayMode.none] — used by back-button / PopScope.
  void close() {
    if (kDebugMode) debugPrint('[POI] displayMode → none');
    state = POIDisplayMode.none;
  }
}

/// Tracks which POI display tier is active.
///
/// Use together with [selectedPOIProvider] to drive overlays.
final poiDisplayModeProvider =
    NotifierProvider<PoiDisplayModeNotifier, POIDisplayMode>(
      PoiDisplayModeNotifier.new,
    );

/// @index-provider panorama-repository
/// @layer domains/panorama
/// @description Singleton provider for POIsRepository instance
/// @type Provider\<POIsRepository\>
/// @scope Global singleton
/// @depends-on domains/panorama/repositories/pois_repository
/// @domain-usage Creates shared repository instance across app
// Repository provider - creates singleton instance
// Singleton pattern: only one instance exists, shared across app
final poisRepositoryProvider = Provider<POIsRepository>((ref) {
  return POIsRepository();
});

/// @index-provider panorama-pois-list
/// @layer domains/panorama
/// @description FutureProvider for loading all POIs from JSON with async state management
/// @type FutureProvider\<List\<POI\>\>
/// @state AsyncValue\<List\<POI\>\> (loading, data, error)
/// @depends-on poisRepositoryProvider
/// @domain-usage Main data source for POI list, watched by UI widgets
// Async provider - loads POIs from JSON
// FutureProvider: handles loading state, data state, and error state automatically
final poisProvider = FutureProvider<List<POI>>((ref) async {
  final repository = ref.watch(poisRepositoryProvider);
  return repository.loadPOIs();
});

/// @index-provider panorama-selected-poi
/// @layer domains/panorama
/// @description StateProvider for tracking which POI user tapped (for info sheet)
/// @type StateProvider\<POI?\>
/// @state POI? (null = no selection, POI object = show info)
/// @domain-usage Controls bottom sheet display when user taps marker
// State provider - tracks which POI user tapped
// null = no POI selected, POI object = show info sheet for this building
final selectedPOIProvider = NotifierProvider<SelectedPOINotifier, POI?>(
  SelectedPOINotifier.new,
);

class SelectedPOINotifier extends Notifier<POI?> {
  @override
  POI? build() => null;

  /// Select a POI
  void selectPOI(POI? poi) {
    if (kDebugMode) debugPrint('[PANORAMA] selectPOI: ${poi?.id ?? "null"}');
    state = poi;
  }
}
