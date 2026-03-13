// =============================================================================
// PANORAMA PROVIDERS — UNIT TESTS
// =============================================================================
//
// Pure provider unit tests using ProviderContainer (no widgets).
// Tests Riverpod notifiers directly without mounting any Flutter widget tree.
//
// Coverage:
//   SelectedPOINotifier:
//     • initial state is null
//     • selectPOI(poi) stores it
//     • selectPOI(null) clears it
//
// Run with:
//   flutter test lib/domains/panorama/test/providers/panorama_providers_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/domains/panorama/models/poi.dart';
import 'package:grande_panorama_ar/domains/panorama/providers/panorama_providers.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';

// =============================================================================
// HELPERS
// =============================================================================

/// Creates a minimal [POI] for testing.
POI _makePOI({
  String id = '1',
  String category = 'power',
  String survivalStatus = 'intact',
}) {
  return POI(
    id: id,
    name: TranslatableString(pt: 'Nome $id', en: 'Name $id'),
    category: category,
    x: 0.5,
    y: 0.5,
    description: const TranslatableString(pt: 'Desc', en: 'Desc'),
    survivalStatus: survivalStatus,
  );
}

void main() {
  // ---------------------------------------------------------------------------
  // SelectedPOINotifier
  // ---------------------------------------------------------------------------
  group('SelectedPOINotifier', () {
    late ProviderContainer container;

    setUp(() => container = ProviderContainer());
    tearDown(() => container.dispose());

    test('initial state is null', () {
      expect(container.read(selectedPOIProvider), isNull);
    });

    test('selectPOI(poi) stores the POI', () {
      final poi = _makePOI();
      container.read(selectedPOIProvider.notifier).selectPOI(poi);
      expect(container.read(selectedPOIProvider), poi);
    });

    test('selectPOI(null) clears selection', () {
      container.read(selectedPOIProvider.notifier).selectPOI(_makePOI());
      container.read(selectedPOIProvider.notifier).selectPOI(null);
      expect(container.read(selectedPOIProvider), isNull);
    });

    test('selecting a different POI replaces previous', () {
      final a = _makePOI(id: '1');
      final b = _makePOI(id: '2');
      container.read(selectedPOIProvider.notifier).selectPOI(a);
      container.read(selectedPOIProvider.notifier).selectPOI(b);
      expect(container.read(selectedPOIProvider), b);
    });
  });
}
