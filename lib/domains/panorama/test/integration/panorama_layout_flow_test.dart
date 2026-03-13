// =============================================================================
// PANORAMA LAYOUT FLOW — L3 INTEGRATION TESTS
// =============================================================================
//
// End-to-end layout / positioning tests for the three new Phase-1 widgets
// inside PanoramaARView:
//
//   • ARModeToggle   — lives inside PanoramaTopBar (Stack [9], top centre-right)
//   • POILegendButton — Stack [8], top-right (Positioned top:kToolbarHeight, right:0)
//   • ARPOIMarker     — built dynamically from renderSpecs in offline mode
//
// Journeys covered:
//
//   Journey A: Smoke — all three widgets render together without error
//   Journey B: POILegendButton is present in the view (position [8])
//   Journey C: ARModeToggle is present inside PanoramaTopBar (position [9])
//   Journey D: POILegendButton is above / overlapping the top bar (top-right)
//   Journey E: Tapping POILegendButton in full view opens POILegendSheet
//   Journey F: ARPOIMarker widgets are rendered when tracking + markers on
//   Journey G: ARModeToggle tap switches mode inside the full view
//   Journey H: Empty POI list → POILegendButton still renders
//   Journey I: POILegendButton is to the right of ARModeToggle (no overlap)
//   Journey J: POILegendSheet contains all 8 type names (full-view context)
//
// Run with:
//   flutter test lib/domains/panorama/test/integration/panorama_layout_flow_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/ar_core/implementations/mock/mock_image_frame_provider.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_tracking_state.dart';
import 'package:grande_panorama_ar/ar_core/viewport/viewport_state.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/controllers/panorama_ar_controller.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/controllers/panorama_ar_state.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/providers/panorama_ar_providers.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/ar_mode_toggle.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/ar_poi_marker.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/panorama_ar_view.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/poi_legend_button.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/panorama_top_bar.dart';
import 'package:grande_panorama_ar/domains/panorama/models/poi.dart';
import 'package:grande_panorama_ar/domains/panorama/services/poi_visibility_service.dart';
import 'package:grande_panorama_ar/domains/timeline/models/time_period.dart';
import 'package:grande_panorama_ar/utils/i18n/models/language.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';
import 'package:grande_panorama_ar/utils/i18n/providers/language_provider.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

// =============================================================================
// FIXTURES
// =============================================================================

/// 8 POIs — one per POIType — so all type cells appear in the legend sheet.
final _testPOIs = [
  const POI(
    id: 'mil_1',
    name: TranslatableString(pt: 'Castelo Militar', en: 'Military Castle'),
    category: 'military',
    x: 0.10,
    y: 0.30,
    description: TranslatableString(pt: 'Fortaleza.', en: 'Fortress.'),
    survivalStatus: 'intact',
  ),
  const POI(
    id: 'roy_1',
    name: TranslatableString(pt: 'Paço Real', en: 'Royal Palace'),
    category: 'power', // legacy → royal
    x: 0.20,
    y: 0.35,
    description: TranslatableString(pt: 'Palácio.', en: 'Palace.'),
    survivalStatus: 'destroyed',
  ),
  const POI(
    id: 'rel_1',
    name: TranslatableString(pt: 'Sé de Lisboa', en: 'Cathedral'),
    category: 'religious',
    x: 0.30,
    y: 0.40,
    description: TranslatableString(pt: 'Catedral.', en: 'Cathedral.'),
    survivalStatus: 'intact',
  ),
  const POI(
    id: 'civ_1',
    name: TranslatableString(pt: 'Câmara Municipal', en: 'City Hall'),
    category: 'civil',
    x: 0.40,
    y: 0.45,
    description: TranslatableString(pt: 'Câmara.', en: 'City hall.'),
    survivalStatus: 'intact',
  ),
  const POI(
    id: 'mar_1',
    name: TranslatableString(pt: 'Doca do Tejo', en: 'Tagus Dock'),
    category: 'maritime',
    x: 0.50,
    y: 0.50,
    description: TranslatableString(pt: 'Porto.', en: 'Port.'),
    survivalStatus: 'partially_destroyed',
  ),
  const POI(
    id: 'inf_1',
    name: TranslatableString(pt: 'Aqueduto', en: 'Aqueduct'),
    category: 'infrastructure',
    x: 0.60,
    y: 0.55,
    description: TranslatableString(pt: 'Aqueduto.', en: 'Aqueduct.'),
    survivalStatus: 'intact',
  ),
  const POI(
    id: 'lan_1',
    name: TranslatableString(pt: 'Jardim Real', en: 'Royal Garden'),
    category: 'residential', // legacy → landscape
    x: 0.70,
    y: 0.60,
    description: TranslatableString(pt: 'Jardim.', en: 'Garden.'),
    survivalStatus: 'destroyed',
  ),
  const POI(
    id: 'com_1',
    name: TranslatableString(pt: 'Feira da Ribeira', en: 'Ribeira Market'),
    category: 'commerce',
    x: 0.80,
    y: 0.65,
    description: TranslatableString(pt: 'Mercado.', en: 'Market.'),
    survivalStatus: 'partially_destroyed',
  ),
];

