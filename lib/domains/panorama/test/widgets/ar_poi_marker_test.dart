// =============================================================================
// ARPOIMarker — WIDGET TESTS (v2 — redesigned marker)
// =============================================================================
//
// Tests for [ARPOIMarker] after the LOD / destruction-spectrum redesign:
//
//   1. Renders without crashing for all 8 POI types (large tier)
//   2. isVisible=false → SizedBox.shrink (no GestureDetector, no label)
//   3. isVisible=true (default) → GestureDetector present
//   4. Label shown for large tier, absent for small tier
//   5. isSelected=true → AnimatedScale present wrapping content
//   6. showLabel=false → label not rendered even on large tier
//   7. onTap fires exactly once when tapped
//   8. onTap does not fire when isVisible=false
//   9. All 4 LOD tiers render without error
//  10. micro tier has no label
//  11. Icon visibility by LOD tier
//  12. RepaintBoundary present (paint isolation)
//  13. AnimatedContainer for selected morph
//  14. BackdropFilter is absent (C8 performance fix, iOS rule)
//  15. kDestructionColors single source of truth
//  16. Marker circle uses accentColor fill (vivid — unified with legend TypeCell)
//  17. All 8 POI types have distinct accentColors (model unit test)
//  18. ARPOIMarkerIcon renders Icon widget (not CustomPaint)
//  19. Icon color is white on vivid fill (large tier)
//
// Run with:
//   flutter test lib/domains/panorama/test/widgets/ar_poi_marker_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/ar_poi_marker.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/marker_icons.dart';
import 'package:grande_panorama_ar/domains/panorama/models/poi.dart';
import 'package:grande_panorama_ar/domains/panorama/services/poi_visibility_service.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';

import '../helpers/test_helpers.dart';

// ─────────────────────────────────────────────────────────────────────────────
// FIXTURES
// ─────────────────────────────────────────────────────────────────────────────

const _poiMilitary = POI(
  id: 'p1',
  name: TranslatableString(pt: 'Castelo', en: 'Castle'),
  category: 'military',
  x: 0.5,
  y: 0.5,
  description: TranslatableString(pt: '', en: ''),
  survivalStatus: 'intact',
  destructionLevel: 0,
);

const _poiReligious = POI(
  id: 'p2',
  name: TranslatableString(pt: 'Igreja', en: 'Church'),
  category: 'religious',
  x: 0.5,
  y: 0.5,
  description: TranslatableString(pt: '', en: ''),
  survivalStatus: 'intact',
  destructionLevel: 20,
);

const _poiCivic = POI(
  id: 'p3',
  name: TranslatableString(pt: 'Câmara', en: 'Town Hall'),
  category: 'civic',
  x: 0.5,
  y: 0.5,
  description: TranslatableString(pt: '', en: ''),
  survivalStatus: 'intact',
  destructionLevel: 50,
);

const _poiMaritime = POI(
  id: 'p4',
  name: TranslatableString(pt: 'Porto', en: 'Port'),
  category: 'maritime',
  x: 0.5,
  y: 0.5,
  description: TranslatableString(pt: '', en: ''),
  survivalStatus: 'intact',
  destructionLevel: 80,
);

// ─────────────────────────────────────────────────────────────────────────────
// TESTS
// ─────────────────────────────────────────────────────────────────────────────

