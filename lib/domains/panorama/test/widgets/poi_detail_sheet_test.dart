// =============================================================================
// POIDetailSheet — WIDGET TESTS
// =============================================================================
//
// Tests for [POIDetailSheet]:
//
//   Renders:
//   1. Renders without crashing for intact (royal) POI
//   2. Renders without crashing for destroyed (civic) POI
//   3. Displays POI name headline
//   4. Displays POI description body text
//   5. Drag handle is present (Key: 'poi_detail_drag_handle')
//   6. Close button is present (Key: 'poi_detail_close_button')
//
//   Section headers:
//   7. 'Categoria' section header is present
//   8. 'Terramoto de 1755' section header is present
//   9. 'Historia' section header is present
//
//   Category section:
//  10. royal    — 'Real / Nobre' text appears
//  11. religious — 'Religioso' text appears
//  12. civic    — 'Cívico' text appears
//
//   Survival-status section:
//  13. intact   — 'Sobreviveu intacto ao terramoto de 1755' appears
//  14. damaged  — 'Danificado' appears in survival row
//  15. destroyed — 'Destruido pelo terramoto de 1755' appears
//
//   Interaction:
//  16. Tapping close button sets poiDisplayModeProvider to none
//  17. After tapping close, poiDisplayModeProvider == POIDisplayMode.none
//
//   Epoch context line:
//  18. poi_detail_epoch_context key is present
//  19. pre1755 epoch → "Este edifício existia antes de 1755"
//  20. earthquake epoch + destroyed → "Destruído no terramoto de 1755"
//
//   Then vs Now row:
//  21. poi_detail_then_vs_now visible for intact POI with currentPhotoUrl
//  22. poi_detail_then_vs_now absent for destroyed POI
//  23. poi_detail_then_vs_now absent for intact POI with null currentPhotoUrl
//
// Run with:
//   flutter test lib/domains/panorama/test/widgets/poi_detail_sheet_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/poi_detail_sheet.dart';
import 'package:grande_panorama_ar/domains/panorama/models/poi.dart';
import 'package:grande_panorama_ar/domains/panorama/providers/panorama_providers.dart';
import 'package:grande_panorama_ar/domains/timeline/models/time_period.dart';
import 'package:grande_panorama_ar/domains/timeline/providers/timeline_provider.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';
import 'package:grande_panorama_ar/utils/i18n/providers/language_provider.dart';

import '../helpers/test_helpers.dart';

// =============================================================================
// TEST FIXTURES
// =============================================================================

const _intactPower = POI(
  id: '1',
  name: TranslatableString(
    pt: 'Castelo de Sao Jorge',
    en: "St. George's Castle",
  ),
  category: 'royal',
  x: 0.72,
  y: 0.35,
  description: TranslatableString(
    pt: 'Antiga fortaleza moura no cimo da colina.',
    en: 'Ancient Moorish fortress on the hilltop.',
  ),
  survivalStatus: 'intact',
);

/// Same as [_intactPower] but with a [currentPhotoUrl] so Then vs Now renders.
const _intactPowerWithPhoto = POI(
  id: '1b',
  name: TranslatableString(
    pt: 'Castelo de Sao Jorge',
    en: "St. George's Castle",
  ),
  category: 'royal',
  x: 0.72,
  y: 0.35,
  description: TranslatableString(
    pt: 'Antiga fortaleza moura no cimo da colina.',
    en: 'Ancient Moorish fortress on the hilltop.',
  ),
  survivalStatus: 'intact',
  currentPhotoUrl: 'https://example.com/castle.jpg',
);

const _destroyedCivil = POI(
  id: '3',
  name: TranslatableString(pt: 'Paco da Ribeira', en: 'Ribeira Palace'),
  category: 'civic',
  x: 0.35,
  y: 0.55,
  description: TranslatableString(
    pt: 'Paco real destruido pelo terramoto.',
    en: 'Royal palace destroyed by the earthquake.',
  ),
  survivalStatus: 'destroyed',
);

