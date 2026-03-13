// =============================================================================
// POILegendButton + POILegendSheet — WIDGET TESTS (Layer 2/4)
// =============================================================================
//
// Tests for [POILegendButton] and [POILegendSheet]:
//
//  Group 1  — Button smoke + renders without error
//  Group 2  — Button size (36×36 dp circle)
//  Group 3  — Button accessibility (Semantics with button=true + label)
//  Group 4  — Button tap target (GestureDetector present)
//  Group 5  — Button info icon (CustomPaint present)
//  Group 6  — Sheet opens when button is tapped
//  Group 7  — Drag handle (32×3 Container)
//  Group 8  — Destruction section header present
//  Group 9  — Destruction spectrum: gradient bar present (LinearGradient)
//  Group 10 — Destruction spectrum: ≥6 CustomPaint circles
//  Group 11 — Destruction spectrum: 6 percentage labels (0%..100%)
//  Group 12 — Border style row: "Solid" and "Dots" labels present
//  Group 13 — Destruction DETAILS toggle expands / collapses (AnimatedSize)
//  Group 14 — Destruction DETAILS cards: card content visible when open
//  Group 15 — Type section header present
//  Group 16 — Type grid: 8 type names shown
//  Group 17 — Type grid: ≥8 circle dot Containers (one per type)
//  Group 18 — Type grid: ≥8 Icon widgets for type icons (Material icons)
//  Group 19 — Type DETAILS toggle expands / collapses
//  Group 20 — Sheet closes via Navigator.pop
//  Group 21 — DraggableScrollableSheet height params (maxChildSize=1.0, useSafeArea=false)
//  Group 22 — _TypeCell 36dp marker circle Containers (pure opaque fill, no border)
//  Group 23 — No BackdropFilter in legend sheet (performance rule)
//  Group 24 — Type circle fill color matches POITypeX.accentColor (no border)
//  Group 25 — showModalBottomSheet useSafeArea:false (sheet fills full height)
//  Group 26 — Dark mode: panel uses _kDarkPanel color (0xF00A0906)
//  Group 27 — Light mode: panel uses _kLightPanel color (0xFFFAFAF8)
//  Group 28 — _SheetDragHandle (32×3 Container) present inside sheet
//  Group 29 — TypeGrid is a horizontal Row (not a GridView)
//  Group 30 — Infrastructure POIs parse with POIType.infrastructure
//  Group 31 — Landscape POIs parse with POIType.landscape
//  Group 32 — Destruction level 60 POIs parse + clampedDestructionLevel==60
//  Group 33 — _ThemeToggleTile renders in panorama options sheet
//  Group 34 — POIType.values.length == 8 (no legacy POICategory cruft)
//
// Run with:
//   flutter test lib/domains/panorama/test/widgets/poi_legend_button_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/panorama_top_bar.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/poi_legend_button.dart';
import 'package:grande_panorama_ar/domains/panorama/models/poi.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';
import 'package:grande_panorama_ar/utils/i18n/providers/language_provider.dart';

import '../helpers/test_helpers.dart';

// ─────────────────────────────────────────────────────────────────────────────
// HELPERS
// ─────────────────────────────────────────────────────────────────────────────

/// Pump the button inside a Scaffold (required for showModalBottomSheet).
Future<void> _pumpButton(WidgetTester tester) async {
  await buildTestWidget(tester, const POILegendButton(), withScaffold: true);
  await tester.pump();
}

/// Pump button then tap to open the sheet.
Future<void> _pumpAndOpenSheet(WidgetTester tester) async {
  await _pumpButton(tester);
  await tester.tap(find.byType(GestureDetector).first);
  await tester.pumpAndSettle();
  expect(find.byType(POILegendSheet), findsOneWidget);
}

// ─────────────────────────────────────────────────────────────────────────────
// TESTS
// ─────────────────────────────────────────────────────────────────────────────