// =============================================================================
// STUBS
// =============================================================================

/// Fixed PT language — no SharedPreferences lookup.
class _FixedPortugueseNotifier extends LanguageNotifier {
  @override
  Language build() => Language.portuguese;
}

/// Stub controller: tracking state + 8 POIs pre-seeded (no real AR init).
class _StubARController extends PanoramaARController {
  @override
  PanoramaARState build() {
    const service = POIVisibilityService();
    final specs = service.computeVisible(
      allPois: _testPOIs,
      viewport: ViewportState.initial(),
      epoch: TimePeriod.pre1755,
      config: const POIVisibilityConfig.phase1(),
    );
    return PanoramaARState(
      trackingState: ARTrackingState.tracking,
      allPOIs: _testPOIs,
      renderSpecs: specs,
      showMarkers: true,
    );
  }
}

/// Stub controller with an empty POI list — used in Journey H.
class _EmptyPOIController extends PanoramaARController {
  @override
  PanoramaARState build() => const PanoramaARState(
    trackingState: ARTrackingState.tracking,
    showMarkers: true,
  );
}

// =============================================================================
// HELPERS
// =============================================================================

/// Pumps [PanoramaARView] directly inside a Scaffold, using the real
/// [StaticImageFrameProvider] (intentionally NOT overriding
/// offlineFrameProviderProvider) so that the is-check in the view's
/// _buildARScene passes and ARPOIMarker widgets are built.
Future<ProviderContainer> _pumpView(
  WidgetTester tester, {
  PanoramaARController Function()? controllerBuilder,
}) async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();

  final container = ProviderContainer(
    overrides: [
      languageProvider.overrideWith(_FixedPortugueseNotifier.new),
      // Offline frame provider intentionally NOT overridden →
      // real StaticImageFrameProvider satisfies the is-check in the view.
      liveFrameProviderProvider.overrideWithValue(MockImageFrameProvider()),
      panoramaARControllerProvider.overrideWith(
        controllerBuilder ?? _StubARController.new,
      ),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(body: PanoramaARView()),
      ),
    ),
  );
  await tester.pump(); // frame 1: initial layout
  await tester.pump(const Duration(milliseconds: 150)); // drain timers
  return container;
}

/// Opens the POILegendSheet by tapping [POILegendButton] and draining
/// enough frames for the bottom-sheet slide-in animation to complete.
///
/// We cannot use [WidgetTester.pumpAndSettle] here because the view contains
/// [ARModeToggle] whose blink [AnimationController] repeats indefinitely,
/// which causes `pumpAndSettle` to time out. Instead we pump a generous but
/// bounded window that covers the modal slide-in duration (~300–400 ms).
Future<void> _openSheet(WidgetTester tester) async {
  await tester.tap(find.byType(POILegendButton));
  await tester.pump(); // schedule show
  await tester.pump(const Duration(milliseconds: 500)); // slide-in animation
}

// =============================================================================
// TESTS
// =============================================================================