void main() {
  // ── 1. Smoke: all 8 POI types render without error ──────────────────────

  group('ARPOIMarker — smoke (all 8 types)', () {
    const types = [
      'military',
      'royal',
      'religious',
      'civic',
      'maritime',
      'infrastructure',
      'landscape',
      'commerce',
    ];
    for (final type in types) {
      testWidgets('renders without error — $type', (tester) async {
        final poi = POI(
          id: 't_$type',
          name: const TranslatableString(pt: 'Test', en: 'Test'),
          category: type,
          x: 0.5,
          y: 0.5,
          description: const TranslatableString(pt: '', en: ''),
          survivalStatus: 'intact',
          destructionLevel: 0,
        );
        await buildTestWidget(
          tester,
          ARPOIMarker(poi: poi, lodScale: MarkerScaleTier.large, onTap: () {}),
          withScaffold: true,
        );
        expect(find.byType(ARPOIMarker), findsOneWidget);
        expect(find.byType(ErrorWidget), findsNothing);
      });
    }
  });

  // ── 2 & 3. Visibility ────────────────────────────────────────────────────

  group('ARPOIMarker — visibility', () {
    testWidgets('isVisible=false → no GestureDetector, no label', (
      tester,
    ) async {
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: testPOI,
          lodScale: MarkerScaleTier.large,
          onTap: () {},
          isVisible: false,
        ),
        withScaffold: true,
      );
      expect(find.byType(GestureDetector), findsNothing);
      expect(find.text(testPOI.name.pt), findsNothing);
    });

    testWidgets('isVisible=true (default) → GestureDetector present', (
      tester,
    ) async {
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: testPOI,
          lodScale: MarkerScaleTier.large,
          onTap: () {},
        ),
        withScaffold: true,
      );
      expect(find.byType(GestureDetector), findsAtLeastNWidgets(1));
    });
  });

  // ── 4. Label shown for large/medium tiers only ───────────────────────────

  group('ARPOIMarker — label LOD', () {
    testWidgets('large tier shows label', (tester) async {
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: _poiReligious,
          lodScale: MarkerScaleTier.large,
          showLabel: true,
          onTap: () {},
        ),
        withScaffold: true,
      );
      expect(find.text('Igreja'), findsOneWidget);
    });

    testWidgets('medium tier shows label', (tester) async {
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: _poiReligious,
          lodScale: MarkerScaleTier.medium,
          showLabel: true,
          onTap: () {},
        ),
        withScaffold: true,
      );
      expect(find.text('Igreja'), findsOneWidget);
    });

    testWidgets('small tier hides label (showLabel defaults false)', (
      tester,
    ) async {
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: _poiCivic,
          lodScale: MarkerScaleTier.small,
          showLabel: false,
          onTap: () {},
        ),
        withScaffold: true,
      );
      expect(find.text('Câmara'), findsNothing);
    });

    testWidgets('micro tier hides label', (tester) async {
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: _poiMaritime,
          lodScale: MarkerScaleTier.micro,
          showLabel: false,
          onTap: () {},
        ),
        withScaffold: true,
      );
      expect(find.text('Porto'), findsNothing);
    });
  });

  // ── 5. isSelected state ───────────────────────────────────────────────────

  group('ARPOIMarker — isSelected', () {
    testWidgets('isSelected=true → AnimatedScale present', (tester) async {
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: _poiMilitary,
          lodScale: MarkerScaleTier.large,
          isSelected: true,
          onTap: () {},
        ),
        withScaffold: true,
      );
      // AnimatedScale wraps the entire marker when selected.
      expect(find.byType(AnimatedScale), findsOneWidget);
      // Drain the 1200 ms Future.delayed from _startSelectedAnimations.
      await tester.pump(const Duration(milliseconds: 1300));
    });

    testWidgets(
      'isSelected=false (default) → AnimatedScale still wraps (scale=1.0)',
      (tester) async {
        await buildTestWidget(
          tester,
          ARPOIMarker(
            poi: _poiMilitary,
            lodScale: MarkerScaleTier.large,
            isSelected: false,
            onTap: () {},
          ),
          withScaffold: true,
        );
        // AnimatedScale is always present in the widget tree (scale differs).
        expect(find.byType(AnimatedScale), findsOneWidget);
        final scale = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
        expect(scale.scale, 1.0);
      },
    );

    testWidgets('isSelected=true → AnimatedScale with scale > 1', (
      tester,
    ) async {
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: _poiMilitary,
          lodScale: MarkerScaleTier.large,
          isSelected: true,
          onTap: () {},
        ),
        withScaffold: true,
      );
      final scale = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
      expect(scale.scale, greaterThan(1.0));
      // Drain the 1200 ms Future.delayed from _startSelectedAnimations.
      await tester.pump(const Duration(milliseconds: 1300));
    });
  });

  // ── 6. showLabel=false ────────────────────────────────────────────────────

  group('ARPOIMarker — showLabel=false', () {
    testWidgets('label absent even on large tier when showLabel=false', (
      tester,
    ) async {
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: _poiReligious,
          lodScale: MarkerScaleTier.large,
          showLabel: false,
          onTap: () {},
        ),
        withScaffold: true,
      );
      expect(find.text('Igreja'), findsNothing);
    });
  });

  // ── 7 & 8. onTap ─────────────────────────────────────────────────────────

  group('ARPOIMarker — onTap', () {
    testWidgets('fires exactly once when tapped', (tester) async {
      var tapCount = 0;
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: testPOI,
          lodScale: MarkerScaleTier.large,
          onTap: () => tapCount++,
        ),
        withScaffold: true,
      );
      await tester.tap(find.byType(GestureDetector).first);
      await tester.pump();
      expect(tapCount, 1);
    });

    testWidgets('does not fire when isVisible=false', (tester) async {
      var tapCount = 0;
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: testPOI,
          lodScale: MarkerScaleTier.large,
          onTap: () => tapCount++,
          isVisible: false,
        ),
        withScaffold: true,
      );
      expect(find.byType(GestureDetector), findsNothing);
      expect(tapCount, 0);
    });
  });

  // ── 9. All 4 LOD tiers render without error ───────────────────────────────

  group('ARPOIMarker — all 4 LOD tiers', () {
    for (final tier in MarkerScaleTier.values) {
      testWidgets('tier ${tier.name} renders without error', (tester) async {
        await buildTestWidget(
          tester,
          ARPOIMarker(
            poi: _poiMilitary,
            lodScale: tier,
            showLabel: tier.labelEligible,
            onTap: () {},
          ),
          withScaffold: true,
        );
        expect(find.byType(ARPOIMarker), findsOneWidget);
        expect(find.byType(ErrorWidget), findsNothing);
      });
    }
  });

  // ── 10. Destruction spectrum: all levels render without error ─────────────

  group('ARPOIMarker — destruction spectrum', () {
    for (final level in [0, 25, 50, 75, 100]) {
      testWidgets('destructionLevel=$level renders without error', (
        tester,
      ) async {
        final poi = POI(
          id: 'd_$level',
          name: const TranslatableString(pt: 'Test', en: 'Test'),
          category: 'military',
          x: 0.5,
          y: 0.5,
          description: const TranslatableString(pt: '', en: ''),
          survivalStatus: level == 0 ? 'intact' : 'destroyed',
          destructionLevel: level,
        );
        await buildTestWidget(
          tester,
          ARPOIMarker(poi: poi, lodScale: MarkerScaleTier.large, onTap: () {}),
          withScaffold: true,
        );
        expect(find.byType(ARPOIMarker), findsOneWidget);
        expect(find.byType(ErrorWidget), findsNothing);
      });
    }
  });

  // ── 11. Icon visibility by tier ───────────────────────────────────────────

  group('ARPOIMarker — icon visibility by LOD tier', () {
    testWidgets('large tier: CustomPaint icon is present', (tester) async {
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: _poiMilitary,
          lodScale: MarkerScaleTier.large,
          onTap: () {},
        ),
        withScaffold: true,
      );
      // Both the _DashedBorderPainter and _IconPainter use CustomPaint.
      // large tier shows the icon, so at least 2 CustomPaint widgets.
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(2));
    });

    testWidgets('medium tier: CustomPaint icon is present', (tester) async {
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: _poiMilitary,
          lodScale: MarkerScaleTier.medium,
          onTap: () {},
        ),
        withScaffold: true,
      );
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(2));
    });

    testWidgets('small tier: only border painter (no icon CustomPaint)', (
      tester,
    ) async {
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: _poiMilitary,
          lodScale: MarkerScaleTier.small,
          showLabel: false,
          onTap: () {},
        ),
        withScaffold: true,
      );
      // Small: no icon drawn → only _DashedBorderPainter CustomPaint.
      final painters = tester.widgetList<CustomPaint>(
        find.descendant(
          of: find.byType(ARPOIMarker),
          matching: find.byType(CustomPaint),
        ),
      );
      expect(
        painters.length,
        1,
        reason: 'Small tier should only have border painter',
      );
    });

    testWidgets('micro tier: only border painter (no icon CustomPaint)', (
      tester,
    ) async {
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: _poiMilitary,
          lodScale: MarkerScaleTier.micro,
          showLabel: false,
          onTap: () {},
        ),
        withScaffold: true,
      );
      final painters = tester.widgetList<CustomPaint>(
        find.descendant(
          of: find.byType(ARPOIMarker),
          matching: find.byType(CustomPaint),
        ),
      );
      expect(
        painters.length,
        1,
        reason: 'Micro tier should only have border painter',
      );
    });
  });

  // ── 12. RepaintBoundary wraps marker ─────────────────────────────────────

  group('ARPOIMarker — paint optimisations', () {
    testWidgets('RepaintBoundary is present (paint isolation)', (tester) async {
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: _poiMilitary,
          lodScale: MarkerScaleTier.large,
          onTap: () {},
        ),
        withScaffold: true,
      );
      expect(
        find.descendant(
          of: find.byType(ARPOIMarker),
          matching: find.byType(RepaintBoundary),
        ),
        findsAtLeastNWidgets(1),
      );
    });

    testWidgets('Opacity widget wraps marker when opacity < 1.0', (
      tester,
    ) async {
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: _poiMilitary,
          lodScale: MarkerScaleTier.large,
          opacity: 0.45,
          onTap: () {},
        ),
        withScaffold: true,
      );
      expect(
        find.descendant(
          of: find.byType(ARPOIMarker),
          matching: find.byType(Opacity),
        ),
        findsAtLeastNWidgets(1),
      );
    });

    testWidgets('no Opacity widget when opacity == 1.0 (default)', (
      tester,
    ) async {
      // opacity=1.0 skips the Opacity wrapper for performance.
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: _poiMilitary,
          lodScale: MarkerScaleTier.large,
          onTap: () {},
        ),
        withScaffold: true,
      );
      expect(
        find.descendant(
          of: find.byType(ARPOIMarker),
          matching: find.byType(Opacity),
        ),
        findsNothing,
      );
    });
  });

  // ── 13. AnimatedContainer for selected morph ──────────────────────────────

  group('ARPOIMarker — selected morph', () {
    testWidgets('AnimatedContainer is present (shape/shadow animation)', (
      tester,
    ) async {
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: _poiMilitary,
          lodScale: MarkerScaleTier.large,
          isSelected: true,
          onTap: () {},
        ),
        withScaffold: true,
      );
      expect(
        find.descendant(
          of: find.byType(ARPOIMarker),
          matching: find.byType(AnimatedContainer),
        ),
        findsAtLeastNWidgets(1),
      );
      // Drain the 1200 ms Future.delayed from _startSelectedAnimations.
      await tester.pump(const Duration(milliseconds: 1300));
    });
  });

  // ── 14. BackdropFilter is absent ─────────────────────────────────────────
  //
  // C8 fix: BackdropFilter was removed from ARPOIMarker for iOS performance.
  // This test is a regression guard — if someone re-adds it, CI fails.

  group('ARPOIMarker — no BackdropFilter (C8 performance fix)', () {
    testWidgets('BackdropFilter absent for military type', (tester) async {
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: _poiMilitary,
          lodScale: MarkerScaleTier.large,
          onTap: () {},
        ),
        withScaffold: true,
      );
      expect(
        find.descendant(
          of: find.byType(ARPOIMarker),
          matching: find.byType(BackdropFilter),
        ),
        findsNothing,
        reason: 'BackdropFilter was removed in C8 — do not re-add (iOS jank)',
      );
    });

    testWidgets('BackdropFilter absent for religious type', (tester) async {
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: _poiReligious,
          lodScale: MarkerScaleTier.large,
          onTap: () {},
        ),
        withScaffold: true,
      );
      expect(
        find.descendant(
          of: find.byType(ARPOIMarker),
          matching: find.byType(BackdropFilter),
        ),
        findsNothing,
      );
    });

    testWidgets('BackdropFilter absent across all 4 LOD tiers', (tester) async {
      for (final tier in MarkerScaleTier.values) {
        await buildTestWidget(
          tester,
          ARPOIMarker(
            poi: _poiMilitary,
            lodScale: tier,
            showLabel: tier.labelEligible,
            onTap: () {},
          ),
          withScaffold: true,
        );
        expect(
          find.descendant(
            of: find.byType(ARPOIMarker),
            matching: find.byType(BackdropFilter),
          ),
          findsNothing,
          reason: 'BackdropFilter must be absent at tier ${tier.name}',
        );
      }
    });
  });

  // ── 15. kDestructionColors — single source of truth ──────────────────────
  //
  // ARPOIMarker uses kDestructionColors from poi.dart (not hardcoded values).
  // These unit checks guard the expected spectrum values.

  group('ARPOIMarker — kDestructionColors single source', () {
    test('kDestructionColors has 6 stops', () {
      expect(kDestructionColors.length, 6);
    });

    test('first stop is intact green 0xFF22C55E', () {
      expect(kDestructionColors.first, const Color(0xFF22C55E));
    });

    test('last stop is vanished dark red 0xFF991B1B', () {
      expect(kDestructionColors.last, const Color(0xFF991B1B));
    });

    test('all 6 stops are distinct', () {
      expect(kDestructionColors.toSet().length, 6);
    });
  });

  // ── 16. Marker uses vivid accentColor fill (unified with legend TypeCell) ──
  //
  // ARPOIMarker now uses type.accentColor (saturated/vivid) as the circle fill,
  // matching the legend _TypeCell. This makes all 8 types visually distinct
  // even for small/micro markers on the panorama.

  group('ARPOIMarker — marker circle uses accentColor fill', () {
    testWidgets(
      'military marker AnimatedContainer has military accentColor fill',
      (tester) async {
        await buildTestWidget(
          tester,
          ARPOIMarker(
            poi: _poiMilitary,
            lodScale: MarkerScaleTier.large,
            onTap: () {},
          ),
          withScaffold: true,
        );
        final containers = tester
            .widgetList<AnimatedContainer>(
              find.descendant(
                of: find.byType(ARPOIMarker),
                matching: find.byType(AnimatedContainer),
              ),
            )
            .toList();
        final hasMilitaryAccent = containers.any((ac) {
          final deco = ac.decoration;
          if (deco is BoxDecoration) {
            return deco.color == POIType.military.accentColor;
          }
          return false;
        });
        expect(
          hasMilitaryAccent,
          isTrue,
          reason:
              'military marker must use accentColor ${POIType.military.accentColor} (vivid red)',
        );
      },
    );

    testWidgets(
      'religious marker AnimatedContainer has religious accentColor fill',
      (tester) async {
        await buildTestWidget(
          tester,
          ARPOIMarker(
            poi: _poiReligious,
            lodScale: MarkerScaleTier.large,
            onTap: () {},
          ),
          withScaffold: true,
        );
        final containers = tester
            .widgetList<AnimatedContainer>(
              find.descendant(
                of: find.byType(ARPOIMarker),
                matching: find.byType(AnimatedContainer),
              ),
            )
            .toList();
        final hasReligiousAccent = containers.any((ac) {
          final deco = ac.decoration;
          if (deco is BoxDecoration) {
            return deco.color == POIType.religious.accentColor;
          }
          return false;
        });
        expect(
          hasReligiousAccent,
          isTrue,
          reason:
              'religious marker must use accentColor ${POIType.religious.accentColor} (violet-500)',
        );
      },
    );

    testWidgets('civic marker AnimatedContainer has civic accentColor fill', (
      tester,
    ) async {
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: _poiCivic,
          lodScale: MarkerScaleTier.large,
          onTap: () {},
        ),
        withScaffold: true,
      );
      final containers = tester
          .widgetList<AnimatedContainer>(
            find.descendant(
              of: find.byType(ARPOIMarker),
              matching: find.byType(AnimatedContainer),
            ),
          )
          .toList();
      final hasCivicAccent = containers.any((ac) {
        final deco = ac.decoration;
        if (deco is BoxDecoration) {
          return deco.color == POIType.civic.accentColor;
        }
        return false;
      });
      expect(
        hasCivicAccent,
        isTrue,
        reason:
            'civic marker must use accentColor ${POIType.civic.accentColor}',
      );
    });

    testWidgets(
      'maritime marker AnimatedContainer has maritime accentColor fill',
      (tester) async {
        await buildTestWidget(
          tester,
          ARPOIMarker(
            poi: _poiMaritime,
            lodScale: MarkerScaleTier.large,
            onTap: () {},
          ),
          withScaffold: true,
        );
        final containers = tester
            .widgetList<AnimatedContainer>(
              find.descendant(
                of: find.byType(ARPOIMarker),
                matching: find.byType(AnimatedContainer),
              ),
            )
            .toList();
        final hasMaritimeAccent = containers.any((ac) {
          final deco = ac.decoration;
          if (deco is BoxDecoration) {
            return deco.color == POIType.maritime.accentColor;
          }
          return false;
        });
        expect(
          hasMaritimeAccent,
          isTrue,
          reason:
              'maritime marker must use accentColor ${POIType.maritime.accentColor}',
        );
      },
    );
  });

  // ── 17. All 8 POI types have distinct accentColors ────────────────────────
  //
  // Model-layer unit test: every POIType must have a unique accentColor so
  // markers on the panorama are always visually distinguishable.

  group('POIType — all 8 accentColors are visually distinct', () {
    test('no two POIType values share the same accentColor', () {
      final colors = POIType.values.map((t) => t.accentColor).toList();
      final unique = colors.toSet();
      expect(
        unique.length,
        equals(POIType.values.length),
        reason:
            'Every POIType must have a unique accentColor — found duplicates: '
            '${colors.where((c) => colors.where((x) => x == c).length > 1).toSet()}',
      );
    });

    test('accentColor differs from markerBackground for every type', () {
      for (final type in POIType.values) {
        expect(
          type.accentColor,
          isNot(equals(type.markerBackground)),
          reason:
              '${type.name}: accentColor must be different from markerBackground '
              '(one is vivid, the other is deep-dark)',
        );
      }
    });
  });

  // ── 18. ARPOIMarkerIcon renders an Icon widget ────────────────────────────
  //
  // Confirms the Material-icon approach: ARPOIMarkerIcon always builds an
  // Icon() widget. (Flutter's Icon uses CustomPaint internally — we don't
  // test for that; we just confirm the Icon widget is present.)

  group('ARPOIMarkerIcon — renders Icon widget', () {
    for (final entry in const {
      'cross': 'religious',
      'crown': 'royal',
      'shield': 'military',
      'columns': 'civic',
      'anchor': 'maritime',
      'arch': 'infrastructure',
      'hill': 'landscape',
      'scales': 'commerce',
    }.entries) {
      testWidgets(
        'iconKey "${entry.key}" (${entry.value}) builds Icon widget',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: ARPOIMarkerIcon(
                  iconKey: entry.key,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          );
          expect(
            find.byType(Icon),
            findsOneWidget,
            reason:
                'ARPOIMarkerIcon must render exactly one Icon widget '
                'for iconKey "${entry.key}"',
          );
        },
      );
    }
  });

  // ── 19. ARPOIMarker icon color is white at large tier ─────────────────────
  //
  // Large-tier markers show the icon — verify it uses Colors.white so it
  // contrasts on the vivid accentColor background.

  group('ARPOIMarker — icon color is white on vivid fill (large tier)', () {
    testWidgets('Icon widget inside large-tier marker has color white', (
      tester,
    ) async {
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: _poiReligious,
          lodScale: MarkerScaleTier.large,
          onTap: () {},
        ),
        withScaffold: true,
      );
      // Large tier renders ARPOIMarkerIcon → Icon. Find all Icon widgets inside
      // the marker and verify at least one has Colors.white.
      final icons = tester
          .widgetList<Icon>(
            find.descendant(
              of: find.byType(ARPOIMarker),
              matching: find.byType(Icon),
            ),
          )
          .toList();
      expect(icons, isNotEmpty, reason: 'Large-tier marker must have an Icon');
      final hasWhite = icons.any((ic) => ic.color == Colors.white);
      expect(
        hasWhite,
        isTrue,
        reason:
            'The icon inside a large-tier ARPOIMarker must be white '
            '(for contrast on vivid accentColor background)',
      );
    });

    testWidgets('military large-tier marker Icon is white', (tester) async {
      await buildTestWidget(
        tester,
        ARPOIMarker(
          poi: _poiMilitary,
          lodScale: MarkerScaleTier.large,
          onTap: () {},
        ),
        withScaffold: true,
      );
      final icons = tester
          .widgetList<Icon>(
            find.descendant(
              of: find.byType(ARPOIMarker),
              matching: find.byType(Icon),
            ),
          )
          .toList();
      final hasWhite = icons.any((ic) => ic.color == Colors.white);
      expect(hasWhite, isTrue);
    });
  });
}
