// =============================================================================
// PANORAMA DOMAIN — INTEGRATION TESTS
// =============================================================================
//
// End-to-end tests for PanoramaARPage / PanoramaARView.
//
// Uses MockImageFrameProvider for both offline and live providers so no real
// camera or AR hardware is required during test runs.
//
// Journeys covered:
//
//   Journey 1: Home → Navigate to Panorama
//     • Tap CTA button on HomePage
//     • Assert PanoramaARPage / PanoramaARView is visible
//
//   Journey 2: AR Mode Toggle
//     • panoramaARControllerProvider starts in offline mode (isLiveMode=false)
//     • setLiveMode(true) switches to live mode
//     • setLiveMode(false) switches back to offline
//
//   Journey 3: Marker Visibility Toggle
//     • showMarkers starts true
//     • toggleMarkers() flips to false, then back to true
//
//   Journey 4: POI Selection State
//     • selectedPOI starts null
//     • selectPOI(poi) stores the POI via selectedPOIProvider
//     • selectPOI(null) resets to null
//
//   Journey 5: Tracking state gate
//     • Stub controller starts in tracking state with test POIs pre-seeded
//
//   Journey 6: Category filter (REMOVED — filterByCategory deleted in Session 7A)
//
//   Journey 7: Error overlay
//     • When trackingState=error and errorMessage != null, error overlay shown
//     • error_outline icon is rendered in PanoramaARView
//     • When trackingState != error, error overlay is absent
//
//   Journey 8: Marker tap interaction
//     • With stub controller seeded with POIs and tracking state
//     • ARPOIMarker widgets are rendered in the offline view
//     • Tapping first marker calls selectPOI → selectedPOI becomes non-null
//
//   Journey 9: AR-unavailable graceful fallback
//     • arAvailabilityProvider overridden to ArAvailability.unavailable
//     • PanoramaARView in live mode shows ARNotAvailableWidget (no spinner)
//     • ARNotAvailableWidget contains the CTA "Explorar Panorama Offline"
//     • Tapping the CTA calls setLiveMode(false) → controller switches to offline
//     • arAvailabilityProvider overridden to ArAvailability.available
//       → ARNotAvailableWidget is absent in live mode
//
// Run with:
//   flutter test lib/domains/panorama/test/integration/panorama_flow_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:grande_panorama_ar/ar_core/implementations/mock/mock_image_frame_provider.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_tracking_state.dart';
import 'package:grande_panorama_ar/ar_core/viewport/viewport_state.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/domains/home/pages/home_page.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/controllers/panorama_ar_controller.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/controllers/panorama_ar_state.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/providers/panorama_ar_providers.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/ar_poi_marker.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/panorama_ar_view.dart';
import 'package:grande_panorama_ar/domains/panorama/models/poi.dart';
import 'package:grande_panorama_ar/domains/panorama/pages/panorama_ar_page.dart';
import 'package:grande_panorama_ar/domains/panorama/providers/panorama_providers.dart';
import 'package:grande_panorama_ar/domains/panorama/services/poi_visibility_service.dart';
import 'package:grande_panorama_ar/domains/timeline/models/time_period.dart';
import 'package:grande_panorama_ar/navigation/histConfig/history_provider.dart';
import 'package:grande_panorama_ar/navigation/histConfig/is_navigating_provider.dart';
import 'package:grande_panorama_ar/navigation/histConfig/route_observer.dart';
import 'package:grande_panorama_ar/navigation/navConfig/current_route_provider.dart';
import 'package:grande_panorama_ar/utils/i18n/models/language.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';
import 'package:grande_panorama_ar/utils/i18n/providers/language_provider.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_availability.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/ar_not_available_widget.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

// =============================================================================
// TEST FIXTURES
// =============================================================================

