// =============================================================================
// POISummaryCard — WIDGET TESTS
// =============================================================================
//
// 22 assertions covering the full Phase 1 spec:
//
//   Renders:
//   1. Renders without crashing for an intact (power) POI
//   2. Renders without crashing for a destroyed (civil) POI
//   3. Displays the POI name text
//   4. Description text present (80-char truncated)
//   5. Card is exactly 280 dp wide
//
//   Category badges:
//   6. royal     → 'Real / Nobre'
//   7. religious → 'Religioso'
//   8. civic     → 'Cívico'
//   9. maritime  → 'Marítimo'
//  10. commerce  → 'Comércio'
//
//   Survival badges:
//  11. intact    → 'Intacto'
//  12. damaged   → 'Danificado'
//  13. destroyed → 'Destruido'
//
//   Dismiss X:
//  14. Key 'poi_summary_dismiss' is present
//  15. Tapping dismiss clears poiDisplayModeProvider → none
//  16. Tapping dismiss clears selectedPOIProvider → null
//
//   "Mais Info":
//  17. Key 'poi_summary_mais_info' is present
//  18. Tapping "Mais Info" sets poiDisplayModeProvider → sheet
//  19. selectedPOIProvider unchanged after "Mais Info" tap
//
//   Bookmark:
//  20. Bookmark icon (favorite_border_rounded or favorite_rounded) is present
//  21. Key 'poi_summary_bookmark' is present
//
//   POIActionButtons:
//  22. POIActionButtons widget is present in the tree
//
// Run with:
//   flutter test lib/domains/panorama/test/widgets/poi_summary_card_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/poi_action_buttons.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/poi_summary_card.dart';
import 'package:grande_panorama_ar/domains/panorama/models/poi.dart';
import 'package:grande_panorama_ar/domains/panorama/providers/panorama_providers.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';
import 'package:grande_panorama_ar/utils/i18n/providers/language_provider.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../helpers/test_helpers.dart';

// =============================================================================
// TEST FIXTURES
// =============================================================================

const _intact = POI(
  id: '1',
  name: TranslatableString(
    pt: 'Castelo de Sao Jorge',
    en: "St. George's Castle",
  ),
  category: 'royal',
  x: 0.72,
  y: 0.35,
  description: TranslatableString(
    pt: 'Antiga fortaleza moura na colina de Lisboa, dominou a cidade durante seculos.',
    en: 'Ancient Moorish fortress on the Lisbon hill, dominated the city for centuries.',
  ),
  survivalStatus: 'intact',
);

const _damaged = POI(
  id: '2',
  name: TranslatableString(pt: 'Se de Lisboa', en: 'Lisbon Cathedral'),
  category: 'religious',
  x: 0.60,
  y: 0.40,
  description: TranslatableString(
    pt: 'Catedral medieval.',
    en: 'Medieval cathedral.',
  ),
  survivalStatus: 'damaged',
);

const _destroyed = POI(
  id: '3',
  name: TranslatableString(pt: 'Paco da Ribeira', en: 'Ribeira Palace'),
  category: 'civic',
  x: 0.35,
  y: 0.55,
  description: TranslatableString(
    pt: 'Paco real destruido.',
    en: 'Royal palace destroyed.',
  ),
  survivalStatus: 'destroyed',
);

const _maritime = POI(
  id: '4',
  name: TranslatableString(pt: 'Ribeira das Naus', en: 'Naval Shipyards'),
  category: 'maritime',
  x: 0.20,
  y: 0.65,
  description: TranslatableString(pt: 'Estaleiros navais.', en: 'Naval yards.'),
  survivalStatus: 'intact',
);

const _residential = POI(
  id: '5',
  name: TranslatableString(pt: 'Casas da Ribeira', en: 'Riverside Houses'),
  category: 'commerce',
  x: 0.45,
  y: 0.60,
  description: TranslatableString(
    pt: 'Casas residenciais.',
    en: 'Residential houses.',
  ),
  survivalStatus: 'damaged',
);

// =============================================================================
// HELPERS
// =============================================================================

Future<ProviderContainer> pumpCard(WidgetTester tester, POI poi) async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  final container = ProviderContainer(
    overrides: [
      languageProvider.overrideWith(FixedPortugueseLanguageNotifier.new),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: Scaffold(
          body: Center(child: POISummaryCard(poi: poi)),
        ),
      ),
    ),
  );
  // One pump for initState + SharedPreferences async bookmark load.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return container;
}

// =============================================================================
// TESTS
// =============================================================================

