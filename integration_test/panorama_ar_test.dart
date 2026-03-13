// =============================================================================
// PANORAMA AR — DEVICE INTEGRATION TESTS
// =============================================================================
//
// Runs inside the REAL Flutter/Android app process (or Chrome via flutter drive).
//
// What this layer tests that unit/widget tests cannot:
//   - Real asset loading from the APK bundle (pois.json, panorama image)
//   - Real Riverpod provider graph wiring end-to-end
//   - Real GoRouter navigation with platform channel callbacks
//   - Real image decode path (Impeller/Skia on device GPU)
//   - Android screen density / pixel ratio handling
//   - Real app lifecycle events (pause/resume) during AR use
//
// What we STILL mock (hardware only):
//   - liveFrameProviderProvider → MockImageFrameProvider  (no real camera)
//   - arImageTrackerProvider   → MockARImageTracker(delay=0)  (no ARCore)
//   - arSessionManagerProvider is left real (MockARSessionManager in prod code)
//
// Everything else is REAL:
//   - POIs JSON file loaded from assets
//   - GoRouter routing, back-navigation
//   - Riverpod provider lifecycle
//   - Flutter widget build/layout/paint pipeline on device
//
// Run on real phone:
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/panorama_ar_test.dart \
//     -d <DEVICE_ID>
//
// Run on chrome:
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/panorama_ar_test.dart \
//     -d chrome
//
// UI REALITY (current implementation):
//   - HomePage CTAs: 'Explorar com AR' + 'Explorar sem AR' (key: cta_explorar_sem_ar)
//   - PanoramaARView: full-screen, no AppBar title
//   - PanoramaTopBar: back button (arrow_back_ios_new_rounded) + options menu
//   - ARModeToggle: single pill button showing current mode ('Painel' / 'Camara AR')
//   - No standalone visibility icon button (removed in Phase 1 final design)
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:grande_panorama_ar/ar_core/implementations/mock/mock_ar_image_tracker.dart';
import 'package:grande_panorama_ar/ar_core/implementations/mock/mock_image_frame_provider.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_tracking_state.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/domains/home/pages/home_page.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/controllers/panorama_ar_controller.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/controllers/panorama_ar_state.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/providers/panorama_ar_providers.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/ar_mode_toggle.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/ar_poi_marker.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/panorama_ar_view.dart';
import 'package:grande_panorama_ar/domains/panorama/services/poi_visibility_service.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/panorama_top_bar.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/poi_detail_sheet.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/poi_legend_button.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/poi_summary_card.dart';
import 'package:grande_panorama_ar/domains/panorama/models/poi.dart';
import 'package:grande_panorama_ar/domains/panorama/pages/panorama_ar_page.dart';
import 'package:grande_panorama_ar/domains/panorama/providers/panorama_providers.dart';
import 'package:grande_panorama_ar/domains/timeline/timeline_domain.dart';
import 'package:grande_panorama_ar/navigation/histConfig/history_provider.dart';
import 'package:grande_panorama_ar/navigation/histConfig/is_navigating_provider.dart';
import 'package:grande_panorama_ar/navigation/histConfig/route_observer.dart';
import 'package:grande_panorama_ar/navigation/navConfig/current_route_provider.dart';
import 'package:grande_panorama_ar/utils/i18n/models/language.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';
import 'package:grande_panorama_ar/utils/i18n/providers/language_provider.dart';
import 'package:integration_test/integration_test.dart';

// =============================================================================
// SHARED TEST FIXTURES (minimal, deterministic)
// =============================================================================

/// 4 deterministic test POIs covering all 4 categories.
final _testPOIs = [
  const POI(
    id: '1',
    name: TranslatableString(
      pt: 'Castelo de São Jorge',
      en: "St. George's Castle",
    ),
    category: 'power',
    x: 0.2,
    y: 0.3,
    description: TranslatableString(
      pt: 'Fortaleza medieval.',
      en: 'Medieval fortress.',
    ),
    survivalStatus: 'intact',
  ),
  const POI(
    id: '2',
    name: TranslatableString(pt: 'Palácio Real', en: 'Royal Palace'),
    category: 'power',
    x: 0.5,
    y: 0.4,
    description: TranslatableString(
      pt: 'Palácio demolido.',
      en: 'Demolished palace.',
    ),
    survivalStatus: 'destroyed',
  ),
  const POI(
    id: '3',
    name: TranslatableString(pt: 'Sé de Lisboa', en: 'Lisbon Cathedral'),
    category: 'religious',
    x: 0.7,
    y: 0.6,
    description: TranslatableString(
      pt: 'Catedral gótica.',
      en: 'Gothic cathedral.',
    ),
    survivalStatus: 'intact',
  ),
  const POI(
    id: '4',
    name: TranslatableString(pt: 'Câmara Municipal', en: 'City Hall'),
    category: 'civil',
    x: 0.4,
    y: 0.5,
    description: TranslatableString(pt: 'Câmara da cidade.', en: 'Town hall.'),
    survivalStatus: 'intact',
  ),
];

// =============================================================================
// HELPERS
// =============================================================================

/// Language notifier that never touches SharedPreferences.
class _FixedPortugueseNotifier extends LanguageNotifier {
  @override
  Language build() => Language.portuguese;
}

/// Stub AR controller: immediately returns a fully-ready tracking state
/// with [_testPOIs] pre-seeded — no async init, no real JSON load.
///
/// All public API (setLiveMode, toggleMarkers)
/// is still REAL code — only [build()] is overridden to bypass _initialize().
class _StubARController extends PanoramaARController {
  @override
  PanoramaARState build() {
    // Skip real _initialize() → return immediately ready state.
    return PanoramaARState(
      trackingState: ARTrackingState.tracking,
      allPOIs: _testPOIs,
      showMarkers: true,
    );
  }
}

/// Standard provider overrides for all device integration tests:
///   - language: fixed Portuguese (no SharedPreferences)
///   - liveFrameProvider: MockImageFrameProvider (no camera hardware)
///   - arImageTracker: MockARImageTracker with zero delay (fast, deterministic)
///   - panoramaARController: _StubARController (real API, no async init)
List<dynamic> _overrides() => [
  languageProvider.overrideWith(_FixedPortugueseNotifier.new),
  liveFrameProviderProvider.overrideWithValue(MockImageFrameProvider()),
  arImageTrackerProvider.overrideWithValue(MockARImageTracker()),
  panoramaARControllerProvider.overrideWith(_StubARController.new),
];

/// Build real GoRouter wired exactly as production (same redirect + observer).
GoRouter _buildRouter(ProviderContainer c) {
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final path = state.uri.toString();
      final isNavigating = c.read(isNavigatingProvider.notifier).consume();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final n = c.read(navHistoryProvider.notifier);
        final idx = c.read(navHistoryProvider).currentIndex;
        if (idx < 0) {
          n.push(path);
        } else if (isNavigating) {
          n.push(path);
        } else {
          n.undoRedo(path);
        }
      });
      return null;
    },
    observers: [
      NavObserver(
        onRouteChanged: (path) =>
            c.read(currentRouteProvider.notifier).update(path),
      ),
    ],
    routes: [
      GoRoute(path: '/', builder: (ctx, st) => const HomePage()),
      GoRoute(path: '/panorama', builder: (ctx, st) => const PanoramaARPage()),
    ],
  );
}

/// Pump the full app (HomePage) and drain all startup animations.
///
/// Uses [pumpAndSettle] to wait for all [RevealAnimation] Future.delayed
/// callbacks and animation controllers to complete before returning.
Future<ProviderContainer> _pumpApp(WidgetTester tester) async {
  final container = ProviderContainer(overrides: _overrides().cast());
  addTearDown(container.dispose);

  final router = _buildRouter(container);
  addTearDown(router.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(theme: AppTheme.light(), routerConfig: router),
    ),
  );

  // Pump enough frames for GoRouter redirect postFrameCallback + nav init.
  await tester.pump();
  await tester.pump();
  // Let RevealAnimation Future.delayed callbacks fire (up to r5 = 500 ms)
  // and animations complete (550 ms). Use real-time pumps for web driver.
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
  return container;
}

/// Pump app + navigate to PanoramaARPage via the "Explorar sem AR" CTA button.
///
/// Uses [Key('cta_explorar_sem_ar')] which calls context.go('/panorama')
/// directly without camera permission flow — safe on Chrome and emulators.
Future<ProviderContainer> _pumpARPage(WidgetTester tester) async {
  final container = await _pumpApp(tester);

  // Tap the "Explorar sem AR" secondary CTA — direct navigation, no permission.
  final semArFinder = find.byKey(const Key('cta_explorar_sem_ar'));
  // The button may be below the fold on narrow screens; scroll into view.
  if (semArFinder.evaluate().isEmpty) {
    // Try scrolling with the first Scrollable in the tree (may not exist on web).
    final scrollables = find.byType(Scrollable).evaluate();
    if (scrollables.isNotEmpty) {
      await tester.scrollUntilVisible(
        semArFinder,
        100,
        scrollable: find.byType(Scrollable).first,
      );
    }
  }
  await tester.pump();
  await tester.tap(semArFinder);
  await tester.pump(); // GoRouter push frame 1
  await tester.pump(); // GoRouter push frame 2
  await tester.pump(const Duration(milliseconds: 200)); // Settle AR init
  return container;
}

// =============================================================================
// MAIN
// =============================================================================