const _damagedReligious = POI(
  id: '2',
  name: TranslatableString(pt: 'Se de Lisboa', en: 'Lisbon Cathedral'),
  category: 'religious',
  x: 0.60,
  y: 0.40,
  description: TranslatableString(
    pt: 'Catedral medieval danificada.',
    en: 'Damaged medieval cathedral.',
  ),
  survivalStatus: 'damaged',
);

// =============================================================================
// HELPERS
// =============================================================================

Future<ProviderContainer> pumpSheet(
  WidgetTester tester,
  POI poi, {
  TimePeriod epoch = TimePeriod.pre1755,
}) async {
  final container = ProviderContainer(
    overrides: [
      languageProvider.overrideWith(FixedPortugueseLanguageNotifier.new),
      // Start with sheet mode so the sheet is visible.
      poiDisplayModeProvider.overrideWith(() => _SheetModeNotifier()),
      // Allow callers to pin the active epoch for epoch-context assertions.
      timelineProvider.overrideWith(() => _FixedEpochNotifier(epoch)),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: Scaffold(
          body: SizedBox.expand(child: POIDetailSheet(poi: poi)),
        ),
      ),
    ),
  );
  // One pump to build the DraggableScrollableSheet.
  await tester.pump();
  return container;
}

/// Notifier pre-seeded to [POIDisplayMode.sheet] so the sheet renders open.
class _SheetModeNotifier extends PoiDisplayModeNotifier {
  @override
  POIDisplayMode build() => POIDisplayMode.sheet;
}

/// Notifier pinned to a fixed [TimePeriod] for epoch-context assertions.
class _FixedEpochNotifier extends TimelineNotifier {
  _FixedEpochNotifier(this._epoch);
  final TimePeriod _epoch;

  @override
  TimePeriod build() => _epoch;
}

// =============================================================================
// TESTS
// =============================================================================