/// Minimal in-memory POI list — 2 power, 1 religious, 1 civil.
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
    description: TranslatableString(pt: 'Fortaleza.', en: 'Fortress.'),
    survivalStatus: 'intact',
  ),
  const POI(
    id: '2',
    name: TranslatableString(pt: 'Palácio Real', en: 'Royal Palace'),
    category: 'power',
    x: 0.5,
    y: 0.4,
    description: TranslatableString(pt: 'Palácio.', en: 'Palace.'),
    survivalStatus: 'destroyed',
  ),
  const POI(
    id: '3',
    name: TranslatableString(pt: 'Sé de Lisboa', en: 'Lisbon Cathedral'),
    category: 'religious',
    x: 0.7,
    y: 0.6,
    description: TranslatableString(pt: 'Catedral.', en: 'Cathedral.'),
    survivalStatus: 'intact',
  ),
  const POI(
    id: '4',
    name: TranslatableString(pt: 'Câmara Municipal', en: 'City Hall'),
    category: 'civil',
    x: 0.4,
    y: 0.5,
    description: TranslatableString(pt: 'Câmara.', en: 'Town hall.'),
    survivalStatus: 'intact',
  ),
];

// =============================================================================
// HELPERS
// =============================================================================

/// Fixed-language notifier — no SharedPreferences needed.
class _FixedPortugueseNotifier extends LanguageNotifier {
  @override
  Language build() => Language.portuguese;
}

/// A [PanoramaARController] stub that starts with a fully-loaded tracking
/// state and [_testPOIs] pre-seeded, WITHOUT running the real async
/// initialization (no real AR session, no real POI JSON loading).
///
/// This keeps integration tests hermetic and fast while still exercising the
/// real controller API (setLiveMode, toggleMarkers).
class _StubARController extends PanoramaARController {
  @override
  PanoramaARState build() {
    // Skip real _initialize() — return ready state immediately.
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

/// A [PanoramaARController] stub that starts in error state with a message.
/// Used to test the error overlay in PanoramaARView.
class _ErrorStubController extends PanoramaARController {
  @override
  PanoramaARState build() => const PanoramaARState(
    trackingState: ARTrackingState.error,
    errorMessage: 'Test AR error',
  );
}

/// A [PanoramaARController] stub that starts in LIVE mode with tracking state.
/// Used by Journey 9 to verify the AR-unavailable fallback UI.
class _LiveStubController extends PanoramaARController {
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
      isLiveMode: true,
    );
  }
}

/// Provider overrides shared by every test:
///   - language fixed to Portuguese
///   - both frame providers replaced with [MockImageFrameProvider]
///   - AR controller replaced with [_StubARController]
// ignore: prefer_typing_uninitialized_variables
List<dynamic> _overrides() {
  return [
    languageProvider.overrideWith(_FixedPortugueseNotifier.new),
    offlineFrameProviderProvider.overrideWithValue(MockImageFrameProvider()),
    liveFrameProviderProvider.overrideWithValue(MockImageFrameProvider()),
    panoramaARControllerProvider.overrideWith(_StubARController.new),
  ];
}

/// Builds a real GoRouter with both [HomePage] ('/') and [PanoramaARPage]
/// ('/panorama'), including the same history/observer wiring as production.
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
      GoRoute(path: '/', builder: (context, state) => const HomePage()),
      GoRoute(
        path: '/panorama',
        builder: (context, state) => const PanoramaARPage(),
      ),
    ],
  );
}

/// Pumps the full two-page app and drains all startup timers
/// (hero fade + card stagger + CTA pulse on HomePage, longest ≈ 800 ms).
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

  await tester.pump(); // Frame 1: initial build
  await tester.pump(); // Frame 2: postFrameCallback / LayoutManager init
  await tester.pump(const Duration(milliseconds: 950)); // Drain HomePage timers

  return container;
}

/// Navigate from [HomePage] to [PanoramaARPage] via the hero card.
Future<ProviderContainer> _pumpARPage(WidgetTester tester) async {
  final container = await _pumpApp(tester);

  // Tap "Escanear Azulejos" text in the hero AR card to navigate to /panorama.
  await tester.tap(find.text('Escanear Azulejos'));
  await tester.pump(); // GoRouter frame 1
  await tester.pump(); // GoRouter frame 2
  // Drain RevealAnimation timers on PanoramaARPage (r1 = 100ms delay + 550ms animation)
  await tester.pump(const Duration(milliseconds: 700));

  return container;
}

// =============================================================================
// JOURNEY 1 — Home → Navigate to Panorama
// =============================================================================

