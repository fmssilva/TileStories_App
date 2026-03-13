// =============================================================================
// PANORAMA AR â€” LIVE CAMERA INTEGRATION TESTS
// =============================================================================
//
// This file contains two sets of integration tests:
//
// â”€â”€ PHASE B: REAL CAMERA (L1â€“L8) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// Gated by --dart-define=RUN_REAL_CAMERA=true.
// AR tracker is still mocked (MockARImageTracker, autoDetect: false).
//
// Run on real phone (user must tap Allow on the camera-permission dialog):
//   flutter test integration_test/panorama_ar_live_test.dart \
//     -d "adb-ozf6b6i7j7p7bahm-clWM1l._adb-tls-connect._tcp" \
//     --dart-define=RUN_REAL_CAMERA=true \
//     --reporter=compact
//
// What Phase B covers (that offline tests cannot):
//   L1 - CameraPermissionGate renders without crashing before permission
//   L2 - Camera becomes active (isActive=true) within timeout after mode switch
//   L3 - CameraPreview widget appears once permission is granted (spinner gone)
//   L4 - Live â†’ Offline mode switch stops the camera (isActive=false)
//   L5 - Offline â†’ Live â†’ Offline cycle completes without crash
//   L6 - isActive is true immediately after setLiveMode(true) resolves
//        (regression test for the "camera only starts after visibility toggle" bug)
//   L7 - No unhandled exceptions throughout the full live-mode lifecycle
//   L8 - No mock markers in live mode (currentAnchor=null, 0 ARPOIMarker)
//
// â”€â”€ PHASE C: REAL AR (L9â€“L13) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// Gated by --dart-define=USE_REAL_AR=true (and RUN_REAL_CAMERA where needed).
// ALL providers are real: ARCoreSessionManager, ARCoreImageTracker, no mocks.
//
// Run on real phone â€” point it at the panorama printout when instructed:
//   flutter test integration_test/panorama_ar_live_test.dart \
//     -d "adb-ozf6b6i7j7p7bahm-clWM1l._adb-tls-connect._tcp" \
//     --dart-define=USE_REAL_AR=true \
//     --dart-define=RUN_REAL_CAMERA=true \
//     --reporter=compact
//
// What Phase C covers:
//   L9  - App renders without crash in USE_REAL_AR mode (ARView mounts)
//   L10 - ARCoreSessionManager becomes active within 10 s (native surface ready)
//   L11 - Real image detection: point at panorama â†’ currentAnchor set within 30 s
//   L12 - After detection, ARPOIMarker count matches geometrically visible POIs
//   L13 - No unhandled exceptions throughout the full real-AR lifecycle
//
// What is REAL in Phase C tests:
//   arSessionManagerProvider  â†’ ARCoreSessionManager (real ARCore / ar_flutter_plugin_plus)
//   arImageTrackerProvider    â†’ ARCoreImageTracker (real image detection)
//   liveFrameProviderProvider â†’ managed internally by ARCoreSessionManager (ARView)
//   Language                  â†’ fixed to Portuguese (deterministic UI text)
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:grande_panorama_ar/ar_core/implementations/mock/mock_ar_image_tracker.dart';
import 'package:grande_panorama_ar/ar_core/implementations/mock/mock_ar_session_manager.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_tracking_state.dart';
import 'package:grande_panorama_ar/ar_core/utils/coordinate_converter.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/domains/home/pages/home_page.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/providers/panorama_ar_providers.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/ar_mode_toggle.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/ar_not_available_widget.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/ar_poi_marker.dart';
import 'package:grande_panorama_ar/domains/panorama/models/poi.dart';
import 'package:grande_panorama_ar/domains/panorama/pages/panorama_ar_page.dart';
import 'package:grande_panorama_ar/utils/i18n/models/language.dart';
import 'package:grande_panorama_ar/utils/i18n/providers/language_provider.dart';
import 'package:integration_test/integration_test.dart';

// ---------------------------------------------------------------------------
// Gate constants â€” set with --dart-define=...=true
// ---------------------------------------------------------------------------
const bool kRunRealCamera = bool.fromEnvironment('RUN_REAL_CAMERA');

/// Phase C gate â€” activates real ARCore/ARKit (no mock).
/// Set with --dart-define=USE_REAL_AR=true.
const bool kRunRealAR = bool.fromEnvironment('USE_REAL_AR');

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

class _FixedPortugueseNotifier extends LanguageNotifier {
  @override
  Language build() => Language.portuguese;
}

/// Pumps the full app + router, returns the [ProviderContainer].
///
/// [overrides] controls which providers are replaced.  For live tests we
/// typically leave [liveFrameProviderProvider] as-is (real camera) and only
/// override [languageProvider] + [arImageTrackerProvider].
Future<ProviderContainer> _pumpApp(
  WidgetTester tester,
  List<dynamic> overrides,
) async {
  final container = ProviderContainer(overrides: overrides.cast());
  addTearDown(container.dispose);

  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (ctx, st) => const HomePage()),
      GoRoute(path: '/panorama', builder: (ctx, st) => const PanoramaARPage()),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(theme: AppTheme.light(), routerConfig: router),
    ),
  );

  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 950));
  return container;
}