void main() {
  // ---------------------------------------------------------------------------
  // Smoke / render
  // ---------------------------------------------------------------------------
  group('POIDetailSheet — renders', () {
    testWidgets('renders without crashing for intact power POI', (t) async {
      await pumpSheet(t, _intactPower);
      expect(find.byType(POIDetailSheet), findsOneWidget);
    });

    testWidgets('renders without crashing for destroyed civil POI', (t) async {
      await pumpSheet(t, _destroyedCivil);
      expect(find.byType(POIDetailSheet), findsOneWidget);
    });

    testWidgets('displays POI name headline', (t) async {
      await pumpSheet(t, _intactPower);
      expect(find.text('Castelo de Sao Jorge'), findsOneWidget);
    });

    testWidgets('displays POI description body text', (t) async {
      await pumpSheet(t, _intactPower);
      expect(
        find.text('Antiga fortaleza moura no cimo da colina.'),
        findsOneWidget,
      );
    });

    testWidgets('drag handle is present', (t) async {
      await pumpSheet(t, _intactPower);
      expect(find.byKey(const Key('poi_detail_drag_handle')), findsOneWidget);
    });

    testWidgets('close button is present', (t) async {
      await pumpSheet(t, _intactPower);
      expect(find.byKey(const Key('poi_detail_close_button')), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // Section headers
  // ---------------------------------------------------------------------------
  group('POIDetailSheet — section headers', () {
    testWidgets('Categoria section header is present', (t) async {
      await pumpSheet(t, _intactPower);
      expect(find.text('Categoria'), findsOneWidget);
    });

    testWidgets('Terramoto de 1755 section header is present', (t) async {
      await pumpSheet(t, _intactPower);
      expect(find.text('Terramoto de 1755'), findsOneWidget);
    });

    testWidgets('Historia section header is present', (t) async {
      await pumpSheet(t, _intactPower);
      expect(find.text('Historia'), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // Category section
  // ---------------------------------------------------------------------------
  group('POIDetailSheet — category section', () {
    testWidgets('power → Poder in category row', (t) async {
      await pumpSheet(t, _intactPower);
      expect(find.text('Real / Nobre'), findsOneWidget);
    });

    testWidgets('religious → Religioso in category row', (t) async {
      await pumpSheet(t, _damagedReligious);
      expect(find.text('Religioso'), findsOneWidget);
    });

    testWidgets('civil → Civil in category row', (t) async {
      await pumpSheet(t, _destroyedCivil);
      expect(find.text('Cívico'), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // Survival-status section
  // ---------------------------------------------------------------------------
  group('POIDetailSheet — survival-status section', () {
    testWidgets('intact → full intact label', (t) async {
      await pumpSheet(t, _intactPower);
      expect(
        find.text('Sobreviveu intacto ao terramoto de 1755'),
        findsOneWidget,
      );
    });

    testWidgets('damaged → damaged label contains Danificado', (t) async {
      await pumpSheet(t, _damagedReligious);
      expect(
        find.text('Danificado — reconstruido posteriormente'),
        findsOneWidget,
      );
    });

    testWidgets('destroyed → full destroyed label', (t) async {
      await pumpSheet(t, _destroyedCivil);
      expect(find.text('Destruido pelo terramoto de 1755'), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // Interaction: close button dismisses the sheet
  // ---------------------------------------------------------------------------
  group('POIDetailSheet — close interaction', () {
    testWidgets('tapping close button sets poiDisplayModeProvider to none', (
      t,
    ) async {
      final container = await pumpSheet(t, _intactPower);

      // Precondition: sheet mode is active.
      expect(container.read(poiDisplayModeProvider), POIDisplayMode.sheet);

      await t.tap(find.byKey(const Key('poi_detail_close_button')));
      await t.pumpAndSettle();

      expect(
        container.read(poiDisplayModeProvider),
        POIDisplayMode.none,
        reason: 'Close button must dismiss the sheet by setting mode to none',
      );
    });
  });

  // ---------------------------------------------------------------------------
  // Epoch context line (assertions 18–20)
  // ---------------------------------------------------------------------------
  group('POIDetailSheet — epoch context line', () {
    testWidgets('poi_detail_epoch_context key is present', (t) async {
      await pumpSheet(t, _intactPower);
      expect(find.byKey(const Key('poi_detail_epoch_context')), findsOneWidget);
    });

    testWidgets('pre1755 epoch → "Este edifício existia antes de 1755"', (
      t,
    ) async {
      await pumpSheet(t, _intactPower, epoch: TimePeriod.pre1755);
      expect(find.text('Este edifício existia antes de 1755'), findsOneWidget);
    });

    testWidgets(
      'earthquake epoch + destroyed → "Destruído no terramoto de 1755"',
      (t) async {
        await pumpSheet(t, _destroyedCivil, epoch: TimePeriod.earthquake);
        expect(find.text('Destruído no terramoto de 1755'), findsOneWidget);
      },
    );
  });

  // ---------------------------------------------------------------------------
  // Then vs Now row (assertions 21–23)
  // ---------------------------------------------------------------------------
  group('POIDetailSheet — Then vs Now row', () {
    testWidgets(
      'poi_detail_then_vs_now visible for intact POI with currentPhotoUrl',
      (t) async {
        await pumpSheet(t, _intactPowerWithPhoto);
        expect(
          find.byKey(const Key('poi_detail_then_vs_now')),
          findsOneWidget,
          reason: 'Then vs Now must render for intact POI with currentPhotoUrl',
        );
      },
    );

    testWidgets('poi_detail_then_vs_now absent for destroyed POI', (t) async {
      await pumpSheet(t, _destroyedCivil);
      expect(
        find.byKey(const Key('poi_detail_then_vs_now')),
        findsNothing,
        reason: 'Then vs Now must not render for destroyed POIs',
      );
    });

    testWidgets(
      'poi_detail_then_vs_now absent for intact POI with null currentPhotoUrl',
      (t) async {
        // _intactPower has no currentPhotoUrl
        await pumpSheet(t, _intactPower);
        expect(
          find.byKey(const Key('poi_detail_then_vs_now')),
          findsNothing,
          reason: 'Then vs Now must not render when currentPhotoUrl is null',
        );
      },
    );
  });
}