void main() {
  group('Integration — Journey 1: Home → Panorama navigation', () {
    testWidgets('HomePage is shown on app start', (tester) async {
      await _pumpApp(tester);
      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('tapping hero card navigates to PanoramaARPage', (
      tester,
    ) async {
      await _pumpApp(tester);

      await tester.tap(find.text('Escanear Azulejos'));
      await tester.pump();
      await tester.pump();
      // Drain RevealAnimation timers on PanoramaARPage (r1 = 100ms + 550ms animation)
      await tester.pump(const Duration(milliseconds: 700));

      expect(find.byType(PanoramaARPage), findsOneWidget);
    });

    testWidgets('PanoramaARView is rendered after navigation', (tester) async {
      await _pumpARPage(tester);
      expect(find.byType(PanoramaARView), findsOneWidget);
    });

    testWidgets('PanoramaTopBar is rendered after navigation', (tester) async {
      await _pumpARPage(tester);
      // Phase 1 chrome: custom PanoramaTopBar replaces AppBar — no title text.
      // Verify the back button (arrow_back_ios_new_rounded) is present instead.
      expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsOneWidget);
    });
  });

  // ===========================================================================
  // JOURNEY 2 — AR Mode Toggle
  // ===========================================================================

  group('Integration — Journey 2: AR mode toggle', () {
    testWidgets('controller starts in offline mode (isLiveMode = false)', (
      tester,
    ) async {
      final container = await _pumpARPage(tester);
      expect(container.read(panoramaARControllerProvider).isLiveMode, isFalse);
    });

    testWidgets('setLiveMode(true) switches controller to live mode', (
      tester,
    ) async {
      final container = await _pumpARPage(tester);

      container.read(panoramaARControllerProvider.notifier).setLiveMode(true);
      await tester.pump();

      expect(container.read(panoramaARControllerProvider).isLiveMode, isTrue);
    });

    testWidgets('setLiveMode(false) switches controller back to offline', (
      tester,
    ) async {
      final container = await _pumpARPage(tester);

      container.read(panoramaARControllerProvider.notifier).setLiveMode(true);
      await tester.pump();
      container.read(panoramaARControllerProvider.notifier).setLiveMode(false);
      await tester.pump();

      expect(container.read(panoramaARControllerProvider).isLiveMode, isFalse);
    });

    testWidgets('setLiveMode with same value is a no-op', (tester) async {
      final container = await _pumpARPage(tester);

      // Already offline — calling setLiveMode(false) must not change state.
      final before = container.read(panoramaARControllerProvider);
      container.read(panoramaARControllerProvider.notifier).setLiveMode(false);
      await tester.pump();
      final after = container.read(panoramaARControllerProvider);

      expect(after.isLiveMode, isFalse);
      expect(identical(before, after), isTrue);
    });
  });

  // ===========================================================================
  // JOURNEY 3 — Marker Visibility Toggle
  // ===========================================================================

  group('Integration — Journey 3: Marker visibility toggle', () {
    testWidgets('showMarkers starts true', (tester) async {
      final container = await _pumpARPage(tester);
      expect(container.read(panoramaARControllerProvider).showMarkers, isTrue);
    });

    testWidgets('toggleMarkers() flips showMarkers to false', (tester) async {
      final container = await _pumpARPage(tester);

      container.read(panoramaARControllerProvider.notifier).toggleMarkers();
      await tester.pump();

      expect(container.read(panoramaARControllerProvider).showMarkers, isFalse);
    });

    testWidgets('toggleMarkers() twice returns to true', (tester) async {
      final container = await _pumpARPage(tester);

      container.read(panoramaARControllerProvider.notifier).toggleMarkers();
      container.read(panoramaARControllerProvider.notifier).toggleMarkers();
      await tester.pump();

      expect(container.read(panoramaARControllerProvider).showMarkers, isTrue);
    });

    testWidgets('showMarkers state is true on initial load', (tester) async {
      final container = await _pumpARPage(tester);
      // Phase 1: marker visibility is controlled via provider; the AppBar
      // visibility button has been removed in favour of the ARModeToggle pill.
      // Verify state directly instead of inspecting a removed widget.
      expect(
        container.read(panoramaARControllerProvider).showMarkers,
        isTrue,
        reason: 'showMarkers must start true on initial load',
      );
    });
  });

  // ===========================================================================
  // JOURNEY 4 — POI Selection State
  // ===========================================================================

  group('Integration — Journey 4: POI selection', () {
    testWidgets('selectedPOI starts null', (tester) async {
      final container = await _pumpARPage(tester);
      expect(container.read(selectedPOIProvider), isNull);
    });

    testWidgets('selectPOI(poi) stores the POI via selectedPOIProvider', (
      tester,
    ) async {
      final container = await _pumpARPage(tester);

      container.read(selectedPOIProvider.notifier).selectPOI(_testPOIs.first);
      await tester.pump();

      expect(container.read(selectedPOIProvider), _testPOIs.first);
    });

    testWidgets('selectPOI(null) resets selectedPOI to null', (tester) async {
      final container = await _pumpARPage(tester);

      container.read(selectedPOIProvider.notifier).selectPOI(_testPOIs.first);
      await tester.pump();

      container.read(selectedPOIProvider.notifier).selectPOI(null);
      await tester.pump();

      expect(container.read(selectedPOIProvider), isNull);
    });
  });

  // ===========================================================================
  // JOURNEY 5 — Tracking State Gate
  // ===========================================================================

  group('Integration — Journey 5: Tracking state gate', () {
    testWidgets('stub controller starts in tracking state', (tester) async {
      final container = await _pumpARPage(tester);
      expect(
        container.read(panoramaARControllerProvider).trackingState,
        ARTrackingState.tracking,
      );
    });

    testWidgets('allPOIs is pre-seeded with 4 test fixtures', (tester) async {
      final container = await _pumpARPage(tester);
      expect(container.read(panoramaARControllerProvider).allPOIs, _testPOIs);
      expect(container.read(panoramaARControllerProvider).allPOIs.length, 4);
    });
  });

  // ===========================================================================
  // JOURNEY 7 — Error Overlay
  // ===========================================================================

  group('Integration — Journey 7: Error overlay', () {
    testWidgets(
      'error overlay is shown when trackingState=error + errorMessage set',
      (tester) async {
        // Use a stub that returns error state directly.
        final container = ProviderContainer(
          overrides: [
            languageProvider.overrideWith(_FixedPortugueseNotifier.new),
            offlineFrameProviderProvider.overrideWithValue(
              MockImageFrameProvider(),
            ),
            liveFrameProviderProvider.overrideWithValue(
              MockImageFrameProvider(),
            ),
            panoramaARControllerProvider.overrideWith(
              () => _ErrorStubController(),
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
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // error_outline icon must be present.
        expect(find.byIcon(Icons.error_outline), findsOneWidget);
      },
    );

    testWidgets('error overlay is absent when trackingState=tracking', (
      tester,
    ) async {
      await _pumpARPage(tester);
      // Stub returns tracking state — no error overlay.
      expect(find.byIcon(Icons.error_outline), findsNothing);
    });
  });

  // ===========================================================================
  // JOURNEY 8 — Marker Tap Interaction
  // ===========================================================================

  group('Integration — Journey 8: Marker tap interaction', () {
    // Journey 8 mounts PanoramaARView directly (no GoRouter overhead) and
    // does NOT override offlineFrameProviderProvider so the real
    // StaticImageFrameProvider is used — that satisfies the
    // `frameProvider is StaticImageFrameProvider` check in the view and
    // causes ARPOIMarker widgets to be built in offline mode.
    Future<ProviderContainer> pumpARViewDirect(WidgetTester tester) async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      final container = ProviderContainer(
        overrides: [
          languageProvider.overrideWith(_FixedPortugueseNotifier.new),
          // offlineFrameProviderProvider intentionally NOT overridden →
          // real StaticImageFrameProvider used for the is-check in the view.
          liveFrameProviderProvider.overrideWithValue(MockImageFrameProvider()),
          panoramaARControllerProvider.overrideWith(_StubARController.new),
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
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      return container;
    }

    testWidgets(
      'ARPOIMarker widgets are rendered in offline view when tracking',
      (tester) async {
        await pumpARViewDirect(tester);
        // In offline mode + tracking, one ARPOIMarker per POI.
        expect(
          find.byType(ARPOIMarker),
          findsNWidgets(_testPOIs.length),
          reason: 'Each POI must produce one ARPOIMarker in offline mode',
        );
      },
    );

    testWidgets(
      'tapping first marker calls selectPOI → selectedPOI is non-null',
      (tester) async {
        final container = await pumpARViewDirect(tester);

        await tester.tap(find.byType(ARPOIMarker).first);
        await tester.pump();

        // The tap handler now uses selectedPOIProvider (not the AR controller).
        expect(
          container.read(selectedPOIProvider),
          isNotNull,
          reason: 'Tapping a marker must select the corresponding POI',
        );

        // Drain the 1200 ms Future.delayed from _startSelectedAnimations
        // (ring-2 pulse delay) so the test exits with no pending timers.
        await tester.pump(const Duration(milliseconds: 1300));
      },
    );

    testWidgets('tapping first marker selects the correct POI id', (
      tester,
    ) async {
      final container = await pumpARViewDirect(tester);

      await tester.tap(find.byType(ARPOIMarker).first);
      await tester.pump();

      // The tap handler now uses selectedPOIProvider (not the AR controller).
      final selected = container.read(selectedPOIProvider);
      // The ARPOIMarkers are built from allPOIs in order → first = id '1'.
      expect(selected?.id, _testPOIs.first.id);
      // Drain the 1200 ms Future.delayed from _startSelectedAnimations.
      await tester.pump(const Duration(milliseconds: 1300));
    });
  });

  // ===========================================================================
  // JOURNEY 9 — AR-Unavailable Graceful Fallback
  // ===========================================================================

  group('Integration — Journey 9: AR-unavailable graceful fallback', () {
    // Helper: mounts PanoramaARView directly with a live-mode stub controller.
    // [availability] is injected via arAvailabilityProvider override so no
    // real ARCore channel is touched.
    Future<ProviderContainer> pumpLiveViewWithAvailability(
      WidgetTester tester, {
      required ArAvailability availability,
    }) async {
      final container = ProviderContainer(
        overrides: [
          languageProvider.overrideWith(_FixedPortugueseNotifier.new),
          offlineFrameProviderProvider.overrideWithValue(
            MockImageFrameProvider(),
          ),
          liveFrameProviderProvider.overrideWithValue(MockImageFrameProvider()),
          panoramaARControllerProvider.overrideWith(_LiveStubController.new),
          arAvailabilityProvider.overrideWith((_) async => availability),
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
      // Pump once for layout, once more to let FutureProvider resolve.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      return container;
    }

    testWidgets('live mode + unavailable: ARNotAvailableWidget is shown', (
      tester,
    ) async {
      await pumpLiveViewWithAvailability(
        tester,
        availability: ArAvailability.unavailable,
      );

      expect(
        find.byType(ARNotAvailableWidget),
        findsOneWidget,
        reason:
            'When ARCore is unavailable, ARNotAvailableWidget must be visible '
            'in live mode',
      );
    });

    testWidgets(
      'live mode + unavailable: CTA button is present with correct label',
      (tester) async {
        await pumpLiveViewWithAvailability(
          tester,
          availability: ArAvailability.unavailable,
        );

        expect(
          find.text('Explorar Panorama Offline'),
          findsOneWidget,
          reason:
              'CTA button must display the Portuguese offline-panorama label',
        );
      },
    );

    testWidgets(
      'live mode + unavailable: tapping CTA switches controller to offline',
      (tester) async {
        final container = await pumpLiveViewWithAvailability(
          tester,
          availability: ArAvailability.unavailable,
        );

        await tester.tap(find.text('Explorar Panorama Offline'));
        await tester.pump();

        expect(
          container.read(panoramaARControllerProvider).isLiveMode,
          isFalse,
          reason:
              'Tapping the CTA must call setLiveMode(false) on the controller',
        );
      },
    );

    testWidgets('live mode + available: ARNotAvailableWidget is absent', (
      tester,
    ) async {
      await pumpLiveViewWithAvailability(
        tester,
        availability: ArAvailability.available,
      );

      expect(
        find.byType(ARNotAvailableWidget),
        findsNothing,
        reason:
            'When ARCore is available, ARNotAvailableWidget must NOT appear',
      );
    });
  });
}