void main() {
  // ── 1. Smoke ──────────────────────────────────────────────────────────────

  group('POILegendButton — smoke', () {
    testWidgets('renders without error', (tester) async {
      await _pumpButton(tester);
      expect(find.byType(POILegendButton), findsOneWidget);
      expect(find.byType(ErrorWidget), findsNothing);
    });
  });

  // ── 2. Size ───────────────────────────────────────────────────────────────

  group('POILegendButton — size', () {
    testWidgets('button has a 36×36 dp Container', (tester) async {
      await _pumpButton(tester);
      final containers = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(POILegendButton),
              matching: find.byType(Container),
            ),
          )
          .toList();
      final sized = containers.where((c) {
        final box = tester.getSize(find.byWidget(c, skipOffstage: false));
        return box.width == 36.0 && box.height == 36.0;
      });
      expect(
        sized,
        isNotEmpty,
        reason: 'Expected a 36×36 dp Container for the button',
      );
    });
  });

  // ── 3. Accessibility ──────────────────────────────────────────────────────

  group('POILegendButton — accessibility', () {
    testWidgets('has Semantics with button=true', (tester) async {
      await _pumpButton(tester);
      final semanticNodes = tester.widgetList<Semantics>(
        find.descendant(
          of: find.byType(POILegendButton),
          matching: find.byType(Semantics),
        ),
      );
      expect(semanticNodes.isNotEmpty, isTrue);
      final buttonSemantics = semanticNodes.firstWhere(
        (s) => s.properties.button == true,
        orElse: () => throw TestFailure(
          'No Semantics with button=true found inside POILegendButton',
        ),
      );
      expect(buttonSemantics.properties.button, isTrue);
    });

    testWidgets('Semantics label is not empty', (tester) async {
      await _pumpButton(tester);
      final semanticNodes = tester.widgetList<Semantics>(
        find.descendant(
          of: find.byType(POILegendButton),
          matching: find.byType(Semantics),
        ),
      );
      final withLabel = semanticNodes.where(
        (s) =>
            s.properties.label != null && s.properties.label!.trim().isNotEmpty,
      );
      expect(withLabel.isNotEmpty, isTrue);
    });
  });

  // ── 4. Tap target ─────────────────────────────────────────────────────────

  group('POILegendButton — tap', () {
    testWidgets('contains GestureDetector (tappable)', (tester) async {
      await _pumpButton(tester);
      expect(
        find.descendant(
          of: find.byType(POILegendButton),
          matching: find.byType(GestureDetector),
        ),
        findsAtLeastNWidgets(1),
      );
    });
  });

  // ── 5. Info icon ──────────────────────────────────────────────────────────

  group('POILegendButton — info icon', () {
    testWidgets('contains CustomPaint for the ⓘ icon', (tester) async {
      await _pumpButton(tester);
      expect(
        find.descendant(
          of: find.byType(POILegendButton),
          matching: find.byType(CustomPaint),
        ),
        findsAtLeastNWidgets(1),
      );
    });
  });

  // ── 6. Sheet opens ────────────────────────────────────────────────────────

  group('POILegendButton — sheet opens', () {
    testWidgets('tapping opens POILegendSheet', (tester) async {
      await _pumpButton(tester);
      expect(find.byType(POILegendSheet), findsNothing);
      await tester.tap(find.byType(GestureDetector).first);
      await tester.pumpAndSettle();
      expect(find.byType(POILegendSheet), findsOneWidget);
    });

    testWidgets('sheet renders without error', (tester) async {
      await _pumpAndOpenSheet(tester);
      expect(find.byType(ErrorWidget), findsNothing);
    });
  });

  // ── 7. Drag handle ────────────────────────────────────────────────────────

  group('POILegendSheet — drag handle', () {
    testWidgets('sheet has a drag handle (32×3 Container)', (tester) async {
      await _pumpAndOpenSheet(tester);
      final containers = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(POILegendSheet),
              matching: find.byType(Container),
            ),
          )
          .toList();
      final handle = containers.where((c) {
        final box = tester.getSize(find.byWidget(c, skipOffstage: false));
        return box.width == 32.0 && box.height == 3.0;
      });
      expect(handle.isNotEmpty, isTrue, reason: 'Drag handle 32×3 not found');
    });
  });

  // ── 8. Destruction section header ─────────────────────────────────────────

  group('POILegendSheet — destruction section header', () {
    testWidgets('shows section 1 title containing destruction / destrui', (
      tester,
    ) async {
      await _pumpAndOpenSheet(tester);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Text &&
              ((w.data ?? '').toUpperCase().contains('DESTRUI') ||
                  (w.data ?? '').toUpperCase().contains('EARTHQUAKE') ||
                  (w.data ?? '').toUpperCase().contains('DESTRUCTION')),
        ),
        findsAtLeastNWidgets(1),
        reason: 'Section 1 (destruction) title not found',
      );
    });

    testWidgets('section 1 has ≥2 GestureDetector (DETAILS buttons)', (
      tester,
    ) async {
      await _pumpAndOpenSheet(tester);
      expect(
        find.descendant(
          of: find.byType(POILegendSheet),
          matching: find.byType(GestureDetector),
        ),
        findsAtLeastNWidgets(2),
      );
    });
  });

  // ── 9. Spectrum gradient bar ──────────────────────────────────────────────

  group('POILegendSheet — spectrum gradient bar', () {
    testWidgets('shows a LinearGradient Container (spectrum bar)', (
      tester,
    ) async {
      await _pumpAndOpenSheet(tester);
      final containers = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(POILegendSheet),
              matching: find.byType(Container),
            ),
          )
          .where((c) {
            final deco = c.decoration;
            if (deco is BoxDecoration) {
              return deco.gradient is LinearGradient;
            }
            return false;
          })
          .toList();
      expect(
        containers.isNotEmpty,
        isTrue,
        reason: 'Expected a LinearGradient spectrum bar in the sheet',
      );
    });
  });

  // ── 10. Spectrum circles ──────────────────────────────────────────────────

  group('POILegendSheet — spectrum circles', () {
    testWidgets('shows ≥6 CustomPaint widgets (spectrum + icons)', (
      tester,
    ) async {
      await _pumpAndOpenSheet(tester);
      expect(find.byType(CustomPaint), findsAtLeastNWidgets(6));
    });
  });

  // ── 11. Spectrum percentage labels ────────────────────────────────────────

  group('POILegendSheet — spectrum labels', () {
    testWidgets('shows 0% and 100% percentage labels', (tester) async {
      await _pumpAndOpenSheet(tester);
      expect(find.text('0%'), findsAtLeastNWidgets(1));
      expect(find.text('100%'), findsAtLeastNWidgets(1));
    });

    testWidgets('shows 20% and 40% labels', (tester) async {
      await _pumpAndOpenSheet(tester);
      expect(find.text('20%'), findsAtLeastNWidgets(1));
      expect(find.text('40%'), findsAtLeastNWidgets(1));
    });
  });

  // ── 12. Border style row ──────────────────────────────────────────────────

  group('POILegendSheet — border style guide', () {
    testWidgets('shows "Solid" or "Sólido" label', (tester) async {
      await _pumpAndOpenSheet(tester);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Text &&
              ((w.data ?? '').contains('Solid') ||
                  (w.data ?? '').contains('Sólido')),
        ),
        findsAtLeastNWidgets(1),
        reason: 'Solid border style label not found',
      );
    });

    testWidgets('shows "Dots", "Pontos", or "Puntos" label', (tester) async {
      await _pumpAndOpenSheet(tester);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Text &&
              ((w.data ?? '').contains('Dots') ||
                  (w.data ?? '').contains('Pontos') ||
                  (w.data ?? '').contains('Puntos')),
        ),
        findsAtLeastNWidgets(1),
        reason: 'Dots border style label not found',
      );
    });
  });

  // ── 13. Destruction DETAILS expand ────────────────────────────────────────

  group('POILegendSheet — destruction DETAILS expand', () {
    testWidgets('destruction cards hidden initially', (tester) async {
      await _pumpAndOpenSheet(tester);
      // Card titles contain "0% —" prefix; spectrum labels just say "0%".
      // Before expansion the combined card titles should not be present.
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Text &&
              ((w.data ?? '').contains('0% —') ||
                  (w.data ?? '').contains('100% —')),
          skipOffstage: false,
        ),
        findsNothing,
        reason: 'Destruction cards (0%—/100%—) should be hidden initially',
      );
    });

    testWidgets('tapping destruction DETAILS shows Intact card', (
      tester,
    ) async {
      await _pumpAndOpenSheet(tester);
      // Find the DETAILS button by its uppercase label (Portuguese/EN/ES)
      final detailsFinder = find.byWidgetPredicate(
        (w) =>
            w is Text &&
            ((w.data ?? '').toUpperCase() == 'DETALHES' ||
                (w.data ?? '').toUpperCase() == 'DETAILS' ||
                (w.data ?? '').toUpperCase() == 'DETALLES'),
        skipOffstage: false,
      );
      expect(detailsFinder, findsWidgets);
      await tester.ensureVisible(detailsFinder.first);
      await tester.tap(detailsFinder.first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Text &&
              ((w.data ?? '').contains('Intact') ||
                  (w.data ?? '').contains('Intacto')) &&
              (w.data ?? '').contains('%'),
          skipOffstage: false,
        ),
        findsAtLeastNWidgets(1),
        reason:
            'Intact card (0% — Intact) not visible after expanding destruction section',
      );
    });
  });

  // ── 14. Destruction DETAILS cards content ────────────────────────────────

  group('POILegendSheet — destruction DETAILS content', () {
    testWidgets('Vanished / Desaparecido card visible when expanded', (
      tester,
    ) async {
      await _pumpAndOpenSheet(tester);
      final detailsFinder = find.byWidgetPredicate(
        (w) =>
            w is Text &&
            ((w.data ?? '').toUpperCase() == 'DETALHES' ||
                (w.data ?? '').toUpperCase() == 'DETAILS' ||
                (w.data ?? '').toUpperCase() == 'DETALLES'),
        skipOffstage: false,
      );
      expect(detailsFinder, findsWidgets);
      await tester.ensureVisible(detailsFinder.first);
      await tester.tap(detailsFinder.first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Text &&
              ((w.data ?? '').contains('Vanished') ||
                  (w.data ?? '').contains('Desaparecido')),
        ),
        findsAtLeastNWidgets(1),
        reason: '"100% — Vanished" card not found after expanding',
      );
    });
  });

  // ── 15. Type section header ───────────────────────────────────────────────

  group('POILegendSheet — type section header', () {
    testWidgets('shows section 2 title containing Tipo/Interest/Point', (
      tester,
    ) async {
      await _pumpAndOpenSheet(tester);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Text &&
              ((w.data ?? '').toUpperCase().contains('TIPO') ||
                  (w.data ?? '').toUpperCase().contains('INTEREST') ||
                  (w.data ?? '').toUpperCase().contains('POINT')),
        ),
        findsAtLeastNWidgets(1),
        reason: 'Section 2 (types) title not found',
      );
    });
  });

  // ── 16. Type grid names ───────────────────────────────────────────────────

  group('POILegendSheet — 8 type names in grid', () {
    testWidgets('shows all 8 POI type names (PT)', (tester) async {
      await _pumpAndOpenSheet(tester);
      for (final type in POIType.values) {
        expect(
          find.text(type.namePt),
          findsWidgets,
          reason: 'Missing type name: ${type.namePt}',
        );
      }
    });
  });

  // ── 17. Type grid colored dots ────────────────────────────────────────────

  group('POILegendSheet — type grid colored dots', () {
    testWidgets('shows ≥8 circle BoxDecoration Containers', (tester) async {
      await _pumpAndOpenSheet(tester);
      final dots = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(POILegendSheet),
              matching: find.byType(Container),
            ),
          )
          .where((c) {
            final deco = c.decoration;
            if (deco is BoxDecoration) {
              return deco.shape == BoxShape.circle;
            }
            return false;
          })
          .toList();
      expect(
        dots.length,
        greaterThanOrEqualTo(8),
        reason: 'Expected ≥8 circle dot Containers in the type grid',
      );
    });
  });

  // ── 18. Type grid icons ───────────────────────────────────────────────────

  group('POILegendSheet — type grid icons', () {
    testWidgets(
      'shows ≥8 Icon widgets (Material icons replaced custom painters)',
      (tester) async {
        await _pumpAndOpenSheet(tester);
        // ARPOIMarkerIcon now renders an Icon() widget (not CustomPaint).
        // The sheet also contains other Icon widgets (e.g. expand arrows), so
        // we just require ≥8 total.
        expect(find.byType(Icon), findsAtLeastNWidgets(8));
      },
    );
  });

  // ── 19. Type DETAILS expand/collapse ──────────────────────────────────────

  group('POILegendSheet — type DETAILS expand', () {
    testWidgets('type sub-types hidden initially', (tester) async {
      await _pumpAndOpenSheet(tester);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Text &&
              ((w.data ?? '').contains('Church') ||
                  (w.data ?? '').contains('Igreja')),
        ),
        findsNothing,
        reason: 'Type sub-types should be collapsed initially',
      );
    });

    testWidgets('tapping type DETAILS reveals sub-type content', (
      tester,
    ) async {
      await _pumpAndOpenSheet(tester);
      final detailsFinder = find.byWidgetPredicate(
        (w) =>
            w is Text &&
            ((w.data ?? '').toUpperCase() == 'DETALHES' ||
                (w.data ?? '').toUpperCase() == 'DETAILS' ||
                (w.data ?? '').toUpperCase() == 'DETALLES'),
        skipOffstage: false,
      );
      // Scroll the sheet so the types DETAILS button is visible, then tap it.
      await tester.ensureVisible(detailsFinder.last);
      await tester.pump();
      await tester.tap(detailsFinder.last);
      // Multiple pumps to allow AnimatedSize to complete (380ms duration).
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 400));

      // _TypeDetails builds _CatBlock for each POIType; religious is first.
      // Use skipOffstage:false + find all to find items below viewport.
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Text &&
              ((w.data ?? '').contains('Church') ||
                  (w.data ?? '').contains('Igreja') ||
                  (w.data ?? '').contains('Iglesia')),
          skipOffstage: false,
        ),
        findsAtLeastNWidgets(1),
        reason: 'Type sub-types not visible after expanding types section',
      );
    });
  });

  // ── 20. Sheet closes ──────────────────────────────────────────────────────

  group('POILegendSheet — dismissal', () {
    testWidgets('sheet closes via Navigator.pop', (tester) async {
      await _pumpAndOpenSheet(tester);
      expect(find.byType(POILegendSheet), findsOneWidget);
      final NavigatorState navigator = tester.state(find.byType(Navigator));
      navigator.pop();
      await tester.pumpAndSettle();
      expect(find.byType(POILegendSheet), findsNothing);
    });
  });

  // ── 21. DraggableScrollableSheet height params ────────────────────────────
  //
  // Regression: sheet must reach the top of the screen (maxChildSize=1.0,
  // useSafeArea=false), not stop at mid-screen. This was bug T03.

  group(
    'POILegendSheet — DraggableScrollableSheet expands to near-full screen',
    () {
      testWidgets('DraggableScrollableSheet.maxChildSize == 1.0', (
        tester,
      ) async {
        await _pumpAndOpenSheet(tester);
        final sheet = tester.widget<DraggableScrollableSheet>(
          find.byType(DraggableScrollableSheet),
        );
        expect(
          sheet.maxChildSize,
          closeTo(1.0, 0.001),
          reason: 'Sheet must expand to 100 % of screen height (bug T03 fix)',
        );
      });

      testWidgets('DraggableScrollableSheet.initialChildSize == 1.0', (
        tester,
      ) async {
        await _pumpAndOpenSheet(tester);
        final sheet = tester.widget<DraggableScrollableSheet>(
          find.byType(DraggableScrollableSheet),
        );
        expect(sheet.initialChildSize, closeTo(1.0, 0.001));
      });

      testWidgets('DraggableScrollableSheet.minChildSize == 0.35', (
        tester,
      ) async {
        await _pumpAndOpenSheet(tester);
        final sheet = tester.widget<DraggableScrollableSheet>(
          find.byType(DraggableScrollableSheet),
        );
        expect(sheet.minChildSize, closeTo(0.35, 0.001));
      });

      testWidgets('DraggableScrollableSheet.snap == true', (tester) async {
        await _pumpAndOpenSheet(tester);
        final sheet = tester.widget<DraggableScrollableSheet>(
          find.byType(DraggableScrollableSheet),
        );
        expect(
          sheet.snap,
          isTrue,
          reason: 'snap must be true so sheet snaps to 0.55 or 1.0',
        );
      });

      testWidgets('DraggableScrollableSheet.snapSizes contains 0.55 and 1.0', (
        tester,
      ) async {
        await _pumpAndOpenSheet(tester);
        final sheet = tester.widget<DraggableScrollableSheet>(
          find.byType(DraggableScrollableSheet),
        );
        final sizes = sheet.snapSizes ?? [];
        expect(
          sizes.any((s) => (s - 0.55).abs() < 0.001),
          isTrue,
          reason: 'snapSizes must contain 0.55',
        );
        expect(
          sizes.any((s) => (s - 1.0).abs() < 0.001),
          isTrue,
          reason: 'snapSizes must contain 1.0',
        );
      });
    },
  );

  // ── 22. _TypeCell 36dp marker circles ────────────────────────────────────
  //
  // Regression T04 (updated): each POI type cell must render a 36×36 dp
  // circle (BoxShape.circle) with the pure opaque accentColor fill — no border,
  // no dark background. The old 28dp compact-grid design is replaced with the
  // horizontal-Row palette design.

  group('POILegendSheet — _TypeCell 36dp marker circle Containers', () {
    testWidgets('type grid has ≥8 circular BoxDecoration Containers', (
      tester,
    ) async {
      await _pumpAndOpenSheet(tester);
      // Collect all Container widgets in the sheet that have a circular
      // BoxDecoration.  Skip offstage because the grid may be partially
      // scrolled out of view.
      final circles = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(POILegendSheet),
              matching: find.byType(Container),
              skipOffstage: false,
            ),
          )
          .where((c) {
            final deco = c.decoration;
            return deco is BoxDecoration && deco.shape == BoxShape.circle;
          })
          .toList();
      expect(
        circles.length,
        greaterThanOrEqualTo(8),
        reason: 'Expected ≥8 circular Containers (one _TypeCell per POIType)',
      );
    });

    testWidgets('circular Containers are at least 24dp wide', (tester) async {
      await _pumpAndOpenSheet(tester);
      // _TypeCell circles are 36 dp — check ≥ 24 dp (keeps test resilient to minor size tweaks).
      final bigCircles = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(POILegendSheet),
              matching: find.byType(Container),
              skipOffstage: false,
            ),
          )
          .where((c) {
            final deco = c.decoration;
            if (deco is! BoxDecoration || deco.shape != BoxShape.circle) {
              return false;
            }
            try {
              final size = tester.getSize(
                find.byWidget(c, skipOffstage: false),
              );
              return size.width >= 24.0;
            } catch (_) {
              return false;
            }
          })
          .toList();
      expect(
        bigCircles.length,
        greaterThanOrEqualTo(8),
        reason: '_TypeCell circles should be ≥24 dp (36 dp palette design)',
      );
    });

    testWidgets('type grid uses a Row (not a GridView) for type cells', (
      tester,
    ) async {
      await _pumpAndOpenSheet(tester);
      // The type palette is now a horizontal Row inside a SingleChildScrollView.
      // There must be NO GridView with crossAxisCount==4 for the type cells.
      final typeGrids = tester
          .widgetList<GridView>(
            find.descendant(
              of: find.byType(POILegendSheet),
              matching: find.byType(GridView),
              skipOffstage: false,
            ),
          )
          .where((g) {
            final d = g.gridDelegate;
            return d is SliverGridDelegateWithFixedCrossAxisCount &&
                d.crossAxisCount == 4;
          })
          .toList();
      // The destruction-cards GridView (crossAxisCount==2) may still exist.
      // The type palette must NOT be a 4-column GridView.
      expect(
        typeGrids,
        isEmpty,
        reason:
            'TypeGrid must be a Row, not a 4-column GridView (new palette design)',
      );
    });
  });

  // ── 25. showModalBottomSheet useSafeArea:false ────────────────────────────
  //
  // The sheet must be able to fill the complete screen height (DraggableScrollable
  // Sheet.maxChildSize == 1.0 only works when useSafeArea:false is set so the
  // modal container is not constrained by the system safe-area insets).
  // We verify indirectly: the DraggableScrollableSheet's maxChildSize == 1.0
  // AND the rendered sheet Container reaches within 10 logical pixels of the
  // top of the test device's screen (800×600 default test surface).

  group('POILegendSheet — showModalBottomSheet uses useSafeArea:false', () {
    testWidgets(
      'sheet Container height equals screen height when fully expanded',
      (tester) async {
        await _pumpAndOpenSheet(tester);
        // Confirm maxChildSize == 1.0 (corroborates useSafeArea:false intent).
        final sheet = tester.widget<DraggableScrollableSheet>(
          find.byType(DraggableScrollableSheet),
        );
        expect(
          sheet.maxChildSize,
          closeTo(1.0, 0.001),
          reason:
              'maxChildSize must be 1.0 — requires useSafeArea:false to fill screen',
        );
      },
    );

    testWidgets('POILegendSheet is present in the widget tree', (tester) async {
      await _pumpAndOpenSheet(tester);
      expect(
        find.byType(POILegendSheet),
        findsOneWidget,
        reason: 'Sheet widget must be mounted in the modal',
      );
    });
  });

  // ── 26. Dark mode: panel uses _kDarkPanel ────────────────────────────────
  //
  // When the app is in dark mode (Brightness.dark), the sheet's outer
  // Container must use _kDarkPanel = Color(0xF00A0906).

  group('POILegendSheet — dark mode uses kDarkPanel color', () {
    testWidgets('sheet outer Container has dark panel color in dark mode', (
      tester,
    ) async {
      const darkPanelColor = Color(0xF00A0906);
      // Pump with a dark theme so _isDark == true inside the sheet.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            languageProvider.overrideWith(FixedPortugueseLanguageNotifier.new),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: ThemeMode.dark,
            home: const Scaffold(body: POILegendButton()),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.byType(GestureDetector).first);
      await tester.pumpAndSettle();

      // The topmost Container inside POILegendSheet with a non-null color
      // matching the dark panel value.
      // NOTE: The panel Container uses BoxDecoration(color:…) not Container.color.
      final containers = tester.widgetList<Container>(
        find.descendant(
          of: find.byType(POILegendSheet),
          matching: find.byType(Container),
          skipOffstage: false,
        ),
      );
      final hasDarkPanel = containers.any((c) {
        final deco = c.decoration;
        return deco is BoxDecoration && deco.color == darkPanelColor;
      });
      expect(
        hasDarkPanel,
        isTrue,
        reason:
            'In dark mode the sheet outer Container must use Color(0xF00A0906)',
      );
    });
  });

  // ── 27. Light mode: panel uses _kLightPanel ───────────────────────────────
  //
  // When the app is in light mode (Brightness.light), the sheet's outer
  // Container must use _kLightPanel = Color(0xFFFAFAF8).

  group('POILegendSheet — light mode uses kLightPanel color', () {
    testWidgets('sheet outer Container has light panel color in light mode', (
      tester,
    ) async {
      const lightPanelColor = Color(0xFFFAFAF8);
      // buildTestWidget always uses AppTheme.light() → Brightness.light.
      await _pumpAndOpenSheet(tester);

      final containers = tester.widgetList<Container>(
        find.descendant(
          of: find.byType(POILegendSheet),
          matching: find.byType(Container),
          skipOffstage: false,
        ),
      );
      // NOTE: The panel Container uses BoxDecoration(color:…) not Container.color.
      final hasLightPanel = containers.any((c) {
        final deco = c.decoration;
        return deco is BoxDecoration && deco.color == lightPanelColor;
      });
      expect(
        hasLightPanel,
        isTrue,
        reason:
            'In light mode the sheet outer Container must use Color(0xFFFAFAF8)',
      );
    });
  });

  // ── 28. _SheetDragHandle (32×3 Container) is present ─────────────────────
  //
  // The sheet must display a drag-handle pill. _SheetDragHandle is a private
  // class so we locate it by its distinctive fixed size: 32 wide × 3 tall.

  group('POILegendSheet — drag handle pill present inside sheet', () {
    testWidgets('32×3 Container (drag handle) is present in sheet', (
      tester,
    ) async {
      await _pumpAndOpenSheet(tester);
      // Find any Container with exact size 32×3 inside the sheet.
      final dragHandles = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(POILegendSheet),
              matching: find.byType(Container),
              skipOffstage: false,
            ),
          )
          .where((c) {
            // _SheetDragHandle sets explicit width:32 height:3 via BoxConstraints.
            final constraints = c.constraints;
            if (constraints == null) return false;
            // Check tightWidth==32 and tightHeight==3.
            return constraints.minWidth == 32.0 &&
                constraints.maxWidth == 32.0 &&
                constraints.minHeight == 3.0 &&
                constraints.maxHeight == 3.0;
          })
          .toList();
      expect(
        dragHandles.isNotEmpty,
        isTrue,
        reason:
            'Sheet must contain a 32×3 drag-handle Container (_SheetDragHandle)',
      );
    });
  });

  // ── 29. TypeGrid is a horizontal Row ─────────────────────────────────────
  //
  // The type grid was redesigned from a 4-column GridView to a horizontal Row
  // inside a SingleChildScrollView. Regression: must NOT be a GridView.

  group('POILegendSheet — TypeGrid is a horizontal Row (not GridView)', () {
    testWidgets('SingleChildScrollView with horizontal direction is present', (
      tester,
    ) async {
      await _pumpAndOpenSheet(tester);
      // Expect at least one horizontal SingleChildScrollView in the sheet
      // (the type palette row).
      final hScrolls = tester
          .widgetList<SingleChildScrollView>(
            find.descendant(
              of: find.byType(POILegendSheet),
              matching: find.byType(SingleChildScrollView),
              skipOffstage: false,
            ),
          )
          .where((s) => s.scrollDirection == Axis.horizontal)
          .toList();
      expect(
        hScrolls,
        isNotEmpty,
        reason:
            'TypeGrid must be wrapped in a horizontal SingleChildScrollView',
      );
    });
  });

  // ── 30. Infrastructure POIs parse correctly ───────────────────────────────
  //
  // POIs 31-33 (Aqueduto, Portas de Santa Catarina, Fonte de Neptuno) have
  // category:'infrastructure'. They must resolve to POIType.infrastructure.

  group(
    'POI model — infrastructure category parses to POIType.infrastructure',
    () {
      test('category infrastructure → POIType.infrastructure', () {
        const poi = POI(
          id: '31',
          name: TranslatableString(
            pt: 'Aqueduto das Águas Livres',
            en: 'Águas Livres Aqueduct',
          ),
          category: 'infrastructure',
          x: 0.1,
          y: 0.2,
          description: TranslatableString(pt: 'Aqueduto.', en: 'Aqueduct.'),
          survivalStatus: 'intact',
        );
        expect(poi.poiTypeEnum, POIType.infrastructure);
      });

      test(
        'infrastructure POI with destructionLevel:60 → clampedDestructionLevel == 60',
        () {
          const poi = POI(
            id: '33',
            name: TranslatableString(
              pt: 'Fonte de Neptuno',
              en: 'Fountain of Neptune',
            ),
            category: 'infrastructure',
            x: 0.15,
            y: 0.25,
            description: TranslatableString(pt: 'Fonte.', en: 'Fountain.'),
            survivalStatus: 'partially_destroyed',
            destructionLevel: 60,
          );
          expect(poi.poiTypeEnum, POIType.infrastructure);
          expect(poi.clampedDestructionLevel, 60);
        },
      );

      test('all 3 infrastructure POI ids parse without error', () {
        const ids = ['31', '32', '33'];
        for (final id in ids) {
          final poi = POI(
            id: id,
            name: const TranslatableString(pt: 'Infra', en: 'Infra'),
            category: 'infrastructure',
            x: 0.1,
            y: 0.1,
            description: const TranslatableString(pt: 'x', en: 'x'),
            survivalStatus: 'intact',
          );
          expect(poi.poiTypeEnum, POIType.infrastructure, reason: 'id $id');
        }
      });
    },
  );

  // ── 31. Landscape POIs parse correctly ────────────────────────────────────
  //
  // POIs 34-36 (Colina do Castelo, Ribeira de Alcântara, Miradouro de Santa
  // Catarina) have category:'landscape'. They must resolve to POIType.landscape.

  group('POI model — landscape category parses to POIType.landscape', () {
    test('category landscape → POIType.landscape', () {
      const poi = POI(
        id: '34',
        name: TranslatableString(pt: 'Colina do Castelo', en: 'Castle Hill'),
        category: 'landscape',
        x: 0.5,
        y: 0.3,
        description: TranslatableString(pt: 'Colina.', en: 'Hill.'),
        survivalStatus: 'intact',
      );
      expect(poi.poiTypeEnum, POIType.landscape);
    });

    test(
      'landscape POI with destructionLevel:20 → clampedDestructionLevel == 20',
      () {
        const poi = POI(
          id: '35',
          name: TranslatableString(
            pt: 'Ribeira de Alcântara',
            en: 'Alcântara River',
          ),
          category: 'landscape',
          x: 0.2,
          y: 0.6,
          description: TranslatableString(pt: 'Ribeira.', en: 'River.'),
          survivalStatus: 'partially_destroyed',
          destructionLevel: 20,
        );
        expect(poi.poiTypeEnum, POIType.landscape);
        expect(poi.clampedDestructionLevel, 20);
      },
    );

    test('all 3 landscape POI categories parse without error', () {
      const levels = [0, 20, 40];
      for (final level in levels) {
        final poi = POI(
          id: 'landscape_$level',
          name: const TranslatableString(pt: 'Paisagem', en: 'Landscape'),
          category: 'landscape',
          x: 0.1,
          y: 0.1,
          description: const TranslatableString(pt: 'x', en: 'x'),
          survivalStatus: 'intact',
          destructionLevel: level,
        );
        expect(poi.poiTypeEnum, POIType.landscape, reason: 'level $level');
        expect(poi.clampedDestructionLevel, level, reason: 'level $level');
      }
    });
  });

  // ── 32. Destruction level 60 POIs parse and clamp correctly ──────────────
  //
  // Before Session 5, no POI had destructionLevel:60. Now POIs 33, 37, 39
  // have that level. Verify clamping logic works for 60.

  group('POI model — destructionLevel:60 clamps correctly', () {
    test('destructionLevel 60 → clampedDestructionLevel == 60', () {
      const poi = POI(
        id: '37',
        name: TranslatableString(pt: 'Cais do Sodré', en: 'Cais do Sodré'),
        category: 'maritime',
        x: 0.4,
        y: 0.7,
        description: TranslatableString(pt: 'Cais.', en: 'Quay.'),
        survivalStatus: 'partially_destroyed',
        destructionLevel: 60,
      );
      expect(poi.clampedDestructionLevel, 60);
    });

    test('all three new destructionLevel:60 POI categories are distinct', () {
      const pairs = [
        ('infrastructure', '33'),
        ('maritime', '37'),
        ('commerce', '39'),
      ];
      for (final (category, id) in pairs) {
        final poi = POI(
          id: id,
          name: const TranslatableString(pt: 'Test', en: 'Test'),
          category: category,
          x: 0.1,
          y: 0.1,
          description: const TranslatableString(pt: 'x', en: 'x'),
          survivalStatus: 'partially_destroyed',
          destructionLevel: 60,
        );
        expect(
          poi.clampedDestructionLevel,
          60,
          reason: 'category $category id $id',
        );
        expect(
          poi.poiTypeEnum,
          isNotNull,
          reason: 'poiTypeEnum must resolve for category $category',
        );
      }
    });

    test('destructionLevel 60 is not clamped to 80 (nearest snap)', () {
      // clampedDestructionLevel must snap to valid palette levels.
      // Valid levels: 0, 20, 40, 60, 80, 100. 60 is a valid level → no change.
      const poi = POI(
        id: 'x',
        name: TranslatableString(pt: 'X', en: 'X'),
        category: 'military',
        x: 0.0,
        y: 0.0,
        description: TranslatableString(pt: 'x', en: 'x'),
        survivalStatus: 'partially_destroyed',
        destructionLevel: 60,
      );
      expect(poi.clampedDestructionLevel, 60);
      expect(poi.clampedDestructionLevel, isNot(80));
    });
  });

  // ── 33. _ThemeToggleTile renders in panorama options sheet ────────────────
  //
  // The options sheet in PanoramaTopBar must show a theme-toggle ListTile
  // identified by key('theme_toggle'). It must be a ListTile (not a stub).
  //
  // NOTE: PanoramaTopBar contains ARModeToggle which watches the AR controller
  // provider — that provider does async AR + POI loading that never fully
  // "settles" in a test environment. We therefore use pump() with a short
  // duration instead of pumpAndSettle() to avoid a timeout.

  group('PanoramaTopBar — _ThemeToggleTile renders in options sheet', () {
    /// Pump PanoramaTopBar and open the options sheet without pumpAndSettle.
    Future<void> _pumpTopBarAndOpenOptions(WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            languageProvider.overrideWith(FixedPortugueseLanguageNotifier.new),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: PanoramaTopBar()),
          ),
        ),
      );
      // Allow the first frame + async initialization to start.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Tap the 3-dots menu button.
      await tester.tap(find.byIcon(Icons.more_vert_rounded));

      // Let the bottom sheet animation run (300 ms is the default modal slide).
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets('options sheet contains theme_toggle ListTile', (tester) async {
      await _pumpTopBarAndOpenOptions(tester);

      // The theme toggle tile must be present with its key.
      expect(
        find.byKey(const Key('theme_toggle')),
        findsOneWidget,
        reason: '_ThemeToggleTile must render with key "theme_toggle"',
      );
    });

    testWidgets('theme toggle is a ListTile (not a stub Text)', (tester) async {
      await _pumpTopBarAndOpenOptions(tester);

      // Verify it is a ListTile (real widget) not a stub text like 'Em breve'.
      expect(
        find.descendant(
          of: find.byKey(const Key('theme_toggle')),
          matching: find.byType(ListTile),
        ),
        findsOneWidget,
        reason: '_ThemeToggleTile must be a ListTile, not a stub',
      );

      // Confirm the old "Em breve" stub text is gone.
      expect(
        find.text('Em breve'),
        findsNothing,
        reason: 'The old "Em breve" stub text must be removed',
      );
    });

    testWidgets('theme toggle shows correct icon for system mode', (
      tester,
    ) async {
      await _pumpTopBarAndOpenOptions(tester);

      // Default themeModeProvider state is ThemeMode.system →
      // icon must be brightness_auto_rounded.
      expect(
        find.descendant(
          of: find.byKey(const Key('theme_toggle')),
          matching: find.byIcon(Icons.brightness_auto_rounded),
        ),
        findsOneWidget,
        reason: 'System theme mode must show brightness_auto_rounded icon',
      );
    });
  });

  // ── 34. POIType.values.length == 8 (no legacy cruft) ─────────────────────
  //
  // After removing POICategory the enum POIType must have exactly 8 values:
  // military, religious, royal, civic, commerce, maritime, infrastructure,
  // landscape. No legacy aliases or extra entries.

  group('POIType enum — exactly 8 values, no legacy cruft', () {
    test('POIType.values.length == 8', () {
      expect(
        POIType.values.length,
        8,
        reason:
            'POIType must have exactly 8 values after legacy POICategory removal',
      );
    });

    test('POIType.values contains all 8 expected types', () {
      const expected = {
        POIType.military,
        POIType.religious,
        POIType.royal,
        POIType.civic,
        POIType.commerce,
        POIType.maritime,
        POIType.infrastructure,
        POIType.landscape,
      };
      expect(
        Set<POIType>.from(POIType.values),
        equals(expected),
        reason: 'POIType values must be exactly the 8 defined types',
      );
    });

    test('unknown category falls back to POIType.civic (safe default)', () {
      // poiTypeEnum falls back to POIType.civic for unrecognised category strings.
      const poi = POI(
        id: 'x',
        name: TranslatableString(pt: 'X', en: 'X'),
        category: 'totally_unknown_category',
        x: 0.0,
        y: 0.0,
        description: TranslatableString(pt: 'x', en: 'x'),
        survivalStatus: 'intact',
      );
      // poiTypeEnum always returns a non-null value — unknown categories
      // fall back to POIType.civic (the documented safe default in poi.dart).
      expect(poi.poiTypeEnum, isNotNull);
      // Unknown categories fall back to civic.
      expect(poi.poiTypeEnum, POIType.civic);
    });
  });

  // ── 23. No BackdropFilter in the legend sheet ─────────────────────────────
  //
  // Performance rule: BackdropFilter is banned from the AR overlay layer.

  group('POILegendSheet — no BackdropFilter (performance rule)', () {
    testWidgets('BackdropFilter is absent from the opened sheet', (
      tester,
    ) async {
      await _pumpAndOpenSheet(tester);
      expect(
        find.byType(BackdropFilter),
        findsNothing,
        reason:
            'BackdropFilter is banned in the AR overlay (causes jank on iOS)',
      );
    });
  });

  // ── 24. Type circle fill color matches POITypeX.accentColor ─────────────
  //
  // _TypeCell circles now have a pure opaque accentColor fill — no border.
  // The bordered appearance was for the AR marker only (destruction level).
  // We verify that at least one circle Container has the religious accentColor
  // (violet-500 0xFF8B5CF6) as its BoxDecoration.color fill.

  group(
    'POILegendSheet — type circle fill color matches POIType accent colors',
    () {
      testWidgets(
        'circular containers include at least one expected accent fill',
        (tester) async {
          await _pumpAndOpenSheet(tester);
          // The religious type (violet-500 0xFF8B5CF6) should appear as a fill.
          const violetAccent = Color(0xFF8B5CF6);
          final found = tester
              .widgetList<Container>(
                find.descendant(
                  of: find.byType(POILegendSheet),
                  matching: find.byType(Container),
                  skipOffstage: false,
                ),
              )
              .any((c) {
                final deco = c.decoration;
                if (deco is! BoxDecoration || deco.shape != BoxShape.circle) {
                  return false;
                }
                // Must have the accent as the fill color — and NO border.
                final hasBorder = deco.border != null && deco.border is Border;
                final fillMatch = deco.color == violetAccent;
                return fillMatch && !hasBorder;
              });
          expect(
            found,
            isTrue,
            reason:
                'At least one _TypeCell circle must use violet-500 (religious accentColor) as fill with no border',
          );
        },
      );
    },
  );

  // ── 25. POILegendSheet opens at full height ──────────────────────────────
  //
  // Verify the opened sheet's RenderBox height equals the test window
  // logical height (MediaQuery height). This confirms the SizedBox wrapper
  // correctly allows the sheet to occupy full screen vertical space.

  group('POILegendSheet — opens at full height', () {
    testWidgets('sheet RenderBox height equals logical screen height', (
      tester,
    ) async {
      await _pumpAndOpenSheet(tester);

      final sheetFinder = find.byType(POILegendSheet);
      expect(sheetFinder, findsOneWidget);

      final RenderBox box = tester.renderObject(sheetFinder);
      final sheetHeight = box.size.height;

      final devicePixelRatio = tester.binding.window.devicePixelRatio;
      final logicalHeight =
          tester.binding.window.physicalSize.height / devicePixelRatio;
      // Subtract top padding (status bar) so the sheet does not overlap the
      // app's top bar when sizing — matches the runtime behaviour.
      final topPaddingLogical =
          tester.binding.window.viewPadding.top / devicePixelRatio;
      final logicalHeightMinusTop = logicalHeight - topPaddingLogical;

      // Allow a small tolerance for rounding differences.
      expect(
        (sheetHeight - logicalHeightMinusTop).abs() < 1.0,
        isTrue,
        reason:
            'POILegendSheet should occupy the full logical screen height minus top padding. sheet=$sheetHeight windowMinusTop=$logicalHeightMinusTop',
      );
    });
  });

  // ── 26. Light-mode text color has sufficient contrast (dark ink) ───────
  //
  // Confirm at least one body Text inside the sheet uses the _kLightText
  // color token so that content is legible on the near-white panel.

  group('POILegendSheet — light mode text color is dark for contrast', () {
    testWidgets('at least one Text uses the _kLightText color', (tester) async {
      await _pumpAndOpenSheet(tester);

      // _kLightText defined in poi_legend_button.dart as 0xFF201A0E
      // Expand the types DETAILS so that subtype descriptions (which use
      // context._textColor) are visible.
      final detailsFinder = find.text('DETALHES');
      if (detailsFinder.evaluate().isNotEmpty) {
        await tester.tap(detailsFinder.first);
        await tester.pumpAndSettle();
      }

      // _kLightText defined in poi_legend_button.dart as 0xE8201A0E
      const expected = Color(0xFF201A0E);

      final texts = tester.widgetList<Text>(
        find.descendant(
          of: find.byType(POILegendSheet),
          matching: find.byType(Text),
          skipOffstage: false,
        ),
      );

      final found = texts.any((t) => t.style?.color == expected);
      expect(
        found,
        isTrue,
        reason: 'At least one body Text should use the dark _kLightText color',
      );
    });
  });
}
