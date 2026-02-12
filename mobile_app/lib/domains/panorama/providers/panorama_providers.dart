import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/poi.dart';
import '../repositories/pois_repository.dart';

// Repository provider (singleton)
final poisRepositoryProvider = Provider<POIsRepository>((ref) {
  return POIsRepository();
});

// POIs list provider (async)
final poisProvider = FutureProvider<List<POI>>((ref) async {
  final repository = ref.watch(poisRepositoryProvider);
  return repository.loadPOIs();
});

// Selected POI provider (null quando nenhum selecionado)
final selectedPOIProvider = StateProvider<POI?>((ref) => null);

// Show/hide POIs toggle
final showPOIsProvider = StateProvider<bool>((ref) => true);

// Filter by category
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

// Filtered POIs provider
final filteredPOIsProvider = Provider<List<POI>>((ref) {
  final poisAsync = ref.watch(poisProvider);
  final selectedCategory = ref.watch(selectedCategoryProvider);

  return poisAsync.when(
    data: (pois) {
      if (selectedCategory == null) {
        return pois;
      }
      return pois.where((poi) => poi.category == selectedCategory).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});