void main() {
  // ---------------------------------------------------------------------------
  // 1–5. Smoke / render
  // ---------------------------------------------------------------------------
  group('POISummaryCard — renders', () {
    testWidgets('1. renders without crashing for intact power POI', (t) async {
      await pumpCard(t, _intact);
      expect(find.byType(POISummaryCard), findsOneWidget);
    });

    testWidgets('2. renders without crashing for destroyed civil POI', (
      t,
    ) async {
      await pumpCard(t, _destroyed);
      expect(find.byType(POISummaryCard), findsOneWidget);
    });

    testWidgets('3. displays the POI name', (t) async {
      await pumpCard(t, _intact);
      expect(find.text('Castelo de Sao Jorge'), findsOneWidget);
    });

    testWidgets('4. description text is present', (t) async {
      await pumpCard(t, _intact);
      // The description is truncated at 80 chars; verify the key widget is present.
      expect(find.byKey(const Key('poi_summary_description')), findsOneWidget);
    });

    testWidgets('5. card is exactly 280 dp wide', (t) async {
      await pumpCard(t, _intact);
      final size = t.getSize(find.byType(POISummaryCard));
      expect(
        size.width,
        280.0,
        reason: 'POISummaryCard must be exactly 280 dp wide',
      );
    });
  });

  // ---------------------------------------------------------------------------
  // 6–10. Category badges
  // ---------------------------------------------------------------------------
  group('POISummaryCard — category badge', () {
    testWidgets('6. royal → Real / Nobre', (t) async {
      await pumpCard(t, _intact); // royal
      expect(find.text('Real / Nobre'), findsOneWidget);
    });

    testWidgets('7. religious → Religioso', (t) async {
      await pumpCard(t, _damaged); // religious
      expect(find.text('Religioso'), findsOneWidget);
    });

    testWidgets('8. civic → Cívico', (t) async {
      await pumpCard(t, _destroyed); // civic
      expect(find.text('Cívico'), findsOneWidget);
    });

    testWidgets('9. maritime → Marítimo', (t) async {
      await pumpCard(t, _maritime); // maritime
      expect(find.text('Marítimo'), findsOneWidget);
    });

    testWidgets('10. commerce → Comércio', (t) async {
      await pumpCard(t, _residential); // commerce
      expect(find.text('Comércio'), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // 11–13. Survival-status badges
  // ---------------------------------------------------------------------------
  group('POISummaryCard — survival badge', () {
    testWidgets('11. intact → Intacto with check icon', (t) async {
      await pumpCard(t, _intact);
      expect(find.text('Intacto'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline_rounded), findsOneWidget);
    });

    testWidgets('12. damaged → Danificado with warning icon', (t) async {
      await pumpCard(t, _damaged);
      expect(find.text('Danificado'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    });

    testWidgets('13. destroyed → Destruido with cancel icon', (t) async {
      await pumpCard(t, _destroyed);
      expect(find.text('Destruido'), findsOneWidget);
      expect(find.byIcon(Icons.cancel_outlined), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // 14–16. Dismiss X
  // ---------------------------------------------------------------------------
  group('POISummaryCard — dismiss X', () {
    testWidgets('14. dismiss key is present', (t) async {
      await pumpCard(t, _intact);
      expect(find.byKey(const Key('poi_summary_dismiss')), findsOneWidget);
    });

    testWidgets('15. tapping dismiss clears poiDisplayModeProvider', (t) async {
      final container = await pumpCard(t, _intact);

      await t.tap(find.byKey(const Key('poi_summary_dismiss')));
      await t.pumpAndSettle();

      expect(container.read(poiDisplayModeProvider), POIDisplayMode.none);
    });

    testWidgets('16. tapping dismiss clears selectedPOIProvider', (t) async {
      final container = await pumpCard(t, _intact);

      // Pre-seed selectedPOI so we can confirm it gets cleared.
      container.read(selectedPOIProvider.notifier).selectPOI(_intact);

      await t.tap(find.byKey(const Key('poi_summary_dismiss')));
      await t.pumpAndSettle();

      expect(container.read(selectedPOIProvider), isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // 17–19. "Mais Info" button
  // ---------------------------------------------------------------------------
  group('POISummaryCard — "Mais Info" button', () {
    testWidgets('17. "Mais Info" key is present', (t) async {
      await pumpCard(t, _intact);
      expect(find.byKey(const Key('poi_summary_mais_info')), findsOneWidget);
    });

    testWidgets(
      '18. tapping "Mais Info" sets poiDisplayModeProvider to sheet',
      (t) async {
        final container = await pumpCard(t, _intact);

        await t.tap(find.byKey(const Key('poi_summary_mais_info')));
        await t.pumpAndSettle();

        expect(container.read(poiDisplayModeProvider), POIDisplayMode.sheet);
      },
    );

    testWidgets('19. selectedPOIProvider unchanged after "Mais Info" tap', (
      t,
    ) async {
      final container = await pumpCard(t, _intact);

      expect(container.read(selectedPOIProvider), isNull); // precondition
      await t.tap(find.byKey(const Key('poi_summary_mais_info')));
      await t.pumpAndSettle();

      // displayMode changed; selectedPOI untouched by this card
      expect(container.read(poiDisplayModeProvider), POIDisplayMode.sheet);
      expect(container.read(selectedPOIProvider), isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // 20–21. Bookmark
  // ---------------------------------------------------------------------------
  group('POISummaryCard — bookmark', () {
    testWidgets('20. bookmark icon is present', (t) async {
      await pumpCard(t, _intact);
      // Either unfilled or filled bookmark icon should be present.
      final hasUnfilled = find
          .byIcon(Icons.favorite_border_rounded)
          .evaluate()
          .isNotEmpty;
      final hasFilled = find
          .byIcon(Icons.favorite_rounded)
          .evaluate()
          .isNotEmpty;
      expect(
        hasUnfilled || hasFilled,
        isTrue,
        reason: 'A bookmark/favorite icon must be present',
      );
    });

    testWidgets('21. bookmark key is present', (t) async {
      await pumpCard(t, _intact);
      expect(find.byKey(const Key('poi_summary_bookmark')), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // 22. POIActionButtons present
  // ---------------------------------------------------------------------------
  group('POISummaryCard — action buttons', () {
    testWidgets('22. POIActionButtons widget is present', (t) async {
      await pumpCard(t, _intact);
      expect(find.byType(POIActionButtons), findsOneWidget);
    });
  });
}
