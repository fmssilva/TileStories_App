import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/poi.dart';
import '../repositories/pois_repository.dart';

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
    state = poi;
  }
}

/// @index-provider panorama-show-toggle
/// @layer domains/panorama
/// @description StateProvider for toggling POI markers visibility on/off
/// @type StateProvider\<bool\>
/// @state bool (true = show markers, false = hide all)
/// @domain-usage UI toggle button controls marker visibility
// State provider - toggles POI markers visibility on/off
final showPOIsProvider = NotifierProvider<ShowPOIsNotifier, bool>(
  ShowPOIsNotifier.new,
);

class ShowPOIsNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  /// Toggle POI visibility
  void toggle() {
    state = !state;
  }
}

/// @index-provider panorama-category-filter
/// @layer domains/panorama
/// @description StateProvider for category filter selection
/// @type StateProvider\<String?\>
/// @state String? (null = show all, "power"/"religious"/etc = filter)
/// @domain-usage Category dropdown filter for POI list
// State provider - category filter ("power", "religious", etc.)
// null = show all categories
final selectedCategoryProvider =
    NotifierProvider<SelectedCategoryNotifier, String?>(
      SelectedCategoryNotifier.new,
    );

class SelectedCategoryNotifier extends Notifier<String?> {
  @override
  String? build() => null;
}

/// @index-provider panorama-filtered-pois
/// @layer domains/panorama
/// @description Computed provider combining poisProvider + category filter with reactive updates
/// @type Provider\<List\<POI\>\>
/// @state List\<POI\> (automatically recalculates on dependency change)
/// @depends-on poisProvider, selectedCategoryProvider
/// @domain-usage Main filtered list consumed by UI, combines data + filter state
// Computed provider - combines poisProvider + category filter
// Automatically recalculates when either dependency changes
final filteredPOIsProvider = Provider<List<POI>>((ref) {
  final poisAsync = ref.watch(poisProvider);
  final selectedCategory = ref.watch(selectedCategoryProvider);

  return poisAsync.when(
    data: (pois) {
      // No filter selected - return all POIs
      if (selectedCategory == null) {
        return pois;
      }
      // Filter by category
      return pois.where((poi) => poi.category == selectedCategory).toList();
    },
    loading: () => [], // Still loading - return empty list
    error: (_, _) => [], // Error loading - return empty list
  );
});