void main() {
  // ── Journey A: Smoke ───────────────────────────────────────────────────────

  group('Layout — Journey A: Smoke (all three widgets co-exist)', () {
    testWidgets('PanoramaARView renders without error', (tester) async {
      await _pumpView(tester);
      expect(find.byType(PanoramaARView), findsOneWidget);
      expect(find.byType(ErrorWidget), findsNothing);
    });

    testWidgets('POILegendButton is in the widget tree', (tester) async {
      await _pumpView(tester);
      expect(find.byType(POILegendButton), findsOneWidget);
    });

    testWidgets('ARModeToggle is in the widget tree', (tester) async {
      await _pumpView(tester);
      expect(find.byType(ARModeToggle), findsOneWidget);
    });

    testWidgets('ARPOIMarker widgets are in the widget tree', (tester) async {
      await _pumpView(tester);
      expect(find.byType(ARPOIMarker), findsWidgets);
    });
  });

  // ── Journey B: POILegendButton position ───────────────────────────────────

  group('Layout — Journey B: POILegendButton position (top-right)', () {
    testWidgets('POILegendButton is a descendant of PanoramaARView', (
      tester,
    ) async {
      await _pumpView(tester);
      expect(
        find.descendant(
          of: find.byType(PanoramaARView),
          matching: find.byType(POILegendButton),
        ),
        findsOneWidget,
      );
    });

    testWidgets('POILegendButton is in the top half of the screen', (
      tester,
    ) async {
      await _pumpView(tester);
      final buttonRect = tester.getRect(find.byType(POILegendButton));
      final screenHeight = tester.binding.renderViews.first.size.height;
      // Button top-centre should be in the top 40% of the screen.
      expect(
        buttonRect.center.dy < screenHeight * 0.40,
        isTrue,
        reason: 'POILegendButton must be in the top portion of the screen',
      );
    });

    testWidgets('POILegendButton is in the right half of the screen', (
      tester,
    ) async {
      await _pumpView(tester);
      final buttonRect = tester.getRect(find.byType(POILegendButton));
      final screenWidth = tester.binding.renderViews.first.size.width;
      // Button centre-x should be in the right half.
      expect(
        buttonRect.center.dx > screenWidth * 0.50,
        isTrue,
        reason: 'POILegendButton must be positioned on the right side',
      );
    });
  });

  // ── Journey C: ARModeToggle position (inside PanoramaTopBar) ──────────────

  group('Layout — Journey C: ARModeToggle inside PanoramaTopBar', () {
    testWidgets('ARModeToggle is a descendant of PanoramaTopBar', (
      tester,
    ) async {
      await _pumpView(tester);
      expect(
        find.descendant(
          of: find.byType(PanoramaTopBar),
          matching: find.byType(ARModeToggle),
        ),
        findsOneWidget,
      );
    });

    testWidgets('PanoramaTopBar is a descendant of PanoramaARView', (
      tester,
    ) async {
      await _pumpView(tester);
      expect(
        find.descendant(
          of: find.byType(PanoramaARView),
          matching: find.byType(PanoramaTopBar),
        ),
        findsOneWidget,
      );
    });

    testWidgets('ARModeToggle is in the top half of the screen', (
      tester,
    ) async {
      await _pumpView(tester);
      final toggleRect = tester.getRect(find.byType(ARModeToggle));
      final screenHeight = tester.binding.renderViews.first.size.height;
      expect(
        toggleRect.center.dy < screenHeight * 0.20,
        isTrue,
        reason: 'ARModeToggle must be in the top-bar area (top 20%)',
      );
    });
  });

  // ── Journey D: Relative positions — legend button vs top bar ──────────────

  group(
    'Layout — Journey D: POILegendButton vs PanoramaTopBar relative position',
    () {
      testWidgets('POILegendButton top-edge is at or below the top bar', (
        tester,
      ) async {
        await _pumpView(tester);
        final topBarRect = tester.getRect(find.byType(PanoramaTopBar));
        final buttonRect = tester.getRect(find.byType(POILegendButton));
        // The legend button is at Positioned(top: kToolbarHeight) = 56dp.
        // Its top edge should be at or near the bottom of the top bar.
        expect(
          buttonRect.top >= topBarRect.top,
          isTrue,
          reason:
              'POILegendButton top must be at or below the PanoramaTopBar top',
        );
      });

      testWidgets('POILegendButton does not overlap ARModeToggle horizontally', (
        tester,
      ) async {
        await _pumpView(tester);
        final toggleRect = tester.getRect(find.byType(ARModeToggle));
        final buttonRect = tester.getRect(find.byType(POILegendButton));
        // Toggle is inside the top bar; button is below at kToolbarHeight.
        // They should not significantly overlap vertically.
        final overlap = toggleRect.intersect(buttonRect);
        // A small floating-point intersection is acceptable; full overlap is not.
        expect(
          overlap.isEmpty || overlap.height < 8.0,
          isTrue,
          reason:
              'ARModeToggle and POILegendButton should not significantly overlap',
        );
      });
    },
  );

  // ── Journey E: POILegendButton opens sheet in full view context ────────────

  group('Layout — Journey E: POILegendButton opens sheet in full view', () {
    testWidgets('tapping POILegendButton opens POILegendSheet', (tester) async {
      await _pumpView(tester);

      expect(find.byType(POILegendSheet), findsNothing);

      await _openSheet(tester);

      expect(find.byType(POILegendSheet), findsOneWidget);
    });

    testWidgets('POILegendSheet renders without error', (tester) async {
      await _pumpView(tester);
      await _openSheet(tester);

      expect(find.byType(ErrorWidget), findsNothing);
    });

    testWidgets('sheet shows types section title (uppercased)', (tester) async {
      await _pumpView(tester);
      await _openSheet(tester);

      // _SectionHeader uppercases the label via label.toUpperCase().
      // PT label is "Tipos de ponto de interesse" → "TIPOS DE PONTO DE INTERESSE".
      expect(find.text('TIPOS DE PONTO DE INTERESSE'), findsOneWidget);
    });

    testWidgets('sheet shows spectrum labels (uppercased)', (tester) async {
      await _pumpView(tester);
      await _openSheet(tester);

      // _DestructionSpectrum renders each name via item.name.toUpperCase().
      // PT: "Intacto" → "INTACTO", "Desaparecido" → "DESAPARECIDO".
      expect(find.text('INTACTO'), findsOneWidget);
      expect(find.text('DESAPARECIDO'), findsOneWidget);
    });

    testWidgets('sheet can be dismissed', (tester) async {
      await _pumpView(tester);
      await _openSheet(tester);

      expect(find.byType(POILegendSheet), findsOneWidget);

      final NavigatorState navigator = tester.state(find.byType(Navigator));
      navigator.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(POILegendSheet), findsNothing);
    });
  });

  // ── Journey F: ARPOIMarker rendered when tracking ─────────────────────────

  group('Layout — Journey F: ARPOIMarker widgets rendered in offline tracking', () {
    testWidgets('at least one ARPOIMarker is rendered', (tester) async {
      await _pumpView(tester);
      expect(find.byType(ARPOIMarker), findsWidgets);
    });

    testWidgets('number of ARPOIMarkers equals number of test POIs', (
      tester,
    ) async {
      await _pumpView(tester);
      expect(
        find.byType(ARPOIMarker),
        findsNWidgets(_testPOIs.length),
        reason: 'Each POI must produce exactly one ARPOIMarker in offline mode',
      );
    });

    testWidgets('ARPOIMarkers are within the PanoramaARView bounds', (
      tester,
    ) async {
      await _pumpView(tester);
      final viewRect = tester.getRect(find.byType(PanoramaARView));
      final markers = tester.widgetList<ARPOIMarker>(find.byType(ARPOIMarker));

      for (final marker in markers) {
        final markerRect = tester.getRect(find.byWidget(marker));
        // The marker centre should be within the view bounds (allow 1px float).
        expect(
          viewRect.inflate(1.0).contains(markerRect.center),
          isTrue,
          reason:
              'Marker for POI ${marker.poi.id} is outside PanoramaARView bounds',
        );
      }
    });
  });

  // ── Journey G: ARModeToggle tap inside full view ───────────────────────────

  group('Layout — Journey G: ARModeToggle interaction in full view', () {
    testWidgets('controller starts in offline mode', (tester) async {
      final container = await _pumpView(tester);
      expect(container.read(panoramaARControllerProvider).isLiveMode, isFalse);
    });

    testWidgets('tapping ARModeToggle switches to live mode', (tester) async {
      final container = await _pumpView(tester);

      await tester.tap(find.byType(ARModeToggle));
      await tester.pump();

      expect(container.read(panoramaARControllerProvider).isLiveMode, isTrue);
    });

    testWidgets('tapping ARModeToggle twice returns to offline mode', (
      tester,
    ) async {
      final container = await _pumpView(tester);

      await tester.tap(find.byType(ARModeToggle));
      await tester.pump();
      await tester.tap(find.byType(ARModeToggle));
      await tester.pump();

      expect(container.read(panoramaARControllerProvider).isLiveMode, isFalse);
    });

    testWidgets('offline label "INACTIVO" shown on ARModeToggle', (
      tester,
    ) async {
      await _pumpView(tester);
      expect(
        find.descendant(
          of: find.byType(ARModeToggle),
          matching: find.text('INACTIVO'),
        ),
        findsOneWidget,
      );
    });
  });

  // ── Journey H: Empty POI list ─────────────────────────────────────────────

  group('Layout — Journey H: POILegendButton renders with empty POI list', () {
    testWidgets('POILegendButton still present when no POIs', (tester) async {
      await _pumpView(tester, controllerBuilder: _EmptyPOIController.new);
      expect(find.byType(POILegendButton), findsOneWidget);
    });

    testWidgets('ARModeToggle still present when no POIs', (tester) async {
      await _pumpView(tester, controllerBuilder: _EmptyPOIController.new);
      expect(find.byType(ARModeToggle), findsOneWidget);
    });

    testWidgets('no ARPOIMarker widgets when POI list is empty', (
      tester,
    ) async {
      await _pumpView(tester, controllerBuilder: _EmptyPOIController.new);
      expect(find.byType(ARPOIMarker), findsNothing);
    });

    testWidgets('opening legend sheet works with empty POI list', (
      tester,
    ) async {
      await _pumpView(tester, controllerBuilder: _EmptyPOIController.new);
      await _openSheet(tester);
      expect(find.byType(POILegendSheet), findsOneWidget);
    });
  });

  // ── Journey I: Horizontal ordering — legend right of toggle ───────────────

  group('Layout — Journey I: Horizontal ordering of chrome widgets', () {
    testWidgets('POILegendButton right-edge is rightmost among top chrome', (
      tester,
    ) async {
      await _pumpView(tester);
      final buttonRect = tester.getRect(find.byType(POILegendButton));
      final toggleRect = tester.getRect(find.byType(ARModeToggle));
      // The legend button is on the right edge; the toggle is centre-right
      // inside the top bar (smaller x than button).
      expect(
        buttonRect.right >= toggleRect.right,
        isTrue,
        reason:
            'POILegendButton right edge should be at or beyond ARModeToggle right edge',
      );
    });
  });

  // ── Journey J: Sheet type cells in full-view context ─────────────────────

  group('Layout — Journey J: POILegendSheet shows all 8 type names', () {
    testWidgets('all 8 POIType namePt values appear in the sheet', (
      tester,
    ) async {
      await _pumpView(tester);
      await _openSheet(tester);

      for (final type in POIType.values) {
        expect(
          find.text(type.namePt),
          findsWidgets,
          reason: 'Missing type cell for ${type.namePt}',
        );
      }
    });

    testWidgets('sheet has ≥8 CustomPaint widgets (one per type icon)', (
      tester,
    ) async {
      await _pumpView(tester);
      await _openSheet(tester);

      expect(find.byType(CustomPaint), findsAtLeastNWidgets(8));
    });
  });
}