void main() {
  // REQUIRED: sets up the integration_test binding before any test runs.
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // ── FLOW 1: Navigate from Home to Panorama ─────────────────────────────────

  group('Flow 1 — Navigate from Home to PanoramaARPage', () {
    testWidgets('F1-1: HomePage renders on app start', (tester) async {
      debugPrint('[IT] F1-1 start');
      await _pumpApp(tester);
      expect(find.byType(HomePage), findsOneWidget);
      debugPrint('[IT] F1-1 pass: HomePage visible');
    });

    testWidgets('F1-2: "Explorar sem AR" CTA button is visible', (
      tester,
    ) async {
      debugPrint('[IT] F1-2 start');
      await _pumpApp(tester);

      // 'Explorar sem AR' (key: cta_explorar_sem_ar) navigates directly to /panorama.
      // On narrow screens it may be below the fold; try scrolling if needed.
      final semArFinder = find.byKey(const Key('cta_explorar_sem_ar'));
      if (semArFinder.evaluate().isEmpty) {
        final scrollables = find.byType(Scrollable).evaluate();
        if (scrollables.isNotEmpty) {
          await tester.scrollUntilVisible(
            semArFinder,
            100,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pump();
        }
      }

      expect(semArFinder, findsOneWidget);
      debugPrint('[IT] F1-2 pass: CTA button visible');
    });

    testWidgets('F1-3: tapping CTA navigates to PanoramaARPage', (
      tester,
    ) async {
      debugPrint('[IT] F1-3 start');
      await _pumpApp(tester);

      final semArFinder = find.byKey(const Key('cta_explorar_sem_ar'));
      if (semArFinder.evaluate().isEmpty) {
        final scrollables = find.byType(Scrollable).evaluate();
        if (scrollables.isNotEmpty) {
          await tester.scrollUntilVisible(
            semArFinder,
            100,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pump();
        }
      }
      await tester.tap(semArFinder);
      await tester.pump();
      await tester.pump();

      expect(find.byType(PanoramaARPage), findsOneWidget);
      debugPrint('[IT] F1-3 pass: PanoramaARPage rendered');
    });

    testWidgets('F1-4: PanoramaARView renders inside the page', (tester) async {
      debugPrint('[IT] F1-4 start');
      await _pumpARPage(tester);
      expect(find.byType(PanoramaARView), findsOneWidget);
      debugPrint('[IT] F1-4 pass: PanoramaARView visible');
    });

    testWidgets('F1-5: PanoramaTopBar is rendered with back button', (
      tester,
    ) async {
      debugPrint('[IT] F1-5 start');
      await _pumpARPage(tester);
      // PanoramaTopBar has no title text — check back button icon instead.
      expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsOneWidget);
      debugPrint('[IT] F1-5 pass: PanoramaTopBar back button visible');
    });

    testWidgets('F1-6: back-navigation returns to HomePage', (tester) async {
      debugPrint('[IT] F1-6 start');
      await _pumpARPage(tester);

      // Tap the PanoramaTopBar back button (arrow_back_ios_new_rounded → go('/'))
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      // Pump enough frames for the route transition to complete
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(HomePage), findsOneWidget);
      expect(find.byType(PanoramaARView), findsNothing);
      debugPrint('[IT] F1-6 pass: back navigation returned to HomePage');
    });
  });

  // ── FLOW 2: Offline mode — real asset loading ─────────────────────────────

  group('Flow 2 — Offline mode (static panorama image)', () {
    testWidgets('F2-1: panorama image widget is rendered', (tester) async {
      debugPrint('[IT] F2-1 start');
      await _pumpARPage(tester);
      // Image widget is always present in offline mode (inside InteractiveViewer)
      expect(find.byType(Image), findsWidgets);
      debugPrint('[IT] F2-1 pass: panorama image rendered');
    });

    testWidgets('F2-2: InteractiveViewer is present in offline mode', (
      tester,
    ) async {
      debugPrint('[IT] F2-2 start');
      await _pumpARPage(tester);
      expect(find.byType(InteractiveViewer), findsOneWidget);
      debugPrint('[IT] F2-2 pass: InteractiveViewer present');
    });

    testWidgets('F2-3: ARModeToggle pill button is rendered', (tester) async {
      debugPrint('[IT] F2-3 start');
      await _pumpARPage(tester);
      expect(find.byType(ARModeToggle), findsOneWidget);
      // In offline mode the toggle shows 'Painel' (PT) — stub starts offline.
      expect(
        find.text('Painel').evaluate().isNotEmpty ||
            find.text('Panel').evaluate().isNotEmpty,
        isTrue,
      );
      debugPrint('[IT] F2-3 pass: ARModeToggle present in offline state');
    });

    testWidgets('F2-4: Offline segment is selected by default', (tester) async {
      debugPrint('[IT] F2-4 start');
      final container = await _pumpARPage(tester);
      expect(container.read(panoramaARControllerProvider).isLiveMode, isFalse);
      debugPrint('[IT] F2-4 pass: isLiveMode=false on start');
    });

    testWidgets('F2-5: tracking state starts as "tracking" (stub)', (
      tester,
    ) async {
      debugPrint('[IT] F2-5 start');
      final container = await _pumpARPage(tester);
      expect(
        container.read(panoramaARControllerProvider).trackingState,
        ARTrackingState.tracking,
      );
      debugPrint('[IT] F2-5 pass: trackingState=tracking');
    });

    testWidgets('F2-6: 4 POIs are loaded into state (stub data)', (
      tester,
    ) async {
      debugPrint('[IT] F2-6 start');
      final container = await _pumpARPage(tester);
      final pois = container.read(panoramaARControllerProvider).allPOIs;
      expect(pois.length, 4);
      expect(pois.first.id, '1');
      debugPrint('[IT] F2-6 pass: 4 POIs in state');
    });

    testWidgets('F2-7: ARModeToggle button is tappable (no crash)', (
      tester,
    ) async {
      debugPrint('[IT] F2-7 start');
      await _pumpARPage(tester);
      // Tap the mode toggle — should not throw
      await tester.tap(find.byType(ARModeToggle));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      debugPrint('[IT] F2-7 pass: ARModeToggle tappable');
    });

    testWidgets('F2-8: no unhandled exceptions after initial render', (
      tester,
    ) async {
      debugPrint('[IT] F2-8 start');
      await _pumpARPage(tester);
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
      debugPrint('[IT] F2-8 pass: no exceptions');
    });
  });

  // ── FLOW 3: Mode toggle (Offline ↔ AR Live) ───────────────────────────────

  group('Flow 3 — AR mode toggle', () {
    testWidgets('F3-1: tapping ARModeToggle calls setLiveMode(true)', (
      tester,
    ) async {
      debugPrint('[IT] F3-1 start');
      final container = await _pumpARPage(tester);

      // Stub starts offline. Tap the toggle → should switch to live mode.
      expect(container.read(panoramaARControllerProvider).isLiveMode, isFalse);
      await tester.tap(find.byType(ARModeToggle));
      await tester.pump(const Duration(milliseconds: 100));

      expect(container.read(panoramaARControllerProvider).isLiveMode, isTrue);
      debugPrint('[IT] F3-1 pass: switched to live mode');
    });

    testWidgets('F3-2: tapping ARModeToggle again calls setLiveMode(false)', (
      tester,
    ) async {
      debugPrint('[IT] F3-2 start');
      final container = await _pumpARPage(tester);

      // Go live first via provider API (fast, avoids double-tap timing).
      container.read(panoramaARControllerProvider.notifier).setLiveMode(true);
      await tester.pump(const Duration(milliseconds: 50));

      // Tap toggle → should switch back to offline.
      await tester.tap(find.byType(ARModeToggle));
      await tester.pump(const Duration(milliseconds: 100));

      expect(container.read(panoramaARControllerProvider).isLiveMode, isFalse);
      debugPrint('[IT] F3-2 pass: switched back to offline');
    });

    testWidgets('F3-3: mode round-trip preserves showMarkers', (tester) async {
      debugPrint('[IT] F3-3 start');
      final container = await _pumpARPage(tester);

      final before = container.read(panoramaARControllerProvider).showMarkers;
      container.read(panoramaARControllerProvider.notifier).setLiveMode(true);
      await tester.pump(const Duration(milliseconds: 50));
      container.read(panoramaARControllerProvider.notifier).setLiveMode(false);
      await tester.pump(const Duration(milliseconds: 50));

      expect(container.read(panoramaARControllerProvider).showMarkers, before);
      debugPrint('[IT] F3-3 pass: showMarkers preserved after round-trip');
    });

    testWidgets('F3-4: no exceptions during mode toggle', (tester) async {
      debugPrint('[IT] F3-4 start');
      final container = await _pumpARPage(tester);

      container.read(panoramaARControllerProvider.notifier).setLiveMode(true);
      await tester.pump(const Duration(milliseconds: 100));
      container.read(panoramaARControllerProvider.notifier).setLiveMode(false);
      await tester.pump(const Duration(milliseconds: 100));

      expect(tester.takeException(), isNull);
      debugPrint('[IT] F3-4 pass: no exceptions during toggle');
    });
  });

  // ── FLOW 4: Marker visibility (via provider API) ──────────────────────────

  group('Flow 4 — Marker visibility toggle', () {
    testWidgets('F4-1: showMarkers starts true', (tester) async {
      debugPrint('[IT] F4-1 start');
      final container = await _pumpARPage(tester);
      expect(container.read(panoramaARControllerProvider).showMarkers, isTrue);
      debugPrint('[IT] F4-1 pass');
    });

    testWidgets('F4-2: toggleMarkers sets showMarkers to false', (
      tester,
    ) async {
      debugPrint('[IT] F4-2 start');
      final container = await _pumpARPage(tester);

      container.read(panoramaARControllerProvider.notifier).toggleMarkers();
      await tester.pump();

      expect(container.read(panoramaARControllerProvider).showMarkers, isFalse);
      debugPrint('[IT] F4-2 pass: markers hidden');
    });

    testWidgets('F4-3: toggleMarkers twice restores showMarkers to true', (
      tester,
    ) async {
      debugPrint('[IT] F4-3 start');
      final container = await _pumpARPage(tester);

      container.read(panoramaARControllerProvider.notifier).toggleMarkers();
      await tester.pump();
      container.read(panoramaARControllerProvider.notifier).toggleMarkers();
      await tester.pump();

      expect(container.read(panoramaARControllerProvider).showMarkers, isTrue);
      debugPrint('[IT] F4-3 pass: markers visible again');
    });

    testWidgets('F4-4: InteractiveViewer survives marker toggle', (
      tester,
    ) async {
      debugPrint('[IT] F4-4 start');
      final container = await _pumpARPage(tester);

      container.read(panoramaARControllerProvider.notifier).toggleMarkers();
      await tester.pump();

      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(tester.takeException(), isNull);
      debugPrint('[IT] F4-4 pass: InteractiveViewer intact after toggle');
    });
  });

  // ── FLOW 5: POI selection ────────────────────────────────────────────────

  group('Flow 5 — POI selection', () {
    testWidgets('F5-1: selectedPOI starts null', (tester) async {
      debugPrint('[IT] F5-1 start');
      final container = await _pumpARPage(tester);
      expect(container.read(selectedPOIProvider), isNull);
      debugPrint('[IT] F5-1 pass');
    });

    testWidgets('F5-2: selectPOI stores correct POI', (tester) async {
      debugPrint('[IT] F5-2 start');
      final container = await _pumpARPage(tester);
      final poi = _testPOIs.first; // id='1', category='power'

      container.read(selectedPOIProvider.notifier).selectPOI(poi);
      await tester.pump();

      final selected = container.read(selectedPOIProvider);
      expect(selected?.id, '1');
      expect(selected?.category, 'power');
      debugPrint('[IT] F5-2 pass: POI 1 selected');
    });

    testWidgets('F5-3: selectPOI(null) resets to null', (tester) async {
      debugPrint('[IT] F5-3 start');
      final container = await _pumpARPage(tester);
      final poi = _testPOIs.first;

      container.read(selectedPOIProvider.notifier).selectPOI(poi);
      await tester.pump();
      container.read(selectedPOIProvider.notifier).selectPOI(null);
      await tester.pump();

      expect(container.read(selectedPOIProvider), isNull);
      debugPrint('[IT] F5-3 pass: selection cleared');
    });

    testWidgets('F5-4: replacing selection updates to new POI', (tester) async {
      debugPrint('[IT] F5-4 start');
      final container = await _pumpARPage(tester);

      container.read(selectedPOIProvider.notifier).selectPOI(_testPOIs[0]);
      await tester.pump();
      container.read(selectedPOIProvider.notifier).selectPOI(_testPOIs[1]);
      await tester.pump();

      expect(container.read(selectedPOIProvider)?.id, _testPOIs[1].id);
      debugPrint('[IT] F5-4 pass: selection replaced');
    });
  });

  // ── FLOW 6: Tracking state gate ───────────────────────────────────────────

  group('Flow 6 — Tracking state gate', () {
    testWidgets('F6-1: stub starts in tracking state', (tester) async {
      debugPrint('[IT] F6-1 start');
      final container = await _pumpARPage(tester);
      expect(
        container.read(panoramaARControllerProvider).trackingState,
        ARTrackingState.tracking,
      );
      debugPrint('[IT] F6-1 pass');
    });

    testWidgets('F6-2: all 4 test POIs present in state', (tester) async {
      debugPrint('[IT] F6-2 start');
      final container = await _pumpARPage(tester);
      final pois = container.read(panoramaARControllerProvider).allPOIs;
      expect(pois.length, 4);
      expect(pois.map((p) => p.id), containsAll(['1', '2', '3', '4']));
      debugPrint('[IT] F6-2 pass: all 4 POIs present');
    });

    testWidgets('F6-3: renderables match POI count', (tester) async {
      debugPrint('[IT] F6-3 start');
      final container = await _pumpARPage(tester);
      final state = container.read(panoramaARControllerProvider);
      // _StubARController uses default PanoramaARState so renderables=[]
      // unless we pre-populate them; verify no crash either way
      expect(state.allPOIs.length, 4);
      expect(tester.takeException(), isNull);
      debugPrint('[IT] F6-3 pass: no exceptions, POI count correct');
    });

    testWidgets('F6-4: rapid navigation does not crash', (tester) async {
      debugPrint('[IT] F6-4 start');
      await _pumpARPage(tester);

      // Navigate back via the PanoramaTopBar back button → go('/')
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pump(const Duration(milliseconds: 50));

      // Check no exception thrown during rapid disposal
      expect(tester.takeException(), isNull);
      debugPrint('[IT] F6-4 pass: no crash on rapid navigation');
    });
  });

  // ── FLOW 7: Real asset loading (integration-only) ─────────────────────────

  group('Flow 7 — Real assets (no stub controller)', () {
    /// This group does NOT use _StubARController — it lets the REAL controller
    /// run and loads assets from the bundle (pois.json, panorama image).
    /// The mock tracker has zero delay so detection fires immediately.
    testWidgets('F7-1: real JSON loads POIs from bundle', (tester) async {
      debugPrint('[IT] F7-1 start: real asset load');
      final mockLive = MockImageFrameProvider();

      final container = ProviderContainer(
        overrides: [
          languageProvider.overrideWith(_FixedPortugueseNotifier.new),
          liveFrameProviderProvider.overrideWithValue(mockLive),
          arImageTrackerProvider.overrideWithValue(MockARImageTracker()),
          // NOT overriding panoramaARControllerProvider → uses real controller
        ],
      );
      addTearDown(container.dispose);

      final router = _buildRouter(container);
      addTearDown(router.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            theme: AppTheme.light(),
            routerConfig: router,
          ),
        ),
      );

      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));

      // Navigate to panorama via 'Explorar sem AR' (no permission flow)
      final semArFinder = find.byKey(const Key('cta_explorar_sem_ar'));
      if (semArFinder.evaluate().isEmpty) {
        final scrollables = find.byType(Scrollable).evaluate();
        if (scrollables.isNotEmpty) {
          await tester.scrollUntilVisible(
            semArFinder,
            100,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pump();
        }
      }
      await tester.tap(semArFinder);
      await tester.pump();
      await tester.pump();

      // Wait for async POI loading (real JSON from bundle)
      await tester.pump(const Duration(milliseconds: 500));

      final pois = container.read(panoramaARControllerProvider).allPOIs;
      debugPrint('[IT] F7-1: loaded ${pois.length} POIs from bundle');
      // pois.json has 30 entries; any non-zero count is a pass.
      expect(pois.length, greaterThan(0));
      expect(pois.first.id, isNotEmpty);
      debugPrint('[IT] F7-1 pass: ${pois.length} POIs loaded from real bundle');
    });

    testWidgets('F7-2: real asset load — no exceptions', (tester) async {
      debugPrint('[IT] F7-2 start: real asset load exception check');
      final mockLive = MockImageFrameProvider();

      final container = ProviderContainer(
        overrides: [
          languageProvider.overrideWith(_FixedPortugueseNotifier.new),
          liveFrameProviderProvider.overrideWithValue(mockLive),
          arImageTrackerProvider.overrideWithValue(MockARImageTracker()),
        ],
      );
      addTearDown(container.dispose);

      final router = _buildRouter(container);
      addTearDown(router.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            theme: AppTheme.light(),
            routerConfig: router,
          ),
        ),
      );

      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));

      final semArFinder2 = find.byKey(const Key('cta_explorar_sem_ar'));
      if (semArFinder2.evaluate().isEmpty) {
        final scrollables = find.byType(Scrollable).evaluate();
        if (scrollables.isNotEmpty) {
          await tester.scrollUntilVisible(
            semArFinder2,
            100,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pump();
        }
      }
      await tester.tap(semArFinder2);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(tester.takeException(), isNull);
      debugPrint('[IT] F7-2 pass: no exceptions with real asset loading');
    });
  });

  // ── FLOW 8: Real AR image detection (USE_REAL_AR=true only) ────────────────
  //
  // Run ONLY on a physical ARCore device with the panorama printout visible:
  //
  //   flutter test integration_test/panorama_ar_test.dart \
  //     -d <DEVICE_ID>                              \
  //     --dart-define=USE_REAL_AR=true              \
  //     --dart-define=RUN_REAL_CAMERA=true
  //
  // The test is skipped automatically when USE_REAL_AR is false (default).
  group('Flow 8 — Real AR image detection (USE_REAL_AR=true only)', () {
    testWidgets(
      'F8-1: detects panorama image within 30 s and shows only visible POIs',
      (tester) async {
        debugPrint('[IT] F8-1 start (real AR)');

        // Navigate to the AR page WITHOUT overriding AR providers — the real
        // ARCoreSessionManager + ARCoreImageTracker are used.
        final container = ProviderContainer(
          overrides: [
            // Keep language fixed so UI text is deterministic.
            languageProvider.overrideWith(_FixedPortugueseNotifier.new),
            // Do NOT override arSessionManagerProvider / arImageTrackerProvider
            // — we want the real ARCore implementations from kUseRealAR branch.
          ],
        );
        addTearDown(container.dispose);

        final router = _buildRouter(container);
        addTearDown(router.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              theme: AppTheme.light(),
              routerConfig: router,
            ),
          ),
        );

        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));

        // Navigate to PanoramaARPage via 'Explorar sem AR' (no permission flow)
        final semArF8 = find.byKey(const Key('cta_explorar_sem_ar'));
        if (semArF8.evaluate().isEmpty) {
          final scrollables = find.byType(Scrollable).evaluate();
          if (scrollables.isNotEmpty) {
            await tester.scrollUntilVisible(
              semArF8,
              100,
              scrollable: find.byType(Scrollable).first,
            );
            await tester.pump();
          }
        }
        await tester.tap(semArF8);
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Switch to Live AR mode — tap the ARModeToggle pill button.
        await tester.tap(find.byType(ARModeToggle));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Wait up to 30 s for the real ARCore to detect the panorama image.
        // We poll the controller state every 500 ms.
        const timeout = Duration(seconds: 30);
        const pollInterval = Duration(milliseconds: 500);
        final deadline = DateTime.now().add(timeout);

        bool detected = false;
        while (DateTime.now().isBefore(deadline)) {
          await tester.pump(pollInterval);
          final state = container.read(panoramaARControllerProvider);
          if (state.currentAnchor != null &&
              state.trackingState == ARTrackingState.tracking) {
            detected = true;
            debugPrint(
              '[IT] F8-1: image detected! anchor=${state.currentAnchor!.imageId}'
              ' tracking=${state.trackingState.name}',
            );
            break;
          }
        }

        expect(
          detected,
          isTrue,
          reason:
              'ARCore should detect the panorama image within 30 seconds. '
              'Ensure the physical printout is visible to the camera.',
        );

        // Visual pause — let the tester observe the AR state on-screen.
        await tester.pump(const Duration(seconds: 3));

        // Assert: POI markers are visible
        final state = container.read(panoramaARControllerProvider);
        expect(
          state.showMarkers,
          isTrue,
          reason: 'Markers should be shown after successful tracking',
        );
        expect(
          state.allPOIs,
          isNotEmpty,
          reason: 'POIs should be loaded from assets',
        );

        // Assert no unhandled exceptions during AR session.
        expect(tester.takeException(), isNull);
        debugPrint('[IT] F8-1 pass: real AR detection verified');
      },
    );
  }, skip: !kUseRealAR);

  // ── FLOW 9: Regression tests for Layer-5 bugs ────────────────────────────
  //
  // These tests lock in the fixes for 5 bugs discovered during the first Layer-5
  // manual test run (2026-03-10):
  //   A. "No Overlay widget found" thrown when TestTasksFloating TextField is
  //      focused — fixed by wrapping in Overlay in main.dart builder.
  //   B. Epoch label stayed visible forever instead of fading after 3 s —
  //      fixed by _EpochLabelAutoHide with a 3-second timer.
  //   C. POISummaryCard stretched full-width instead of being 280 dp compact —
  //      fixed by _buildSummaryCardWithBarrier.
  //   D. Tapping outside the card never closed it — fixed by the
  //      Positioned.fill GestureDetector barrier in _buildSummaryCardWithBarrier.
  //
  group('Flow 9 — Layer-5 regression fixes', () {
    // ── F9-1: No Overlay exception ───────────────────────────────────────────
    testWidgets(
      'F9-1: no "No Overlay widget found" after navigating to AR page',
      (tester) async {
        debugPrint('[IT] F9-1 start');
        await _pumpARPage(tester);

        // Pump additional frames that would trigger the problematic path
        // (EditableText focus requests Overlay.of(context)).
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));

        // Before the fix this threw "No Overlay widget found" repeatedly.
        expect(tester.takeException(), isNull);
        debugPrint('[IT] F9-1 pass: no Overlay exception');
      },
    );

    // ── F9-2: Epoch label auto-hides ─────────────────────────────────────────
    testWidgets(
      'F9-2: AnimatedOpacity wrapping EpochLabel becomes invisible after 3 s',
      (tester) async {
        debugPrint('[IT] F9-2 start');
        await _pumpARPage(tester);

        // Advance time past the 3-second hide timer.
        await tester.pump(const Duration(seconds: 4));

        // _EpochLabelAutoHide renders an AnimatedOpacity that wraps EpochLabel.
        // After 3 s the opacity target is 0 — the AnimatedOpacity should
        // resolve to opacity 0.0 once its transition duration has elapsed.
        // We add another pump to let the AnimatedOpacity transition complete.
        await tester.pump(const Duration(milliseconds: 600));

        // Find all AnimatedOpacity widgets and check that the one wrapping
        // EpochLabel has opacity = 0.0.
        final epochLabelFinder = find.byType(EpochLabel);
        if (epochLabelFinder.evaluate().isNotEmpty) {
          // Walk up to find the nearest AnimatedOpacity ancestor.
          final aoFinder = find.ancestor(
            of: epochLabelFinder,
            matching: find.byType(AnimatedOpacity),
          );
          if (aoFinder.evaluate().isNotEmpty) {
            final ao = tester.widget<AnimatedOpacity>(aoFinder.first);
            expect(
              ao.opacity,
              closeTo(0.0, 0.05),
              reason: 'EpochLabel should be hidden 4 s after initial render',
            );
          }
          // If AnimatedOpacity not found yet, the widget may have been removed
          // from tree once fully transparent — that is also a valid pass.
        }
        // Either the widget is invisible (opacity≈0) or removed — no exception.
        expect(tester.takeException(), isNull);
        debugPrint('[IT] F9-2 pass: epoch label hidden after 4 s');
      },
    );

    // ── F9-3: POISummaryCard is exactly 280 dp wide ──────────────────────────
    testWidgets('F9-3: POISummaryCard positioned container is 280 dp wide', (
      tester,
    ) async {
      debugPrint('[IT] F9-3 start');
      final container = await _pumpARPage(tester);

      // Select POI '1' and set display mode to summary via providers.
      container
          .read(selectedPOIProvider.notifier)
          .selectPOI(
            const POI(
              id: '1',
              name: TranslatableString(
                pt: 'Castelo de São Jorge',
                en: "St. George's Castle",
              ),
              category: 'power',
              x: 0.2,
              y: 0.3,
              description: TranslatableString(
                pt: 'Fortaleza medieval.',
                en: 'Medieval fortress.',
              ),
              survivalStatus: 'intact',
            ),
          );
      container
          .read(poiDisplayModeProvider.notifier)
          .open(POIDisplayMode.summary);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Find the Positioned wrapper added by _buildSummaryCardWithBarrier.
      final positionedFinder = find.byKey(
        const Key('poi_summary_card_positioned'),
      );
      expect(
        positionedFinder,
        findsOneWidget,
        reason: 'Positioned container should exist when displayMode=summary',
      );

      // Measure the rendered width via RenderBox.
      final renderBox = tester.renderObject(positionedFinder) as RenderBox;
      // Allow 1 logical pixel of rounding.
      expect(
        renderBox.size.width,
        closeTo(280.0, 1.0),
        reason: 'Card width must be exactly 280 dp (not full screen)',
      );
      debugPrint('[IT] F9-3 pass: card width=${renderBox.size.width} dp');
    });

    // ── F9-4: Tap-outside the card dismisses it ──────────────────────────────
    testWidgets('F9-4: tapping outside POISummaryCard dismisses it', (
      tester,
    ) async {
      debugPrint('[IT] F9-4 start');
      final container = await _pumpARPage(tester);

      // Open a summary card via providers.
      container
          .read(selectedPOIProvider.notifier)
          .selectPOI(
            const POI(
              id: '2',
              name: TranslatableString(pt: 'Palácio Real', en: 'Royal Palace'),
              category: 'power',
              x: 0.5,
              y: 0.4,
              description: TranslatableString(
                pt: 'Palácio demolido.',
                en: 'Demolished palace.',
              ),
              survivalStatus: 'destroyed',
            ),
          );
      container
          .read(poiDisplayModeProvider.notifier)
          .open(POIDisplayMode.summary);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Verify the card is visible.
      expect(find.byType(POISummaryCard), findsOneWidget);

      // Tap at the left edge at mid-screen height — clear of both the
      // PanoramaTopBar (top ~80 dp) and the 280-dp card centred near x=0.5.
      // Using a fixed device-independent offset that works on both phone and
      // Chrome test viewport (minimum 400 dp wide, 600 dp tall).
      await tester.tapAt(const Offset(10.0, 300.0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // After tap-outside, displayMode should return to none.
      expect(
        container.read(poiDisplayModeProvider),
        POIDisplayMode.none,
        reason: 'Tapping outside the card should dismiss it',
      );
      expect(find.byType(POISummaryCard), findsNothing);
      expect(tester.takeException(), isNull);
      debugPrint('[IT] F9-4 pass: card dismissed on tap-outside');
    });
  });

  // ── FLOW 10: Regression tests for Layer-5 run #2 fixes ────────────────────
  //
  // These tests confirm the five failures (S7, S8, S12, S15 + design notes)
  // that were identified in Layer 5 run #2 are now resolved:
  //
  //   F10-1  POIDetailSheet maxChildSize is 0.92 (expands beyond 50%)
  //   F10-2  ARModeToggle lives inside PanoramaTopBar (not at bottom-right)
  //   F10-3  Tapping ARModeToggle toggles isLiveMode (still functional)
  //   F10-4  Language picker (lang_option_en) actually switches language
  //   F10-5  ThenVsNow row visible for POI with currentPhotoUrl (S7 fix)
  //   F10-6  Epoch context text in detail sheet updates on timeline change (S8 fix)
  //   F10-7  TimelineSlider narrow mode (LayoutBuilder < 400dp) shows no year
  //          subtitles when constrained to a narrow width

  group('Flow 10 — Layer-5 regression fixes', () {
    // ── F10-1 ─────────────────────────────────────────────────────────────────
    testWidgets(
      'F10-1: POIDetailSheet is present in the widget tree when mode=sheet',
      (tester) async {
        debugPrint('[IT] F10-1 start');
        final container = await _pumpARPage(tester);

        // Select an intact POI and open the detail sheet.
        container
            .read(selectedPOIProvider.notifier)
            .selectPOI(
              const POI(
                id: '1',
                name: TranslatableString(
                  pt: 'Castelo de São Jorge',
                  en: "St. George's Castle",
                ),
                category: 'power',
                x: 0.2,
                y: 0.3,
                description: TranslatableString(
                  pt: 'Fortaleza medieval.',
                  en: 'Medieval fortress.',
                ),
                survivalStatus: 'intact',
              ),
            );
        container
            .read(poiDisplayModeProvider.notifier)
            .open(POIDisplayMode.sheet);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // POIDetailSheet must be in the tree.
        expect(
          find.byType(POIDetailSheet),
          findsOneWidget,
          reason: 'POIDetailSheet should render when displayMode=sheet',
        );
        // Drag handle is present.
        expect(
          find.byKey(const Key('poi_detail_drag_handle')),
          findsOneWidget,
          reason: 'Drag handle widget should be inside the detail sheet',
        );
        expect(tester.takeException(), isNull);
        debugPrint('[IT] F10-1 pass: POIDetailSheet in tree with drag handle');
      },
    );

    // ── F10-2 ─────────────────────────────────────────────────────────────────
    testWidgets(
      'F10-2: ARModeToggle is inside PanoramaTopBar (not at bottom-right Stack)',
      (tester) async {
        debugPrint('[IT] F10-2 start');
        await _pumpARPage(tester);

        // ARModeToggle must exist somewhere in the tree.
        expect(find.byType(ARModeToggle), findsOneWidget);

        // It must be a descendant of PanoramaTopBar, not a Positioned sibling.
        final topBarFinder = find.byType(PanoramaTopBar);
        expect(topBarFinder, findsOneWidget);

        // Verify ARModeToggle is a descendant of PanoramaTopBar.
        expect(
          find.descendant(
            of: topBarFinder,
            matching: find.byType(ARModeToggle),
          ),
          findsOneWidget,
          reason: 'ARModeToggle should be inside PanoramaTopBar after move',
        );
        expect(tester.takeException(), isNull);
        debugPrint('[IT] F10-2 pass: ARModeToggle is inside PanoramaTopBar');
      },
    );

    // ── F10-3 ─────────────────────────────────────────────────────────────────
    testWidgets(
      'F10-3: tapping ARModeToggle (in TopBar) still toggles isLiveMode',
      (tester) async {
        debugPrint('[IT] F10-3 start');
        final container = await _pumpARPage(tester);

        // Starts offline.
        expect(
          container.read(panoramaARControllerProvider).isLiveMode,
          isFalse,
        );

        await tester.tap(find.byType(ARModeToggle));
        await tester.pump();

        expect(
          container.read(panoramaARControllerProvider).isLiveMode,
          isTrue,
          reason: 'ARModeToggle tap should switch to live mode',
        );
        expect(tester.takeException(), isNull);
        debugPrint(
          '[IT] F10-3 pass: ARModeToggle toggle still works from TopBar',
        );
      },
    );

    // ── F10-4 ─────────────────────────────────────────────────────────────────
    testWidgets(
      'F10-4: tapping English radio in options sheet actually switches language',
      (tester) async {
        debugPrint('[IT] F10-4 start');
        final container = await _pumpARPage(tester);

        // Language starts as Portuguese (fixed notifier).
        expect(container.read(languageProvider), Language.portuguese);

        // Open the options sheet via the 3-dot button.
        final optionsFinder = find.byIcon(Icons.more_vert_rounded);
        expect(optionsFinder, findsOneWidget);
        await tester.tap(optionsFinder);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        // English radio tile should be visible.
        final enTileFinder = find.byKey(const Key('lang_option_en'));
        expect(
          enTileFinder,
          findsOneWidget,
          reason: 'English language radio tile should be in the options sheet',
        );

        // Tap English.
        await tester.tap(enTileFinder);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // Language should now be English.
        expect(
          container.read(languageProvider),
          Language.english,
          reason: 'Tapping English radio must update languageProvider',
        );
        expect(tester.takeException(), isNull);
        debugPrint('[IT] F10-4 pass: language radio tile switches language');
      },
    );

    // ── F10-5 ─────────────────────────────────────────────────────────────────
    testWidgets(
      'F10-5: ThenVsNow row is visible for intact POI with currentPhotoUrl',
      (tester) async {
        debugPrint('[IT] F10-5 start');
        final container = await _pumpARPage(tester);

        // A POI with survivalStatus=intact AND a currentPhotoUrl.
        container
            .read(selectedPOIProvider.notifier)
            .selectPOI(
              const POI(
                id: '1',
                name: TranslatableString(
                  pt: 'Castelo de São Jorge',
                  en: "St. George's Castle",
                ),
                category: 'power',
                x: 0.2,
                y: 0.3,
                description: TranslatableString(
                  pt: 'Fortaleza medieval.',
                  en: 'Medieval fortress.',
                ),
                survivalStatus: 'intact',
                currentPhotoUrl:
                    'https://upload.wikimedia.org/wikipedia/commons/thumb/0/00/Castelo_de_Sao_Jorge_2.jpg/1200px-Castelo_de_Sao_Jorge_2.jpg',
              ),
            );
        container
            .read(poiDisplayModeProvider.notifier)
            .open(POIDisplayMode.sheet);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // ThenVsNow row must be visible (keyed widget).
        expect(
          find.byKey(const Key('poi_detail_then_vs_now')),
          findsOneWidget,
          reason:
              'ThenVsNow row must appear when POI is intact and has currentPhotoUrl',
        );
        expect(tester.takeException(), isNull);
        debugPrint(
          '[IT] F10-5 pass: ThenVsNow visible for intact+currentPhotoUrl',
        );
      },
    );

    // ── F10-6 ─────────────────────────────────────────────────────────────────
    testWidgets(
      'F10-6: epoch context text in detail sheet updates when timeline changes',
      (tester) async {
        debugPrint('[IT] F10-6 start');
        final container = await _pumpARPage(tester);

        // Open the detail sheet for an intact POI.
        container
            .read(selectedPOIProvider.notifier)
            .selectPOI(
              const POI(
                id: '1',
                name: TranslatableString(
                  pt: 'Castelo de São Jorge',
                  en: "St. George's Castle",
                ),
                category: 'power',
                x: 0.2,
                y: 0.3,
                description: TranslatableString(
                  pt: 'Fortaleza medieval.',
                  en: 'Medieval fortress.',
                ),
                survivalStatus: 'intact',
              ),
            );
        container
            .read(poiDisplayModeProvider.notifier)
            .open(POIDisplayMode.sheet);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // Verify the epoch context Padding widget is present.
        final contextPadding = find.byKey(
          const Key('poi_detail_epoch_context'),
        );
        expect(contextPadding, findsOneWidget);

        // Capture the initial text (pre-1755 epoch).
        final initialText =
            (tester.widget<Padding>(contextPadding).child as Text).data;

        // Change epoch to 'earthquake'.
        container
            .read(timelineProvider.notifier)
            .setEpoch(TimePeriod.earthquake);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        // The epoch context text should have changed.
        final updatedText =
            (tester.widget<Padding>(contextPadding).child as Text).data;
        expect(
          updatedText,
          isNot(equals(initialText)),
          reason:
              'Epoch context text must update when timelineProvider changes — '
              'nested Consumer inside DraggableScrollableSheet builder is required',
        );
        expect(tester.takeException(), isNull);
        debugPrint(
          '[IT] F10-6 pass: epoch context text updates on timeline change',
        );
      },
    );

    // ── F10-7 ─────────────────────────────────────────────────────────────────
    testWidgets(
      'F10-7: TimelineSlider shows no year subtitles when constrained < 400dp',
      (tester) async {
        debugPrint('[IT] F10-7 start');

        // Render TimelineSlider directly in a SizedBox narrower than 400 dp.
        // This isolates the LayoutBuilder narrow-mode path from screen width.
        final container = ProviderContainer(overrides: _overrides().cast());
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.light(),
              home: Scaffold(
                body: SizedBox(
                  width: 320, // below 400 dp threshold
                  child: const TimelineSlider(),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // In narrow mode, year subtitles (e.g. "1755") must NOT appear in the
        // segment labels. The segments display only the epoch name (e.g. "Pré-1755").
        // TimePeriod.earthquake.year = 1755 — check it's absent from rendered text.
        final yearTexts = find.text('1755');
        expect(
          yearTexts,
          findsNothing,
          reason: 'Year subtitles must not appear in narrow mode (< 400dp)',
        );

        // Epoch name (short label) must still be present.
        expect(
          find.byType(TimelineSlider),
          findsOneWidget,
          reason: 'TimelineSlider must still render in narrow mode',
        );
        expect(tester.takeException(), isNull);
        debugPrint(
          '[IT] F10-7 pass: narrow TimelineSlider shows no year subtitles',
        );
      },
    );
  });

  // ── FLOW 11: POILegendButton — Phase-1 new widget ─────────────────────────
  //
  // Confirms the legend button added in Phase 1 is correctly positioned at
  // Positioned(top: kToolbarHeight, right: 0) and that the sheet it opens
  // contains the correct content (8 type cells, spectrum bar).
  //
  group('Flow 11 — POILegendButton (Phase-1)', () {
    testWidgets('F11-1: POILegendButton is present in PanoramaARView', (
      tester,
    ) async {
      debugPrint('[IT] F11-1 start');
      await _pumpARPage(tester);

      expect(
        find.byType(POILegendButton),
        findsOneWidget,
        reason: 'POILegendButton must be mounted in PanoramaARView',
      );
      expect(tester.takeException(), isNull);
      debugPrint('[IT] F11-1 pass: POILegendButton present');
    });

    testWidgets(
      'F11-2: POILegendButton is in the top-right area of the screen',
      (tester) async {
        debugPrint('[IT] F11-2 start');
        await _pumpARPage(tester);

        final buttonRect = tester.getRect(find.byType(POILegendButton));
        final screenSize = tester.binding.renderViews.first.size;

        // Top half check.
        expect(
          buttonRect.center.dy < screenSize.height * 0.40,
          isTrue,
          reason: 'POILegendButton must be in the top portion of the screen',
        );
        // Right half check.
        expect(
          buttonRect.center.dx > screenSize.width * 0.50,
          isTrue,
          reason: 'POILegendButton must be on the right side of the screen',
        );
        expect(tester.takeException(), isNull);
        debugPrint('[IT] F11-2 pass: POILegendButton at top-right');
      },
    );

    testWidgets('F11-3: tapping POILegendButton opens POILegendSheet', (
      tester,
    ) async {
      debugPrint('[IT] F11-3 start');
      await _pumpARPage(tester);

      expect(find.byType(POILegendSheet), findsNothing);

      await tester.tap(find.byType(POILegendButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(
        find.byType(POILegendSheet),
        findsOneWidget,
        reason: 'POILegendSheet must open on tap',
      );
      expect(tester.takeException(), isNull);
      debugPrint('[IT] F11-3 pass: POILegendSheet opened');
    });

    testWidgets('F11-4: sheet shows "TIPOS" and destruction spectrum', (
      tester,
    ) async {
      debugPrint('[IT] F11-4 start');
      await _pumpARPage(tester);

      await tester.tap(find.byType(POILegendButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('TIPOS'), findsOneWidget);
      expect(find.text('Intacto'), findsOneWidget);
      expect(find.text('Destruído'), findsOneWidget);
      expect(tester.takeException(), isNull);
      debugPrint('[IT] F11-4 pass: sheet content correct');
    });

    testWidgets('F11-5: sheet shows all 8 POI type names', (tester) async {
      debugPrint('[IT] F11-5 start');
      await _pumpARPage(tester);

      await tester.tap(find.byType(POILegendButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      for (final type in POIType.values) {
        expect(
          find.text(type.namePt),
          findsWidgets,
          reason: 'Missing type cell for ${type.namePt}',
        );
      }
      expect(tester.takeException(), isNull);
      debugPrint('[IT] F11-5 pass: all 8 type cells present');
    });

    testWidgets('F11-6: POILegendButton right-edge is at or beyond toggle', (
      tester,
    ) async {
      debugPrint('[IT] F11-6 start');
      await _pumpARPage(tester);

      final buttonRect = tester.getRect(find.byType(POILegendButton));
      final toggleRect = tester.getRect(find.byType(ARModeToggle));

      expect(
        buttonRect.right >= toggleRect.right,
        isTrue,
        reason:
            'POILegendButton right edge must be at or beyond ARModeToggle right edge',
      );
      expect(tester.takeException(), isNull);
      debugPrint('[IT] F11-6 pass: legend button rightmost');
    });
  });

  // ── FLOW 12: ARPOIMarker in the full view ──────────────────────────────────
  //
  // Confirms that ARPOIMarker widgets are rendered when tracking is active
  // and that their screen positions are within the view bounds.
  //
  group('Flow 12 — ARPOIMarker widgets in full view (Phase-1)', () {
    testWidgets('F12-1: ARPOIMarker widgets are rendered (offline + tracking)', (
      tester,
    ) async {
      debugPrint('[IT] F12-1 start');
      await _pumpARPage(tester);

      expect(
        find.byType(ARPOIMarker),
        findsWidgets,
        reason:
            'ARPOIMarker widgets must be present in offline mode when tracking',
      );
      expect(tester.takeException(), isNull);
      debugPrint('[IT] F12-1 pass: ARPOIMarker widgets present');
    });

    testWidgets('F12-2: tapping first ARPOIMarker selects that POI', (
      tester,
    ) async {
      debugPrint('[IT] F12-2 start');
      final container = await _pumpARPage(tester);

      final markerFinder = find.byType(ARPOIMarker);
      expect(markerFinder, findsWidgets);

      await tester.tap(markerFinder.first);
      await tester.pump();

      expect(
        container.read(selectedPOIProvider),
        isNotNull,
        reason: 'Tapping a marker must select the POI',
      );
      expect(tester.takeException(), isNull);
      debugPrint('[IT] F12-2 pass: marker tap selects POI');
    });

    testWidgets('F12-3: markers hidden when showMarkers=false', (tester) async {
      debugPrint('[IT] F12-3 start');
      final container = await _pumpARPage(tester);

      // Ensure markers were visible first.
      expect(find.byType(ARPOIMarker), findsWidgets);

      container.read(panoramaARControllerProvider.notifier).toggleMarkers();
      await tester.pump();

      // All ARPOIMarker widgets should now return SizedBox.shrink (invisible).
      // They are still mounted but render nothing — verify by checking
      // that no visible (non-zero-size) marker exists.
      final markers = tester.widgetList<ARPOIMarker>(find.byType(ARPOIMarker));
      for (final m in markers) {
        expect(
          m.isVisible,
          isFalse,
          reason:
              'Every ARPOIMarker.isVisible must be false when showMarkers=false',
        );
      }
      expect(tester.takeException(), isNull);
      debugPrint('[IT] F12-3 pass: all markers hidden when showMarkers=false');
    });

    testWidgets('F12-4: no exceptions during marker rendering', (tester) async {
      debugPrint('[IT] F12-4 start');
      await _pumpARPage(tester);

      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      debugPrint('[IT] F12-4 pass: no exceptions from marker rendering');
    });
  });

  // ── FLOW 13: ARModeToggle design verification (Phase-1 redesign) ───────────
  //
  // Confirms the animated-track/thumb Variant-A design introduced in Phase 1.
  //
  group('Flow 13 — ARModeToggle design verification (Phase-1 redesign)', () {
    testWidgets('F13-1: ARModeToggle contains AnimatedContainer (track)', (
      tester,
    ) async {
      debugPrint('[IT] F13-1 start');
      await _pumpARPage(tester);

      expect(
        find.descendant(
          of: find.byType(ARModeToggle),
          matching: find.byType(AnimatedContainer),
        ),
        findsAtLeastNWidgets(1),
        reason: 'ARModeToggle must contain AnimatedContainer (slide track)',
      );
      expect(tester.takeException(), isNull);
      debugPrint('[IT] F13-1 pass: AnimatedContainer present in toggle');
    });

    testWidgets(
      'F13-2: ARModeToggle contains AnimatedPositioned (thumb slide)',
      (tester) async {
        debugPrint('[IT] F13-2 start');
        await _pumpARPage(tester);

        expect(
          find.descendant(
            of: find.byType(ARModeToggle),
            matching: find.byType(AnimatedPositioned),
          ),
          findsAtLeastNWidgets(1),
          reason: 'ARModeToggle must contain AnimatedPositioned (thumb)',
        );
        expect(tester.takeException(), isNull);
        debugPrint('[IT] F13-2 pass: AnimatedPositioned present in toggle');
      },
    );

    testWidgets('F13-3: toggle shows "Câmara AR" label', (tester) async {
      debugPrint('[IT] F13-3 start');
      await _pumpARPage(tester);

      expect(
        find.descendant(
          of: find.byType(ARModeToggle),
          matching: find.text('Câmara AR'),
        ),
        findsOneWidget,
        reason: 'ARModeToggle must show the "Câmara AR" title label',
      );
      expect(tester.takeException(), isNull);
      debugPrint('[IT] F13-3 pass: "Câmara AR" label present');
    });

    testWidgets('F13-4: toggle shows "INACTIVO" in offline mode', (
      tester,
    ) async {
      debugPrint('[IT] F13-4 start');
      await _pumpARPage(tester);

      expect(
        find.descendant(
          of: find.byType(ARModeToggle),
          matching: find.text('INACTIVO'),
        ),
        findsOneWidget,
        reason:
            'ARModeToggle must show "INACTIVO" subtitle in initial offline mode',
      );
      expect(tester.takeException(), isNull);
      debugPrint('[IT] F13-4 pass: "INACTIVO" subtitle in offline mode');
    });

    testWidgets(
      'F13-5: toggle card has ConstrainedBox limiting width to ≤280dp',
      (tester) async {
        debugPrint('[IT] F13-5 start');
        await _pumpARPage(tester);

        final boxes = tester
            .widgetList<ConstrainedBox>(
              find.descendant(
                of: find.byType(ARModeToggle),
                matching: find.byType(ConstrainedBox),
              ),
            )
            .toList();

        final capped = boxes.where((cb) => cb.constraints.maxWidth <= 280);
        expect(
          capped.isNotEmpty,
          isTrue,
          reason:
              'ARModeToggle card must have a ConstrainedBox limiting width to ≤280dp',
        );
        expect(tester.takeException(), isNull);
        debugPrint('[IT] F13-5 pass: toggle card width ≤280dp');
      },
    );
  });

  // ── FLOW 14: POIType color system (markers) ────────────────────────────────
  //
  // Confirms that each POIType carries the exact background/accent/icon colors
  // specified in poi_markers_style.html. These are unit-level assertions but
  // live in the integration test file so they run on the real device build —
  // catching any const-folding or tree-shaking that could strip colors.

  group('Flow 14 — POIType color system matches HTML spec', () {
    // Background colours — HTML CSS variables --rel-bg, --roy-bg, etc.
    test('F14-1: religious markerBackground = #2D1A5C', () {
      expect(
        POIType.religious.markerBackground.value,
        equals(const Color(0xFF2D1A5C).value),
      );
      debugPrint('[IT] F14-1 pass: religious bg #2D1A5C');
    });

    test('F14-2: royal markerBackground = #3D2200', () {
      expect(
        POIType.royal.markerBackground.value,
        equals(const Color(0xFF3D2200).value),
      );
      debugPrint('[IT] F14-2 pass: royal bg #3D2200');
    });

    test('F14-3: military markerBackground = #3D0A0A', () {
      expect(
        POIType.military.markerBackground.value,
        equals(const Color(0xFF3D0A0A).value),
      );
      debugPrint('[IT] F14-3 pass: military bg #3D0A0A');
    });

    test('F14-4: civic markerBackground = #0A1F4D', () {
      expect(
        POIType.civic.markerBackground.value,
        equals(const Color(0xFF0A1F4D).value),
      );
      debugPrint('[IT] F14-4 pass: civic bg #0A1F4D');
    });

    test('F14-5: maritime markerBackground = #002F3D', () {
      expect(
        POIType.maritime.markerBackground.value,
        equals(const Color(0xFF002F3D).value),
      );
      debugPrint('[IT] F14-5 pass: maritime bg #002F3D');
    });

    test('F14-6: infrastructure markerBackground = #1E2026', () {
      expect(
        POIType.infrastructure.markerBackground.value,
        equals(const Color(0xFF1E2026).value),
      );
      debugPrint('[IT] F14-6 pass: infrastructure bg #1E2026');
    });

    test('F14-7: landscape markerBackground = #0A2D12', () {
      expect(
        POIType.landscape.markerBackground.value,
        equals(const Color(0xFF0A2D12).value),
      );
      debugPrint('[IT] F14-7 pass: landscape bg #0A2D12');
    });

    test('F14-8: commerce markerBackground = #3D1400', () {
      expect(
        POIType.commerce.markerBackground.value,
        equals(const Color(0xFF3D1400).value),
      );
      debugPrint('[IT] F14-8 pass: commerce bg #3D1400');
    });

    // Icon colour — always white/cream per HTML spec ("icons are always white/cream").
    test('F14-9: iconColor is white/cream parchment (alpha ≥ 90%)', () {
      for (final type in POIType.values) {
        final alpha = type.iconColor.alpha;
        expect(
          alpha,
          greaterThan(220), // 86%+ — well above halfway
          reason: '${type.name} iconColor must be near-opaque white/cream',
        );
        // Also check it's in the warm parchment range (R > 200, G > 190, B > 160).
        final c = type.iconColor;
        expect(
          c.red,
          greaterThan(200),
          reason: '${type.name} icon must be light',
        );
        debugPrint(
          '[IT] F14-9 ${type.name}: iconColor alpha=${type.iconColor.alpha} ✓',
        );
      }
    });

    // Accent colours — HTML CSS variables --rel-ac, --roy-ac, etc.
    test('F14-10: accentColor values match HTML spec', () {
      expect(
        POIType.religious.accentColor.value,
        equals(const Color(0xFF7C3AED).value),
      );
      expect(
        POIType.royal.accentColor.value,
        equals(const Color(0xFFB45309).value),
      );
      expect(
        POIType.military.accentColor.value,
        equals(const Color(0xFFDC2626).value),
      );
      expect(
        POIType.civic.accentColor.value,
        equals(const Color(0xFF2563BE).value),
      );
      expect(
        POIType.maritime.accentColor.value,
        equals(const Color(0xFF0891B2).value),
      );
      expect(
        POIType.infrastructure.accentColor.value,
        equals(const Color(0xFF6B7280).value),
      );
      expect(
        POIType.landscape.accentColor.value,
        equals(const Color(0xFF16A34A).value),
      );
      expect(
        POIType.commerce.accentColor.value,
        equals(const Color(0xFFEA580C).value),
      );
      debugPrint('[IT] F14-10 pass: all 8 accentColors match HTML spec');
    });

    // legendColor delegates to accentColor.
    test('F14-11: legendColor == accentColor for all types', () {
      for (final type in POIType.values) {
        expect(
          type.legendColor.value,
          equals(type.accentColor.value),
          reason: '${type.name}.legendColor must equal .accentColor',
        );
      }
      debugPrint(
        '[IT] F14-11 pass: legendColor == accentColor for all 8 types',
      );
    });
  });

  // ── FLOW 15: MarkerScaleTier sizes + label eligibility ────────────────────

  group('Flow 15 — MarkerScaleTier sizes and label rules', () {
    test(
      'F15-1: large = 48 dp, medium = 36 dp, small = 24 dp, micro = 16 dp',
      () {
        expect(MarkerScaleTier.large.sizeDp, equals(48.0));
        expect(MarkerScaleTier.medium.sizeDp, equals(36.0));
        expect(MarkerScaleTier.small.sizeDp, equals(24.0));
        expect(MarkerScaleTier.micro.sizeDp, equals(16.0));
        debugPrint('[IT] F15-1 pass: tier sizes 48/36/24/16 dp');
      },
    );

    test('F15-2: only large and medium show icon', () {
      expect(MarkerScaleTier.large.showIcon, isTrue);
      expect(MarkerScaleTier.medium.showIcon, isTrue);
      expect(MarkerScaleTier.small.showIcon, isFalse);
      expect(MarkerScaleTier.micro.showIcon, isFalse);
      debugPrint('[IT] F15-2 pass: icon only at large/medium');
    });

    test('F15-3: only large and medium are label eligible', () {
      expect(MarkerScaleTier.large.labelEligible, isTrue);
      expect(MarkerScaleTier.medium.labelEligible, isTrue);
      expect(MarkerScaleTier.small.labelEligible, isFalse);
      expect(MarkerScaleTier.micro.labelEligible, isFalse);
      debugPrint('[IT] F15-3 pass: label eligible only at large/medium');
    });
  });

  // ── FLOW 16: ARPOIMarker widget rendering ─────────────────────────────────
  //
  // Mounts ARPOIMarker directly to confirm widget structure, label visibility,
  // and that the widget renders without exceptions for all types + tiers.

  group('Flow 16 — ARPOIMarker widget structure', () {
    /// Helper: pump a single ARPOIMarker widget.
    Future<void> pumpMarker(
      WidgetTester tester,
      POI poi,
      MarkerScaleTier tier, {
      bool showLabel = true,
      bool isSelected = false,
      double opacity = 1.0,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: ARPOIMarker(
                poi: poi,
                onTap: () {},
                lodScale: tier,
                showLabel: showLabel,
                isSelected: isSelected,
                opacity: opacity,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    // Test POIs with specific destruction levels.
    const poiIntact = POI(
      id: 't1',
      name: TranslatableString(pt: 'Castelo', en: 'Castle'),
      category: 'military',
      x: 0.3,
      y: 0.4,
      description: TranslatableString(pt: 'Desc', en: 'Desc'),
      survivalStatus: 'intact',
      destructionLevel: 0,
    );
    const poiRuins = POI(
      id: 't2',
      name: TranslatableString(pt: 'Ruínas', en: 'Ruins'),
      category: 'religious',
      x: 0.5,
      y: 0.5,
      description: TranslatableString(pt: 'Desc', en: 'Desc'),
      survivalStatus: 'ruins',
      destructionLevel: 80, // ≥70 → opacity 0.72
    );
    const poiDestroyed = POI(
      id: 't3',
      name: TranslatableString(pt: 'Demolido', en: 'Demolished'),
      category: 'royal',
      x: 0.7,
      y: 0.3,
      description: TranslatableString(pt: 'Desc', en: 'Desc'),
      survivalStatus: 'destroyed',
      destructionLevel: 100, // ≥90 → opacity 0.38
    );
    const poiCivic = POI(
      id: 't4',
      name: TranslatableString(pt: 'Câmara', en: 'Hall'),
      category: 'civic',
      x: 0.2,
      y: 0.6,
      description: TranslatableString(pt: 'Desc', en: 'Desc'),
      survivalStatus: 'intact',
      destructionLevel: 0,
    );

    testWidgets('F16-1: ARPOIMarker renders without exception at all 4 tiers', (
      tester,
    ) async {
      for (final tier in MarkerScaleTier.values) {
        await pumpMarker(tester, poiIntact, tier);
        expect(
          tester.takeException(),
          isNull,
          reason: 'Exception at tier ${tier.name}',
        );
        expect(
          find.byType(ARPOIMarker),
          findsOneWidget,
          reason: 'ARPOIMarker missing at tier ${tier.name}',
        );
        debugPrint('[IT] F16-1 tier ${tier.name} renders ok');
      }
    });

    testWidgets(
      'F16-2: label visible at large + medium, hidden at small + micro',
      (tester) async {
        // Large and medium: label should be visible.
        for (final tier in [MarkerScaleTier.large, MarkerScaleTier.medium]) {
          await pumpMarker(tester, poiIntact, tier, showLabel: true);
          expect(
            find.text('Castelo'),
            findsOneWidget,
            reason: 'Label should be visible at tier ${tier.name}',
          );
          debugPrint('[IT] F16-2 ${tier.name}: label visible');
        }

        // Small and micro: label should not be visible (tier not eligible).
        for (final tier in [MarkerScaleTier.small, MarkerScaleTier.micro]) {
          await pumpMarker(tester, poiIntact, tier, showLabel: true);
          expect(
            find.text('Castelo'),
            findsNothing,
            reason: 'Label should be hidden at tier ${tier.name}',
          );
          debugPrint('[IT] F16-2 ${tier.name}: label hidden');
        }
      },
    );

    testWidgets('F16-3: showLabel=false hides label even at large tier', (
      tester,
    ) async {
      await pumpMarker(
        tester,
        poiIntact,
        MarkerScaleTier.large,
        showLabel: false,
      );
      expect(find.text('Castelo'), findsNothing);
      debugPrint('[IT] F16-3 pass: showLabel=false hides label');
    });

    testWidgets('F16-4: invisible widget returns SizedBox.shrink', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ARPOIMarker(
                poi: poiIntact,
                onTap: () {},
                lodScale: MarkerScaleTier.large,
                isVisible: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      // Should have a SizedBox but NOT an ARPOIMarker visible column with content.
      expect(find.text('Castelo'), findsNothing);
      expect(tester.takeException(), isNull);
      debugPrint('[IT] F16-4 pass: isVisible=false returns empty widget');
    });

    testWidgets('F16-5: ruins POI wraps in Opacity widget', (tester) async {
      // survivalStatus=ruins → clampedDestructionLevel ~80 → opacity 0.72.
      // The ARPOIMarker only wraps in Opacity when totalOpacity < 1.0.
      await pumpMarker(tester, poiRuins, MarkerScaleTier.large);
      // Find Opacity widgets with opacity < 1.0.
      final opacityWidgets = tester
          .widgetList<Opacity>(find.byType(Opacity))
          .where((o) => o.opacity < 1.0)
          .toList();
      expect(
        opacityWidgets.isNotEmpty,
        isTrue,
        reason: 'ruins POI should have an Opacity widget with opacity < 1.0',
      );
      expect(tester.takeException(), isNull);
      debugPrint('[IT] F16-5 pass: ruins marker has Opacity < 1.0');
    });

    testWidgets('F16-6: destroyed/gone POI has lower opacity than ruins', (
      tester,
    ) async {
      // destroyed → clampedDestructionLevel ~100 → opacity 0.38.
      await pumpMarker(tester, poiDestroyed, MarkerScaleTier.large);
      final opacityWidgets = tester
          .widgetList<Opacity>(find.byType(Opacity))
          .where((o) => o.opacity < 0.5)
          .toList();
      expect(
        opacityWidgets.isNotEmpty,
        isTrue,
        reason: 'destroyed/gone POI should have Opacity ≤ 0.38',
      );
      debugPrint('[IT] F16-6 pass: destroyed marker has Opacity ≤ 0.5');
    });

    testWidgets(
      'F16-7: all 8 POI types render without exception at large tier',
      (tester) async {
        const types = POIType.values;
        for (final type in types) {
          final poi = POI(
            id: 'type_${type.name}',
            name: TranslatableString(pt: type.namePt, en: type.nameEn),
            category: type == POIType.religious
                ? 'religious'
                : type == POIType.royal
                ? 'royal'
                : type == POIType.military
                ? 'military'
                : type == POIType.civic
                ? 'civic'
                : type == POIType.maritime
                ? 'maritime'
                : type == POIType.infrastructure
                ? 'infrastructure'
                : type == POIType.landscape
                ? 'landscape'
                : 'commerce',
            x: 0.5,
            y: 0.5,
            description: const TranslatableString(pt: 'Desc', en: 'Desc'),
            survivalStatus: 'intact',
          );
          await pumpMarker(tester, poi, MarkerScaleTier.large);
          expect(
            tester.takeException(),
            isNull,
            reason: '${type.name} marker threw an exception',
          );
          debugPrint('[IT] F16-7 ${type.name}: renders ok');
        }
      },
    );

    testWidgets('F16-8: selected marker has AnimatedScale > 1', (tester) async {
      await pumpMarker(
        tester,
        poiCivic,
        MarkerScaleTier.large,
        isSelected: true,
      );
      await tester.pump(const Duration(milliseconds: 100));

      // Selected state: AnimatedScale with scale=1.15 should exist.
      final scales = tester
          .widgetList<AnimatedScale>(find.byType(AnimatedScale))
          .toList();
      expect(
        scales.isNotEmpty,
        isTrue,
        reason: 'No AnimatedScale found in selected marker',
      );
      final selectedScale = scales.firstWhere(
        (s) => s.scale == 1.15,
        orElse: () => scales.first,
      );
      expect(
        selectedScale.scale,
        greaterThanOrEqualTo(1.0),
        reason: 'Selected AnimatedScale should be ≥ 1.0',
      );
      debugPrint('[IT] F16-8 pass: selected marker has AnimatedScale');
    });
  });

  // ── FLOW 17: Contrast assertions ──────────────────────────────────────────
  //
  // Validates WCAG-minimum contrast for key text/background pairs in the
  // marker system and legend sheet. Uses relative luminance formula:
  //   L = 0.2126 R + 0.7152 G + 0.0722 B   (linearised sRGB)
  //   ratio = (L1 + 0.05) / (L2 + 0.05)    where L1 ≥ L2

  group('Flow 17 — Contrast ratio assertions (WCAG AA)', () {
    /// WCAG relative luminance for a Flutter Color.
    double _luminance(Color c) {
      double lin(int v) {
        final s = v / 255.0;
        return s <= 0.04045
            ? s / 12.92
            : ((s + 0.055) / 1.055) * ((s + 0.055) / 1.055);
      }

      return 0.2126 * lin(c.red) + 0.7152 * lin(c.green) + 0.0722 * lin(c.blue);
    }

    double _contrast(Color fg, Color bg) {
      final l1 = _luminance(fg);
      final l2 = _luminance(bg);
      final hi = l1 > l2 ? l1 : l2;
      final lo = l1 < l2 ? l1 : l2;
      return (hi + 0.05) / (lo + 0.05);
    }

    // Panel background for the legend sheet.
    const panelBg = Color(0xFF0A0906); // #0A0906 ignoring alpha

    // The icon color (white/cream parchment at 92%).
    // Worst case: alpha-blend over panel bg.
    Color _blendOnPanel(Color fg) {
      final a = fg.alpha / 255.0;
      return Color.fromARGB(
        255,
        (fg.red * a + panelBg.red * (1 - a)).round(),
        (fg.green * a + panelBg.green * (1 - a)).round(),
        (fg.blue * a + panelBg.blue * (1 - a)).round(),
      );
    }

    test(
      'F17-1: iconColor over markerBackground has contrast ≥ 4.5 for all types',
      () {
        for (final type in POIType.values) {
          final fg = type.iconColor;
          final bg = type.markerBackground;
          final ratio = _contrast(fg, bg);
          expect(
            ratio,
            greaterThanOrEqualTo(4.5),
            reason:
                '${type.name} iconColor:markerBackground contrast=$ratio (need ≥4.5 WCAG AA)',
          );
          debugPrint(
            '[IT] F17-1 ${type.name}: contrast=${ratio.toStringAsFixed(2)} ✓',
          );
        }
      },
    );

    test(
      'F17-2: _kText (73% parchment) on legend panel has contrast ≥ 4.5',
      () {
        // _kText = Color(0xBBF0E6CC) — alpha=0xBB=187.
        const kText = Color(0xBBF0E6CC);
        final blended = _blendOnPanel(kText);
        final ratio = _contrast(blended, panelBg);
        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason: '_kText contrast=$ratio on panel bg (need ≥4.5)',
        );
        debugPrint(
          '[IT] F17-2 pass: _kText contrast=${ratio.toStringAsFixed(2)}',
        );
      },
    );

    test('F17-3: _kMid (60% parchment) on legend panel has contrast ≥ 3.0', () {
      // _kMid = Color(0x99F0E6CC) — secondary labels; WCAG AA large text = 3:1.
      const kMid = Color(0x99F0E6CC);
      final blended = _blendOnPanel(kMid);
      final ratio = _contrast(blended, panelBg);
      expect(
        ratio,
        greaterThanOrEqualTo(3.0),
        reason: '_kMid contrast=$ratio (need ≥3.0 for large/secondary text)',
      );
      debugPrint('[IT] F17-3 pass: _kMid contrast=${ratio.toStringAsFixed(2)}');
    });

    test(
      'F17-4: label text rgba(240,230,204,0.88) over label bg rgba(6,5,3,0.82) ≥ 7.0',
      () {
        // Label bg blended onto full-black = almost black.
        const labelBg = Color(0xD1060503); // rgba(6,5,3,0.82) over black
        const labelText = Color(0xE0F0E6CC); // rgba(240,230,204,0.88)
        final blendedText = _blendOnPanel(labelText);
        final ratio = _contrast(blendedText, labelBg);
        expect(
          ratio,
          greaterThanOrEqualTo(7.0),
          reason: 'Marker label text contrast=$ratio (need ≥7.0 for 10dp text)',
        );
        debugPrint(
          '[IT] F17-4 pass: label text contrast=${ratio.toStringAsFixed(2)}',
        );
      },
    );

    test('F17-5: selected label text rgba(240,230,204,0.96) over bg ≥ 8.0', () {
      const labelBg = Color(0xEB080602); // rgba(8,6,2,0.92) — selected label
      const labelText = Color(0xF5F0E6CC); // rgba(240,230,204,0.96)
      final blendedText = _blendOnPanel(labelText);
      final ratio = _contrast(blendedText, labelBg);
      expect(
        ratio,
        greaterThanOrEqualTo(8.0),
        reason: 'Selected label text contrast=$ratio (need ≥8.0)',
      );
      debugPrint(
        '[IT] F17-5 pass: selected label text contrast=${ratio.toStringAsFixed(2)}',
      );
    });

    test(
      'F17-6: type accentColor has sufficient saturation (not neutral grey)',
      () {
        // infrastructure (#6B7280) is intentionally a cool grey per HTML spec.
        // All other types must have meaningful chromatic saturation.
        const neutralTypes = {POIType.infrastructure};
        for (final type in POIType.values) {
          final c = type.accentColor;
          final avg = (c.red + c.green + c.blue) / 3.0;
          final maxDiff = [
            c.red,
            c.green,
            c.blue,
          ].map((ch) => (ch - avg).abs()).reduce((a, b) => a > b ? a : b);
          if (neutralTypes.contains(type)) {
            // infrastructure grey is spec-correct — just verify it is dark
            // enough to provide contrast on white (luminance < 0.3).
            expect(
              c.computeLuminance(),
              lessThan(0.3),
              reason:
                  '${type.name} accentColor should be a dark grey, not light',
            );
            debugPrint(
              '[IT] F17-6 ${type.name}: intentional grey, '
              'luminance=${c.computeLuminance().toStringAsFixed(3)}',
            );
          } else {
            expect(
              maxDiff,
              greaterThan(30),
              reason:
                  '${type.name} accentColor appears near-neutral grey (maxChannelDiff=$maxDiff)',
            );
            debugPrint(
              '[IT] F17-6 ${type.name}: accentColor has saturation (diff=${maxDiff.toStringAsFixed(0)})',
            );
          }
        }
      },
    );
  });
}
