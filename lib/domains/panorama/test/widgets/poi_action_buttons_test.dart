// =============================================================================
// POIActionButtons — WIDGET TESTS
// =============================================================================
//
// Tests for [POIActionButtons]:
//
//   1. Renders without crashing
//   2. Share button is present  (Key: 'poi_action_share')
//   3. Map button is present    (Key: 'poi_action_map')
//   4. Map button is disabled   (onPressed == null in Phase 1)
//
// Run with:
//   flutter test lib/domains/panorama/test/widgets/poi_action_buttons_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/poi_action_buttons.dart';
import 'package:grande_panorama_ar/domains/panorama/models/poi.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';

import '../helpers/test_helpers.dart';

// =============================================================================
// TEST FIXTURES
// =============================================================================

const _testPOI = POI(
  id: '1',
  name: TranslatableString(
    pt: 'Castelo de Sao Jorge',
    en: "St. George's Castle",
  ),
  category: 'power',
  x: 0.72,
  y: 0.35,
  description: TranslatableString(
    pt: 'Antiga fortaleza moura no cimo da colina.',
    en: 'Ancient Moorish fortress on the hilltop.',
  ),
  survivalStatus: 'intact',
);

// =============================================================================
// TESTS
// =============================================================================

void main() {
  group('POIActionButtons', () {
    testWidgets('renders without crashing', (t) async {
      await buildTestWidget(
        t,
        const POIActionButtons(poi: _testPOI),
        withScaffold: true,
      );
      await t.pump();
      expect(find.byType(POIActionButtons), findsOneWidget);
    });

    testWidgets('Share button is present (Key: poi_action_share)', (t) async {
      await buildTestWidget(
        t,
        const POIActionButtons(poi: _testPOI),
        withScaffold: true,
      );
      await t.pump();
      expect(find.byKey(const Key('poi_action_share')), findsOneWidget);
    });

    testWidgets('Map button is present (Key: poi_action_map)', (t) async {
      await buildTestWidget(
        t,
        const POIActionButtons(poi: _testPOI),
        withScaffold: true,
      );
      await t.pump();
      expect(find.byKey(const Key('poi_action_map')), findsOneWidget);
    });

    testWidgets('Map button is disabled in Phase 1 (onPressed == null)', (
      t,
    ) async {
      await buildTestWidget(
        t,
        const POIActionButtons(poi: _testPOI),
        withScaffold: true,
      );
      await t.pump();

      // The map button key is set on the OutlinedButton.icon inside a Tooltip.
      // Disabled buttons have onPressed == null.
      final mapButton = t.widget<OutlinedButton>(
        find.byKey(const Key('poi_action_map')),
      );
      expect(
        mapButton.onPressed,
        isNull,
        reason: 'Map button must be disabled (null onPressed) in Phase 1',
      );
    });
  });
}