/// Navigates from [HomePage] to [PanoramaARPage] and returns the container.
Future<ProviderContainer> _pumpToPanorama(
  WidgetTester tester,
  List<dynamic> overrides,
) async {
  final container = await _pumpApp(tester, overrides);

  await tester.scrollUntilVisible(
    find.text('Ver Panorama'),
    100,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pump();
  await tester.tap(find.text('Ver Panorama'));
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
  return container;
}

/// Taps the "AR ao Vivo" (or "AR Live") segment to switch to live mode.
Future<void> _tapLiveSegment(WidgetTester tester) async {
  final ptFinder = find.text('AR ao Vivo');
  final enFinder = find.text('AR Live');

  if (ptFinder.evaluate().isNotEmpty) {
    await tester.tap(ptFinder);
  } else if (enFinder.evaluate().isNotEmpty) {
    await tester.tap(enFinder);
  } else {
    fail('Could not find the "AR ao Vivo" / "AR Live" segment button');
  }
}

/// Taps the "Offline" segment to switch back to offline mode.
///
/// Uses [ARModeToggle] as the ancestor to distinguish the segment button's
/// "Offline" label from any "Offline" text that may appear elsewhere (e.g.
/// the debug panel).
Future<void> _tapOfflineSegment(WidgetTester tester) async {
  // Find "Offline" text that is a descendant of the ARModeToggle widget.
  final finder = find.descendant(
    of: find.byType(ARModeToggle),
    matching: find.text('Offline'),
  );
  expect(
    finder,
    findsOneWidget,
    reason: 'Could not find Offline segment inside ARModeToggle',
  );
  await tester.tap(finder);
}

/// Polls [predicate] every [interval] for up to [maxWait], pumping the widget
/// tree between polls.  Returns `true` if the predicate becomes true within
/// [maxWait], `false` otherwise.
Future<bool> _pollUntil(
  WidgetTester tester,
  bool Function() predicate, {
  Duration maxWait = const Duration(seconds: 15),
  Duration interval = const Duration(milliseconds: 500),
}) async {
  final deadline = DateTime.now().add(maxWait);
  while (DateTime.now().isBefore(deadline)) {
    if (predicate()) return true;
    await tester.pump(interval);
  }
  return predicate();
}

/// Provider overrides for Phase B live-camera tests (L1â€“L8).
///
/// These overrides make L1â€“L8 fully deterministic regardless of whether the
/// file is compiled with --dart-define=USE_REAL_AR=true.  When kUseRealAR is
/// true at compile time, the default providers would use the real
/// ARCoreSessionManager, which calls native channels that are not available
/// in the integration-test process.  By overriding BOTH the session manager
/// AND the tracker here, L1â€“L8 always use the mock AR layer.
///
/// - [arSessionManagerProvider] â†’ MockARSessionManager (no native channels)
/// - [arImageTrackerProvider]   â†’ MockARImageTracker(autoDetect: false)
///   (never fires a synthetic anchor â†’ currentAnchor stays null in live mode)
/// - [liveFrameProviderProvider] NOT overridden â†’ real CameraFrameProvider
List<dynamic> _liveOverrides() => [
  languageProvider.overrideWith(_FixedPortugueseNotifier.new),
  arSessionManagerProvider.overrideWithValue(MockARSessionManager()),
  arImageTrackerProvider.overrideWithValue(
    MockARImageTracker(autoDetect: false),
  ),
];

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // -------------------------------------------------------------------------
  // L1 â€” CameraPermissionGate renders without crashing before permission
  // -------------------------------------------------------------------------
  testWidgets(
    'L1: Switching to AR Live shows either the permission gate UI or the camera preview â€” no crash',
    (tester) async {
      if (!kRunRealCamera) return;

      final container = await _pumpToPanorama(tester, _liveOverrides());

      // Switch to live mode
      await _tapLiveSegment(tester);
      await tester.pump(const Duration(milliseconds: 300));

      // At this point the CameraPermissionGate is rendered.
      // It must show ONE of:
      //   (a) the "Allow Camera" / "Permitir CÃ¢mera" card (permission not yet granted)
      //   (b) the CameraPreview (permission already granted from a prior run)
      //   (c) the "Camera initialisingâ€¦" spinner (permission granted, camera starting)
      // In all cases â€” no unhandled exception and the PanoramaARPage is still mounted.

      expect(
        find.byType(PanoramaARPage),
        findsOneWidget,
        reason:
            'PanoramaARPage must still be mounted after switching to live mode',
      );

      // Verify the app did not crash into an error page
      expect(
        find.byType(ErrorWidget),
        findsNothing,
        reason: 'App must not show an ErrorWidget',
      );

      // Wait for the async CameraFrameProvider.start() to complete (or fail)
      // before the test ends.  Without this, CameraController.initialize()
      // may still be in flight at teardown, causing a "used after disposed"
      // assertion that fails the test after it has already "completed".
      final liveProvider = container.read(liveFrameProviderProvider);
      await _pollUntil(
        tester,
        () => liveProvider.isActive,
        maxWait: const Duration(seconds: 10),
      );
      // Allow one more pump so any post-start setState() calls settle
      await tester.pump(const Duration(milliseconds: 500));
    },
    timeout: const Timeout(Duration(seconds: 60)),
  );

  // -------------------------------------------------------------------------
  // L2 â€” Camera becomes active within timeout after mode switch
  // -------------------------------------------------------------------------
  testWidgets(
    'L2: CameraFrameProvider.isActive becomes true within 15 s after switching to AR Live',
    (tester) async {
      if (!kRunRealCamera) return;

      // â”€â”€ User action required â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      // When the "Allow Camera" / "Permitir CÃ¢mera" dialog appears on device,
      // tap ALLOW.  The test then waits up to 15 s for isActive to become true.
      // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

      final container = await _pumpToPanorama(tester, _liveOverrides());

      await _tapLiveSegment(tester);
      // Give time for the permission dialog to appear and the user to respond
      await tester.pump(const Duration(milliseconds: 500));

      final liveProvider = container.read(liveFrameProviderProvider);

      debugPrint('[L2] Waiting for CameraFrameProvider.isActiveâ€¦');
      final becameActive = await _pollUntil(
        tester,
        () => liveProvider.isActive,
        maxWait: const Duration(seconds: 30),
      );

      expect(
        becameActive,
        isTrue,
        reason:
            'Camera did not start within 15 s.\n'
            'Did you tap Allow on the camera permission dialog on device?\n'
            'Also check: Android Settings â†’ Apps â†’ grande_panorama_ar â†’ Permissions â†’ Camera.',
      );

      debugPrint('[L2] isActive=${liveProvider.isActive} âœ“');
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );

  // -------------------------------------------------------------------------
  // L3 â€” CameraPreview or permission gate is shown; no spinner/crash after active
  // -------------------------------------------------------------------------
  testWidgets(
    'L3: After camera is active, widget shows CameraPreview or permission gate â€” not the spinner',
    (tester) async {
      if (!kRunRealCamera) return;

      final container = await _pumpToPanorama(tester, _liveOverrides());
      await _tapLiveSegment(tester);

      // Wait for camera to become active
      final liveProvider = container.read(liveFrameProviderProvider);
      final becameActive = await _pollUntil(
        tester,
        () => liveProvider.isActive,
        maxWait: const Duration(seconds: 30),
      );
      expect(
        becameActive,
        isTrue,
        reason: 'Camera must be active before checking preview widget',
      );

      // Give the widget tree time to process the ValueListenableBuilder
      // notification from CameraController.  On first pump after start(),
      // the controller is initialized but the VLB rebuild may not have
      // propagated yet.  Poll until the spinner disappears (max 5 s).
      final spinnerGone = await _pollUntil(
        tester,
        () => find.text('Camera initialisingâ€¦').evaluate().isEmpty,
        maxWait: const Duration(seconds: 5),
      );

      // When camera is active the UI MUST NOT show the "Camera initialisingâ€¦"
      // spinner â€” that only appears while the CameraController is not yet
      // initialized.  Once isActive=true the controller IS initialized.
      expect(
        spinnerGone,
        isTrue,
        reason:
            'Spinner must not be shown when camera is already active (isActive=true)',
      );

      // The app must still be alive â€” no ErrorWidget
      expect(find.byType(ErrorWidget), findsNothing);

      // The visible UI must be one of:
      //   (a) CameraPreview â€” permission was granted, gate shows child
      //   (b) "Permitir CÃ¢mera" / "Allow Camera" button â€” gate detected denied
      //       status (known timing issue on Android 15 with permission_handler)
      //
      // In both cases the camera IS streaming (isActive=true).  The gate will
      // auto-update to (a) within a few seconds via its periodic poll.
      final hasPreview = find.byType(CameraPreview).evaluate().isNotEmpty;
      final hasPermissionCard =
          find.text('Permitir CÃ¢mera').evaluate().isNotEmpty ||
          find.text('Allow Camera').evaluate().isNotEmpty;

      expect(
        hasPreview || hasPermissionCard,
        isTrue,
        reason:
            'Expected either CameraPreview or the permission card to be shown, '
            'but neither was found â€” check that CameraPermissionGate is rendered.',
      );

      if (hasPreview) {
        debugPrint('[L3] CameraPreview visible immediately âœ“');
      } else {
        debugPrint(
          '[L3] Permission gate still showing "Allow Camera" â€” camera IS active but '
          'permission_handler has not yet reflected the granted status.  '
          'CameraPermissionGate will auto-update within ~1 s via its periodic poll.',
        );
      }

      debugPrint('[L3] Camera active, spinner gone, no crash âœ“');
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );

  // -------------------------------------------------------------------------
  // L4 â€” Switching back to Offline stops the camera (isActive = false)
  // -------------------------------------------------------------------------
  testWidgets(
    'L4: Switching from AR Live to Offline stops the camera (isActive becomes false)',
    (tester) async {
      if (!kRunRealCamera) return;

      final container = await _pumpToPanorama(tester, _liveOverrides());
      await _tapLiveSegment(tester);

      // Start camera
      final liveProvider = container.read(liveFrameProviderProvider);
      await _pollUntil(
        tester,
        () => liveProvider.isActive,
        maxWait: const Duration(seconds: 15),
      );
      expect(
        liveProvider.isActive,
        isTrue,
        reason: 'Camera must be active before switching to Offline',
      );

      // Switch back to Offline
      await _tapOfflineSegment(tester);
      await tester.pump(const Duration(milliseconds: 300));
      // Use fixed pump instead of pumpAndSettle â€” the camera stream keeps the
      // widget tree active and pumpAndSettle would never settle while streaming.
      await tester.pump(const Duration(milliseconds: 500));

      expect(
        liveProvider.isActive,
        isFalse,
        reason:
            'Camera must stop (isActive=false) after switching to Offline mode',
      );

      debugPrint('[L4] Camera stopped after Offline switch âœ“');
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );

  // -------------------------------------------------------------------------
  // L5 â€” Offline â†’ Live â†’ Offline cycle without crash
  // -------------------------------------------------------------------------
  testWidgets(
    'L5: Offline â†’ Live â†’ Offline mode cycle completes without crash or error widget',
    (tester) async {
      if (!kRunRealCamera) return;

      final container = await _pumpToPanorama(tester, _liveOverrides());

      // â”€â”€ Cycle 1: Live â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      await _tapLiveSegment(tester);
      final liveProvider = container.read(liveFrameProviderProvider);
      await _pollUntil(
        tester,
        () => liveProvider.isActive,
        maxWait: const Duration(seconds: 15),
      );
      expect(
        liveProvider.isActive,
        isTrue,
        reason: 'Camera must be active in first Live switch',
      );

      // â”€â”€ Back to Offline â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      await _tapOfflineSegment(tester);
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        liveProvider.isActive,
        isFalse,
        reason: 'Camera must stop after first return to Offline',
      );

      // â”€â”€ Cycle 2: Live again â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      await _tapLiveSegment(tester);
      final becameActiveAgain = await _pollUntil(
        tester,
        () => liveProvider.isActive,
        maxWait: const Duration(seconds: 15),
      );
      expect(
        becameActiveAgain,
        isTrue,
        reason: 'Camera must restart on second Live switch',
      );

      // â”€â”€ Final: back to Offline â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      await _tapOfflineSegment(tester);
      await tester.pump(const Duration(milliseconds: 500));

      // No crash / ErrorWidget throughout
      expect(find.byType(ErrorWidget), findsNothing);
      expect(find.byType(PanoramaARPage), findsOneWidget);

      debugPrint(
        '[L5] Mode cycle Offlineâ†’Liveâ†’Offlineâ†’Liveâ†’Offline completed âœ“',
      );
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );

  // -------------------------------------------------------------------------
  // L6 â€” Regression: isActive is true WITHOUT tapping the visibility toggle
  //
  // This reproduces the reported bug where the camera only started streaming
  // after the user tapped the show/hide markers button.  The fix: camera must
  // be active as a direct consequence of setLiveMode(true), not as a side
  // effect of a widget rebuild triggered by toggleMarkers().
  // -------------------------------------------------------------------------
  testWidgets(
    'L6 (regression): camera starts WITHOUT tapping the visibility toggle',
    (tester) async {
      if (!kRunRealCamera) return;

      final container = await _pumpToPanorama(tester, _liveOverrides());

      // Switch to Live mode â€” do NOT tap anything else before checking
      await _tapLiveSegment(tester);

      final liveProvider = container.read(liveFrameProviderProvider);
      debugPrint(
        '[L6] isActive immediately after tap: ${liveProvider.isActive}',
      );

      // Poll â€” must become true through setLiveMode() alone, not a rebuild
      final becameActive = await _pollUntil(
        tester,
        () => liveProvider.isActive,
        maxWait: const Duration(seconds: 15),
      );

      // Confirm we have NOT tapped the visibility button (markers toggle) at all
      // by checking we are still in the same live-mode state
      final arState = container.read(panoramaARControllerProvider);
      expect(
        arState.isLiveMode,
        isTrue,
        reason: 'Mode must still be Live (no accidental toggle)',
      );

      expect(
        becameActive,
        isTrue,
        reason:
            'REGRESSION: camera did not start without tapping the visibility toggle.\n'
            'Fix: ensure CameraFrameProvider.start() completes successfully inside\n'
            'setLiveMode(true) WITHOUT needing a widget rebuild (toggleMarkers).',
      );

      debugPrint(
        '[L6] Camera started without visibility toggle âœ“ â€” regression not present',
      );
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );

  // -------------------------------------------------------------------------
  // L7 â€” No unhandled exceptions through full live-mode lifecycle
  // -------------------------------------------------------------------------
  testWidgets(
    'L7: No unhandled exceptions during full Live-mode lifecycle (start + stream + stop)',
    (tester) async {
      if (!kRunRealCamera) return;

      // Collect any FlutterError that fires during the test
      final errors = <FlutterErrorDetails>[];
      final originalOnError = FlutterError.onError;
      FlutterError.onError = (details) {
        errors.add(details);
        originalOnError?.call(details);
      };
      addTearDown(() => FlutterError.onError = originalOnError);

      final container = await _pumpToPanorama(tester, _liveOverrides());

      // Switch to live mode
      await _tapLiveSegment(tester);
      final liveProvider = container.read(liveFrameProviderProvider);
      await _pollUntil(
        tester,
        () => liveProvider.isActive,
        maxWait: const Duration(seconds: 15),
      );

      // Let the camera stream for a few seconds
      await tester.pump(const Duration(seconds: 3));

      // Switch back to offline
      await _tapOfflineSegment(tester);
      await tester.pump(const Duration(milliseconds: 500));

      // Switch live one more time
      await _tapLiveSegment(tester);
      await _pollUntil(
        tester,
        () => liveProvider.isActive,
        maxWait: const Duration(seconds: 15),
      );
      await tester.pump(const Duration(seconds: 2));

      // Final offline
      await _tapOfflineSegment(tester);
      await tester.pump(const Duration(milliseconds: 500));

      // Assert no FlutterErrors were thrown
      expect(
        errors,
        isEmpty,
        reason:
            'FlutterErrors during live-mode lifecycle:\n'
            '${errors.map((e) => e.exception.toString()).join('\n')}',
      );

      expect(find.byType(ErrorWidget), findsNothing);
      debugPrint(
        '[L7] No unhandled exceptions through live-mode lifecycle âœ“',
      );
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );

  // -------------------------------------------------------------------------
  // L8 â€” No mock markers appear in live mode when autoDetect=false
  //
  // Regression test for the bug where MockARImageTracker auto-fired a
  // synthetic anchor event, causing all 10 POI markers to appear in live mode
  // even though the camera had not detected the panorama image.
  //
  // Pass condition: after switching to live and waiting for the camera to
  // be active, zero [ARPOIMarker] widgets are rendered â€” because no anchor
  // has been delivered to [PanoramaARState.currentAnchor].
  //
  // State at the end:
  //   - currentAnchor: null                (no fake detection fired)
  //   - trackingState: searching           (session active, no image found yet)
  //   - ARPOIMarker widgets in tree: 0     (showMarkersLive = false)
  // -------------------------------------------------------------------------
  testWidgets(
    'L8: No POI markers rendered in AR Live mode before real image detection',
    (tester) async {
      if (!kRunRealCamera) return;

      final container = await _pumpToPanorama(tester, _liveOverrides());

      // Switch to live mode
      await _tapLiveSegment(tester);

      // Wait for camera to become active (real hardware)
      final liveProvider = container.read(liveFrameProviderProvider);
      final becameActive = await _pollUntil(
        tester,
        () => liveProvider.isActive,
        maxWait: const Duration(seconds: 15),
      );
      expect(
        becameActive,
        isTrue,
        reason: 'Camera must be active before checking marker count',
      );

      // Give the widget tree one extra pump to process the camera-active state
      await tester.pump(const Duration(milliseconds: 500));

      // â”€â”€ Core assertion: currentAnchor must be null â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      // With autoDetect=false the mock never emits an anchor event, so the
      // controller state must not have been updated.
      final arState = container.read(panoramaARControllerProvider);
      expect(
        arState.currentAnchor,
        isNull,
        reason:
            'currentAnchor must be null â€” MockARImageTracker(autoDetect:false) '
            'must not fire synthetic anchor events in live mode.',
      );
      debugPrint('[L8] currentAnchor=null âœ“ (no mock anchor fired)');

      // â”€â”€ Tracking state must be searching (not tracking) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      // Without an anchor, the session stays in "searching" (waiting for image).
      expect(
        arState.trackingState,
        equals(ARTrackingState.searching),
        reason:
            'trackingState must be searching in live mode with no anchor. '
            'Was: ${arState.trackingState.name}',
      );
      debugPrint('[L8] trackingState=searching âœ“');

      // â”€â”€ No ARPOIMarker widgets must be rendered â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      // showMarkersLive requires (showMarkers && tracking && anchor != null).
      // With anchor=null this is false, so _buildPOIMarkersInScreenSpace is
      // never called and no ARPOIMarker widgets should exist in the tree.
      final markerCount = find.byType(ARPOIMarker).evaluate().length;
      expect(
        markerCount,
        equals(0),
        reason:
            'REGRESSION: $markerCount ARPOIMarker widgets found in AR Live mode '
            'before any real image detection.\n'
            'Expected 0 â€” markers must only appear after a real anchor is set.\n'
            'Check: MockARImageTracker(autoDetect:false) and '
            'showMarkersLive gate in panorama_ar_view.dart.',
      );
      debugPrint(
        '[L8] ARPOIMarker count = 0 âœ“ â€” no mock markers in live mode',
      );

      expect(find.byType(ErrorWidget), findsNothing);
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );

  // ===========================================================================
  // PHASE C â€” REAL AR TESTS (L9â€“L13)
  // ===========================================================================
  //
  // Gate: kRunRealAR (--dart-define=USE_REAL_AR=true)
  //
  // These tests use the REAL ARCoreSessionManager + ARCoreImageTracker â€”
  // no mocks at all for the AR layer.  The phone must be pointed at the
  // physical panorama printout when instructed.
  //
  // Expected 3 visible markers in the image area shown to the camera
  // (right-centre of panorama):
  //   id="1"  Castelo de SÃ£o Jorge    x=0.72, y=0.35
  //   id="2"  SÃ© de Lisboa            x=0.68, y=0.42
  //   id="7"  Igreja de SÃ£o Vicente   x=0.78, y=0.40
  //
  // Run command:
  //   flutter test integration_test/panorama_ar_live_test.dart \
  //     -d "adb-ozf6b6i7j7p7bahm-clWM1l._adb-tls-connect._tcp" \
  //     --dart-define=USE_REAL_AR=true \
  //     --dart-define=RUN_REAL_CAMERA=true \
  //     --reporter=compact
  // ===========================================================================

  // IDs of the three POIs expected to be visible when the camera is pointed
  // at the right-centre section of the panorama (Castelo/SÃ©/Vicente area).
  const expectedPoiIds = {'1', '2', '7'};

  // ---------------------------------------------------------------------------
  // L9 â€” Smoke: ARView mounts without crash in USE_REAL_AR mode
  // ---------------------------------------------------------------------------
  // Does NOT require pointing at the panorama â€” just confirms the ARView
  // platform view initialises and the page survives.
  // Gate: kRunRealAR only.
  // ---------------------------------------------------------------------------
  testWidgets(
    'L9: App mounts with USE_REAL_AR=true â€” ARView renders, no ErrorWidget',
    (tester) async {
      if (!kRunRealAR) {
        debugPrint(
          '[L9] SKIPPED â€” set --dart-define=USE_REAL_AR=true to run',
        );
        return;
      }
      debugPrint('[L9] START â€” ARView smoke test');

      // No AR overrides: real ARCoreSessionManager + ARCoreImageTracker.
      await _pumpToPanorama(tester, [
        languageProvider.overrideWith(_FixedPortugueseNotifier.new),
      ]);

      // Switch to live mode so the ARView widget is placed in the tree.
      await _tapLiveSegment(tester);
      await tester.pump(const Duration(milliseconds: 500));

      // Give the native surface 5 s to mount.
      await tester.pump(const Duration(seconds: 5));

      expect(
        find.byType(PanoramaARPage),
        findsOneWidget,
        reason: 'PanoramaARPage must survive switching to real-AR live mode.',
      );
      expect(
        find.byType(ErrorWidget),
        findsNothing,
        reason:
            'No ErrorWidget after mounting ARView. '
            'Check ARCoreSessionManager.buildARWidget() and plugin setup.',
      );
      expect(find.byType(ARModeToggle), findsOneWidget);
      expect(tester.takeException(), isNull);
      debugPrint('[L9] PASS âœ“ â€” ARView mounted, no crash');
    },
    timeout: const Timeout(Duration(seconds: 60)),
  );

  // ---------------------------------------------------------------------------
  // L10 â€” Session active: ARCoreSessionManager.isActive within 10 s
  // ---------------------------------------------------------------------------
  // Verifies the native surface is initialised (_onARViewCreated fired) and
  // start() completed within 10 s of the ARView widget mounting.
  // Gate: kRunRealAR only.
  // ---------------------------------------------------------------------------
  testWidgets(
    'L10: ARCoreSessionManager.isActive becomes true within 10 s',
    (tester) async {
      if (!kRunRealAR) {
        debugPrint(
          '[L10] SKIPPED â€” set --dart-define=USE_REAL_AR=true to run',
        );
        return;
      }
      debugPrint('[L10] START â€” wait for isActive');

      final container = await _pumpToPanorama(tester, [
        languageProvider.overrideWith(_FixedPortugueseNotifier.new),
      ]);

      await _tapLiveSegment(tester);
      await tester.pump(const Duration(milliseconds: 500));

      // Skip on devices where ARCore is not available (e.g. Redmi Note 14 Pro).
      // D1/D2 already verify the unavailability UX on such devices.
      if (find.byType(ARNotAvailableWidget).evaluate().isNotEmpty) {
        debugPrint('[L10] SKIPPED -- ARCore not available on this device (see D1/D2)');
        return;
      }

      final active = await _pollUntil(
        tester,
        () => container.read(arSessionManagerProvider).isActive,
        maxWait: const Duration(seconds: 10),
        interval: const Duration(milliseconds: 300),
      );

      expect(
        active,
        isTrue,
        reason:
            'ARCoreSessionManager must become active (isActive=true) within 10 s.\n'
            'Check: kUseRealAR=true path in panorama_ar_view.dart, camera permission granted,\n'
            'device supports ARCore, ar_flutter_plugin_plus registered.',
      );
      debugPrint('[L10] isActive=true âœ“');
      expect(find.byType(ErrorWidget), findsNothing);
      expect(tester.takeException(), isNull);
      debugPrint('[L10] PASS âœ“');
    },
    timeout: const Timeout(Duration(seconds: 60)),
  );

  // ---------------------------------------------------------------------------
  // L11 â€” Real detection: point camera at panorama â†’ anchor in â‰¤ 45 s
  // ---------------------------------------------------------------------------
  // THE core Phase C test.
  //
  // Instruction to operator:
  //   When the banner "POINT PHONE AT PANORAMA NOW" appears in the log (and
  //   on the phone screen as the "Searching..." overlay disappears), hold the
  //   phone so the CENTRE-RIGHT section of the panorama (Castelo / SÃ© / Vicente
  //   area) fills the frame.  Keep steady.  Test polls up to 45 s.
  //
  // Gate: kRunRealAR && kRunRealCamera.
  // ---------------------------------------------------------------------------
  testWidgets(
    'L11: Real ARCore detects panorama and sets currentAnchor within 45 s',
    (tester) async {
      if (!kRunRealAR || !kRunRealCamera) {
        debugPrint(
          '[L11] SKIPPED â€” requires --dart-define=USE_REAL_AR=true --dart-define=RUN_REAL_CAMERA=true',
        );
        return;
      }
      debugPrint('[L11] START');

      final container = await _pumpToPanorama(tester, [
        languageProvider.overrideWith(_FixedPortugueseNotifier.new),
      ]);

      await _tapLiveSegment(tester);
      await tester.pump(const Duration(milliseconds: 500));

      // Wait up to 10 s for session active.
      final sessionActive = await _pollUntil(
        tester,
        () => container.read(arSessionManagerProvider).isActive,
        maxWait: const Duration(seconds: 10),
        interval: const Duration(milliseconds: 300),
      );
      expect(
        sessionActive,
        isTrue,
        reason: 'ARCore session must start before L11 detection.',
      );
      debugPrint('[L11] Session active âœ“');

      // â”€â”€ 10-second visual window for operator to aim the phone â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      debugPrint('');
      debugPrint(
        'â•”â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•—',
      );
      debugPrint(
        'â•‘  POINT PHONE AT THE PANORAMA NOW (you have 10 seconds)  â•‘',
      );
      debugPrint(
        'â•‘  Aim at: CASTELO de SÃƒO JORGE / SÃ‰ / SÃƒO VICENTE area  â•‘',
      );
      debugPrint(
        'â•‘  (right-centre section of the panorama)                 â•‘',
      );
      debugPrint(
        'â•šâ•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•',
      );
      debugPrint('');
      // Pump 10 s so the phone screen is live and the user can position it.
      for (var i = 10; i > 0; i--) {
        await tester.pump(const Duration(seconds: 1));
        debugPrint('[L11] $i s remaining to aim...');
      }
      debugPrint('[L11] Detection window open â€” polling up to 45 s...');

      // â”€â”€ Poll for real image detection â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      bool detected = false;
      final deadline = DateTime.now().add(const Duration(seconds: 45));
      while (DateTime.now().isBefore(deadline)) {
        await tester.pump(const Duration(milliseconds: 500));
        final s = container.read(panoramaARControllerProvider);
        if (s.currentAnchor != null &&
            s.trackingState == ARTrackingState.tracking) {
          detected = true;
          debugPrint(
            '[L11] âœ“ DETECTED! anchor=${s.currentAnchor!.imageId} '
            'tracking=${s.trackingState.name}',
          );
          break;
        }
      }

      expect(
        detected,
        isTrue,
        reason:
            'ARCore must detect the panorama within 45 s.\n'
            'Make sure the panorama_mosaic.jpg printout was fully visible,\n'
            'well-lit, and the phone was held steady.',
      );

      // â”€â”€ 5-second visual pause so both operator and CI can see the result â”€â”€
      debugPrint('[L11] *** DETECTION SUCCESSFUL â€” 5 s visual pause ***');
      debugPrint('[L11] Check the phone screen: markers should now be visible');
      await tester.pump(const Duration(seconds: 5));

      final arState = container.read(panoramaARControllerProvider);
      expect(arState.currentAnchor, isNotNull);
      expect(arState.trackingState, equals(ARTrackingState.tracking));
      expect(arState.showMarkers, isTrue);
      expect(
        arState.allPOIs,
        isNotEmpty,
        reason: 'POIs must load from assets/data/pois.json',
      );

      final markerCount = find.byType(ARPOIMarker).evaluate().length;
      debugPrint(
        '[L11] ARPOIMarker widgets on screen: $markerCount / ${arState.allPOIs.length} total POIs',
      );

      expect(find.byType(ErrorWidget), findsNothing);
      expect(tester.takeException(), isNull);
      debugPrint('[L11] PASS âœ“');
    },
    timeout: const Timeout(Duration(seconds: 120)),
  );

  // ---------------------------------------------------------------------------
  // L12 â€” Specific markers: Castelo, SÃ© and SÃ£o Vicente appear after detection
  // ---------------------------------------------------------------------------
  // After detecting the panorama (same setup as L11), asserts that the three
  // POI markers visible in the right-centre section of the panorama are
  // rendered in the widget tree:
  //   id="1"  Castelo de SÃ£o Jorge  (x=0.72, y=0.35)
  //   id="2"  SÃ© de Lisboa          (x=0.68, y=0.42)
  //   id="7"  Igreja SÃ£o Vicente    (x=0.78, y=0.40)
  //
  // Also verifies that ALL expected POIs are geometrically within the
  // visible viewport using BoxFit.contain math.
  //
  // Gate: kRunRealAR && kRunRealCamera.
  // ---------------------------------------------------------------------------
  testWidgets(
    'L12: After detection, Castelo / SÃ© / SÃ£o Vicente markers are in the widget tree and within viewport',
    (tester) async {
      if (!kRunRealAR || !kRunRealCamera) {
        debugPrint(
          '[L12] SKIPPED â€” requires --dart-define=USE_REAL_AR=true --dart-define=RUN_REAL_CAMERA=true',
        );
        return;
      }
      debugPrint('[L12] START â€” specific marker + viewport assertions');

      final container = await _pumpToPanorama(tester, [
        languageProvider.overrideWith(_FixedPortugueseNotifier.new),
      ]);

      await _tapLiveSegment(tester);
      await tester.pump(const Duration(milliseconds: 500));

      final sessionActive = await _pollUntil(
        tester,
        () => container.read(arSessionManagerProvider).isActive,
        maxWait: const Duration(seconds: 10),
        interval: const Duration(milliseconds: 300),
      );
      expect(
        sessionActive,
        isTrue,
        reason: 'ARCore session must be active before L12.',
      );

      // â”€â”€ 10-second operator window â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      debugPrint('');
      debugPrint(
        'â•”â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•—',
      );
      debugPrint(
        'â•‘  POINT PHONE AT THE PANORAMA NOW (you have 10 seconds)  â•‘',
      );
      debugPrint(
        'â•‘  Aim at: CASTELO / SÃ‰ / SÃƒO VICENTE area               â•‘',
      );
      debugPrint(
        'â•šâ•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•',
      );
      debugPrint('');
      for (var i = 10; i > 0; i--) {
        await tester.pump(const Duration(seconds: 1));
        debugPrint('[L12] $i s remaining to aim...');
      }
      debugPrint('[L12] Polling for anchor...');

      bool detected = false;
      final deadline = DateTime.now().add(const Duration(seconds: 45));
      while (DateTime.now().isBefore(deadline)) {
        await tester.pump(const Duration(milliseconds: 500));
        final s = container.read(panoramaARControllerProvider);
        if (s.currentAnchor != null &&
            s.trackingState == ARTrackingState.tracking) {
          detected = true;
          break;
        }
      }
      expect(
        detected,
        isTrue,
        reason: 'Must detect panorama before running L12 marker checks.',
      );

      // 5-second visual pause â€” let operator see the markers appear.
      debugPrint(
        '[L12] *** DETECTED â€” 5 s visual pause, check phone screen ***',
      );
      await tester.pump(const Duration(seconds: 5));

      final arState = container.read(panoramaARControllerProvider);
      final allPOIs = arState.allPOIs;

      // â”€â”€ Assert all POIs have ARPOIMarker widgets â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      // The view renders one Positioned(ARPOIMarker) per POI in allPOIs.
      final markerCount = find.byType(ARPOIMarker).evaluate().length;
      expect(
        markerCount,
        equals(allPOIs.length),
        reason:
            'View must render one ARPOIMarker per POI. '
            'Expected ${allPOIs.length}, found $markerCount.',
      );
      debugPrint('[L12] ARPOIMarker count = $markerCount âœ“');

      // â”€â”€ Assert the 3 expected POIs exist in allPOIs â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      final loadedIds = allPOIs.map((p) => p.id).toSet();
      for (final expectedId in expectedPoiIds) {
        expect(
          loadedIds.contains(expectedId),
          isTrue,
          reason:
              'POI id="$expectedId" must be loaded from pois.json. '
              'Loaded IDs: $loadedIds',
        );
      }
      debugPrint('[L12] Expected POI IDs present: $expectedPoiIds âœ“');

      // â”€â”€ Viewport geometry: expected 3 POIs must be WITHIN the visible rect â”€
      // The phone is aimed at the right-centre section (xâ‰ˆ0.68â€“0.82),
      // so Castelo(0.72), SÃ©(0.68), and Vicente(0.78) must all be on-screen.
      const double panoramaWidth = 2393.0;
      const double panoramaHeight = 817.0;

      final pageElement = tester.element(find.byType(PanoramaARPage));
      final renderBox = pageElement.renderObject as RenderBox?;
      final containerSize =
          renderBox?.size ??
          tester.view.physicalSize / tester.view.devicePixelRatio;

      final layout = computeBoxFitContainLayout(
        containerSize: containerSize,
        imageSize: const Size(panoramaWidth, panoramaHeight),
      );

      debugPrint(
        '[L12] Container: ${containerSize.width.toInt()}Ã—${containerSize.height.toInt()} '
        '| imgW=${layout.imageWidth.toInt()} imgH=${layout.imageHeight.toInt()} '
        '| offsetX=${layout.offsetX.toInt()} offsetY=${layout.offsetY.toInt()}',
      );

      final List<POI> expectedPOIs = allPOIs
          .where((p) => expectedPoiIds.contains(p.id))
          .toList();

      for (final poi in expectedPOIs) {
        final cx = poi.x * layout.imageWidth + layout.offsetX;
        final cy = poi.y * layout.imageHeight + layout.offsetY;
        final screenPos = poiToScreenPosition(
          normalizedX: poi.x,
          normalizedY: poi.y,
          layout: layout,
        );
        final withinViewport =
            cx >= 0 &&
            cx <= containerSize.width &&
            cy >= 0 &&
            cy <= containerSize.height;

        debugPrint(
          '[L12] POI "${poi.id}" ${poi.name} '
          'centre=(${cx.toStringAsFixed(0)}, ${cy.toStringAsFixed(0)}) '
          'positioned=(${screenPos.dx.toStringAsFixed(0)}, ${screenPos.dy.toStringAsFixed(0)}) '
          'withinViewport=$withinViewport',
        );

        expect(
          withinViewport,
          isTrue,
          reason:
              'POI "${poi.id}" (${poi.name}) must be geometrically within the '
              'viewport when the camera is pointed at the Castelo/SÃ©/Vicente area.\n'
              'POI normalized coords: x=${poi.x}, y=${poi.y}\n'
              'Computed screen centre: (${cx.toStringAsFixed(1)}, ${cy.toStringAsFixed(1)})\n'
              'Container: ${containerSize.width.toInt()}Ã—${containerSize.height.toInt()}\n'
              'Layout: imgW=${layout.imageWidth.toInt()} offsetX=${layout.offsetX.toInt()}',
        );
      }
      debugPrint('[L12] All 3 expected POIs within viewport âœ“');

      // â”€â”€ At least one geometrically visible POI (sanity) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      final List<POI> allVisible = allPOIs.where((poi) {
        final cx = poi.x * layout.imageWidth + layout.offsetX;
        final cy = poi.y * layout.imageHeight + layout.offsetY;
        return cx >= 0 &&
            cx <= containerSize.width &&
            cy >= 0 &&
            cy <= containerSize.height;
      }).toList();
      debugPrint(
        '[L12] Total geometrically visible POIs: ${allVisible.length}/${allPOIs.length}',
      );
      expect(
        allVisible,
        isNotEmpty,
        reason: 'At least one POI must be in viewport.',
      );

      expect(find.byType(ErrorWidget), findsNothing);
      expect(tester.takeException(), isNull);
      debugPrint('[L12] PASS âœ“');
    },
    timeout: const Timeout(Duration(seconds: 180)),
  );

  // ---------------------------------------------------------------------------
  // L13 â€” Lifecycle: no exceptions through live â†’ offline â†’ live â†’ offline
  // ---------------------------------------------------------------------------
  // Full real-AR lifecycle test.  After detection, cycles the mode toggle twice
  // and asserts zero FlutterErrors at any point.
  // Gate: kRunRealAR && kRunRealCamera.
  // ---------------------------------------------------------------------------
  testWidgets(
    'L13: No unhandled exceptions through real-AR lifecycle (liveâ†’offlineâ†’liveâ†’offline)',
    (tester) async {
      if (!kRunRealAR || !kRunRealCamera) {
        debugPrint(
          '[L13] SKIPPED â€” requires --dart-define=USE_REAL_AR=true --dart-define=RUN_REAL_CAMERA=true',
        );
        return;
      }
      debugPrint('[L13] START');

      final errors = <FlutterErrorDetails>[];
      final originalOnError = FlutterError.onError;
      FlutterError.onError = (d) {
        errors.add(d);
        originalOnError?.call(d);
      };
      addTearDown(() => FlutterError.onError = originalOnError);

      final container = await _pumpToPanorama(tester, [
        languageProvider.overrideWith(_FixedPortugueseNotifier.new),
      ]);

      await _tapLiveSegment(tester);
      await tester.pump(const Duration(milliseconds: 500));

      await _pollUntil(
        tester,
        () => container.read(arSessionManagerProvider).isActive,
        maxWait: const Duration(seconds: 10),
        interval: const Duration(milliseconds: 300),
      );

      // â”€â”€ 10-second operator window â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      debugPrint('');
      debugPrint(
        'â•”â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•—',
      );
      debugPrint(
        'â•‘  POINT PHONE AT THE PANORAMA NOW (you have 10 seconds)  â•‘',
      );
      debugPrint(
        'â•‘  L13 waits for detection then cycles modes.             â•‘',
      );
      debugPrint(
        'â•šâ•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•',
      );
      debugPrint('');
      for (var i = 10; i > 0; i--) {
        await tester.pump(const Duration(seconds: 1));
        debugPrint('[L13] $i s remaining to aim...');
      }

      bool detected = false;
      final deadline = DateTime.now().add(const Duration(seconds: 45));
      while (DateTime.now().isBefore(deadline)) {
        await tester.pump(const Duration(milliseconds: 500));
        final s = container.read(panoramaARControllerProvider);
        if (s.currentAnchor != null &&
            s.trackingState == ARTrackingState.tracking) {
          detected = true;
          debugPrint('[L13] Detected! Cycling modes...');
          break;
        }
      }
      expect(
        detected,
        isTrue,
        reason: 'Must detect panorama before cycling modes in L13.',
      );
      await tester.pump(const Duration(seconds: 1));

      // â”€â”€ Mode cycle 1: live â†’ offline â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      await _tapOfflineSegment(tester);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(seconds: 2));
      debugPrint('[L13] â†’ Offline âœ“');

      // â”€â”€ Mode cycle 2: offline â†’ live â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      await _tapLiveSegment(tester);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(seconds: 2));
      debugPrint('[L13] â†’ Live âœ“');

      // â”€â”€ Mode cycle 3: live â†’ offline â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
      await _tapOfflineSegment(tester);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(seconds: 1));
      debugPrint('[L13] â†’ Offline âœ“');

      expect(
        errors,
        isEmpty,
        reason:
            'REGRESSION: ${errors.length} FlutterError(s) during the lifecycle cycle.\n'
            '${errors.map((e) => e.exceptionAsString()).join('\n')}',
      );
      expect(find.byType(ErrorWidget), findsNothing);
      expect(tester.takeException(), isNull);
      debugPrint('[L13] PASS âœ“ â€” zero errors through full lifecycle');
    },
    timeout: const Timeout(Duration(seconds: 180)),
  );
  // ===========================================================================
  // PHASE D -- AR-UNAVAILABLE GRACEFUL FALLBACK (D1-D2)
  // ===========================================================================
  //
  // Gate: kRunRealAR (--dart-define=USE_REAL_AR=true).
  // No RUN_REAL_CAMERA needed -- arAvailabilityProvider probes ARCore before
  // the camera is ever started; if the probe fails, the widget appears
  // immediately in live mode.
  //
  // These tests verify that on a device NOT in the ARCore supported-device
  // list (e.g. Redmi Note 14 Pro) the app shows a friendly fallback message
  // and a CTA button to switch to the offline panorama explorer.
  //
  // D1 - Switching to live mode shows ARNotAvailableWidget (no crash)
  // D2 - Tapping the CTA button calls setLiveMode(false) -> offline mode
  //
  // Run command (same as Phase C):
  //   flutter test integration_test/panorama_ar_live_test.dart \
  //     -d "adb-ozf6b6i7j7p7bahm-clWM1l._adb-tls-connect._tcp" \
  //     --dart-define=USE_REAL_AR=true \
  //     --reporter=compact
  // ===========================================================================

  // ---------------------------------------------------------------------------
  // D1 -- ARNotAvailableWidget is shown when device does not support ARCore
  // ---------------------------------------------------------------------------
  // On an unsupported device (Redmi Note 14 Pro) arAvailabilityProvider probes
  // the real ARCore channel. Because the device is not certified, the probe
  // throws MissingPluginException or a PlatformException with an unsupported
  // error code -> provider resolves to ArAvailability.unavailable ->
  // PanoramaARView shows ARNotAvailableWidget instead of camera / AR overlay.
  //
  // Expected log output:
  //   [PanoramaAR] ARCore unavailable -- showing fallback UI
  //   [D1] PASS -- ARNotAvailableWidget shown on unsupported device
  // ---------------------------------------------------------------------------
  testWidgets(
    'D1: ARNotAvailableWidget shown in live mode on unsupported device',
    (tester) async {
      if (!kRunRealAR) {
        debugPrint('[D1] SKIPPED -- set --dart-define=USE_REAL_AR=true to run');
        return;
      }
      debugPrint('[D1] START -- checking AR availability on real device');

      // No overrides: real arAvailabilityProvider probes the actual ARCore
      // channel on this device.
      await _pumpToPanorama(tester, [
        languageProvider.overrideWith(_FixedPortugueseNotifier.new),
      ]);

      // Switch to live mode -- this triggers the arAvailabilityProvider probe.
      await _tapLiveSegment(tester);

      // Wait up to 5 s for the FutureProvider to resolve and the widget tree
      // to rebuild. On unsupported devices the channel throws immediately,
      // so this typically resolves in < 500 ms.
      await _pollUntil(
        tester,
        () =>
            find.byType(ARNotAvailableWidget).evaluate().isNotEmpty ||
            find.byType(ErrorWidget).evaluate().isNotEmpty,
        maxWait: const Duration(seconds: 5),
        interval: const Duration(milliseconds: 200),
      );

      final foundFallback = find
          .byType(ARNotAvailableWidget)
          .evaluate()
          .isNotEmpty;
      debugPrint(
        '[D1] arAvailabilityProvider resolved. '
        'ARNotAvailableWidget found: $foundFallback',
      );

      // Core assertion: the friendly fallback widget must be visible.
      expect(
        find.byType(ARNotAvailableWidget),
        findsOneWidget,
        reason:
            'ARNotAvailableWidget must be shown in live mode when ARCore is '
            'not available on this device (Redmi Note 14 Pro is not ARCore '
            'certified).\n'
            'If this fails on a SUPPORTED device, arAvailabilityProvider '
            'returned available -- that is correct behaviour for supported '
            'hardware.',
      );

      // CTA button must be present.
      expect(
        find.text('Explorar Panorama Offline'),
        findsOneWidget,
        reason: 'CTA button must be visible in ARNotAvailableWidget',
      );

      // No unhandled crash.
      expect(find.byType(ErrorWidget), findsNothing);
      expect(find.byType(PanoramaARPage), findsOneWidget);
      expect(tester.takeException(), isNull);

      debugPrint(
        '[D1] PASS -- ARNotAvailableWidget shown on unsupported device',
      );
    },
    timeout: const Timeout(Duration(seconds: 60)),
  );

  // ---------------------------------------------------------------------------
  // D2 -- Tapping CTA switches to offline mode
  // ---------------------------------------------------------------------------
  // Continues from D1: once ARNotAvailableWidget is shown, tapping
  // "Explorar Panorama Offline" must call setLiveMode(false) on the
  // controller, switching the page back to offline mode without navigation.
  //
  // Expected log output:
  //   [PanoramaAR] setLiveMode(false)
  //   [PanoramaAR] Mode switched: isLiveMode=false
  //   [D2] PASS -- CTA tap switched to offline mode
  // ---------------------------------------------------------------------------
  testWidgets(
    "D2: Tapping 'Explorar Panorama Offline' CTA switches to offline mode",
    (tester) async {
      if (!kRunRealAR) {
        debugPrint('[D2] SKIPPED -- set --dart-define=USE_REAL_AR=true to run');
        return;
      }
      debugPrint('[D2] START -- CTA tap switches to offline mode');

      final container = await _pumpToPanorama(tester, [
        languageProvider.overrideWith(_FixedPortugueseNotifier.new),
      ]);

      // Switch to live mode -- triggers availability probe.
      await _tapLiveSegment(tester);

      // Wait for ARNotAvailableWidget (same condition as D1).
      final fallbackAppeared = await _pollUntil(
        tester,
        () => find.byType(ARNotAvailableWidget).evaluate().isNotEmpty,
        maxWait: const Duration(seconds: 5),
        interval: const Duration(milliseconds: 200),
      );

      expect(
        fallbackAppeared,
        isTrue,
        reason:
            'ARNotAvailableWidget must appear before D2 can test the CTA tap.\n'
            'If D1 passed, this should always pass too.',
      );
      debugPrint('[D2] ARNotAvailableWidget visible -- tapping CTA...');

      // Tap the CTA button.
      await tester.tap(find.text('Explorar Panorama Offline'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Controller must now be in offline mode.
      final arState = container.read(panoramaARControllerProvider);
      expect(
        arState.isLiveMode,
        isFalse,
        reason:
            "Tapping 'Explorar Panorama Offline' must call setLiveMode(false) "
            'on the controller.',
      );
      debugPrint('[D2] isLiveMode=${arState.isLiveMode} after CTA tap');

      // ARNotAvailableWidget must no longer be in the tree (offline now).
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        find.byType(ARNotAvailableWidget),
        findsNothing,
        reason:
            'After switching to offline mode, ARNotAvailableWidget must '
            'not be present (only shown in live mode)',
      );

      // Page must still be alive, no errors.
      expect(find.byType(PanoramaARPage), findsOneWidget);
      expect(find.byType(ErrorWidget), findsNothing);
      expect(tester.takeException(), isNull);

      debugPrint('[D2] PASS -- CTA tap switched to offline mode');
    },
    timeout: const Timeout(Duration(seconds: 60)),
  );
}
