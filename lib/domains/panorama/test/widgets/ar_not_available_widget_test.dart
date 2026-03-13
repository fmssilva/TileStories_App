// =============================================================================
// AR NOT AVAILABLE — WIDGET TESTS
// =============================================================================
//
// Tests covered:
//
//   1. ARNotAvailableWidget — renders without crash (smoke)
//   2. ARNotAvailableWidget — shows title text in Portuguese
//   3. ARNotAvailableWidget — shows title text in English
//   4. ARNotAvailableWidget — shows CTA button
//   5. ARNotAvailableWidget — tapping CTA calls setLiveMode(false)
//   6. PanoramaARView in live mode with arAvailabilityProvider=unavailable
//        → shows ARNotAvailableWidget
//   7. PanoramaARView in live mode with arAvailabilityProvider=available
//        → does NOT show ARNotAvailableWidget
//   8. PanoramaARView in offline mode
//        → never shows ARNotAvailableWidget (availability probe is not run)
//
// Run with:
//   flutter test lib/domains/panorama/test/widgets/ar_not_available_widget_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/ar_core/implementations/mock/mock_ar_image_tracker.dart';
import 'package:grande_panorama_ar/ar_core/implementations/mock/mock_ar_session_manager.dart';
import 'package:grande_panorama_ar/ar_core/implementations/mock/mock_image_frame_provider.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_availability.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_tracking_state.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/controllers/panorama_ar_controller.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/controllers/panorama_ar_state.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/providers/panorama_ar_providers.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/ar_not_available_widget.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/panorama_ar_view.dart';
import 'package:grande_panorama_ar/utils/i18n/models/language.dart';
import 'package:grande_panorama_ar/utils/i18n/providers/language_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
// HELPERS
// ─────────────────────────────────────────────────────────────────────────────

class _FixedPortugueseNotifier extends LanguageNotifier {
  @override
  Language build() => Language.portuguese;
}

class _FixedEnglishNotifier extends LanguageNotifier {
  @override
  Language build() => Language.english;
}

/// Stub controller that starts in a given mode.
class _StubController extends PanoramaARController {
  _StubController({required bool isLive}) : _isLive = isLive;
  final bool _isLive;

  @override
  PanoramaARState build() => PanoramaARState(
    trackingState: ARTrackingState.tracking,
    isLiveMode: _isLive,
  );
}

/// Builds the standard provider overrides, with configurable AR availability
/// and initial live mode state.
List<dynamic> _overrides({
  required ArAvailability availability,
  required bool isLive,
  LanguageNotifier Function()? languageFactory,
}) {
  return [
    languageProvider.overrideWith(
      languageFactory ?? _FixedPortugueseNotifier.new,
    ),
    arAvailabilityProvider.overrideWith((_) async => availability),
    arSessionManagerProvider.overrideWithValue(MockARSessionManager()),
    arImageTrackerProvider.overrideWithValue(
      MockARImageTracker(autoDetect: false),
    ),
    offlineFrameProviderProvider.overrideWithValue(MockImageFrameProvider()),
    liveFrameProviderProvider.overrideWithValue(MockImageFrameProvider()),
    panoramaARControllerProvider.overrideWith(
      () => _StubController(isLive: isLive),
    ),
  ];
}

/// Pumps [ARNotAvailableWidget] inside a minimal ProviderScope + MaterialApp.
Future<ProviderContainer> _pumpNotAvailableWidget(
  WidgetTester tester, {
  LanguageNotifier Function()? languageFactory,
  bool isLive = true,
}) async {
  final container = ProviderContainer(
    overrides: _overrides(
      availability: ArAvailability.unavailable,
      isLive: isLive,
      languageFactory: languageFactory,
    ).cast(),
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(body: ARNotAvailableWidget()),
      ),
    ),
  );
  await tester.pump();
  return container;
}

/// Pumps [PanoramaARView] with the given availability and live-mode state.
Future<ProviderContainer> _pumpPanoramaARView(
  WidgetTester tester, {
  required ArAvailability availability,
  required bool isLive,
}) async {
  final container = ProviderContainer(
    overrides: _overrides(availability: availability, isLive: isLive).cast(),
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
  // Two pumps: first for the widget tree, second for the async availability probe.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return container;
}

// ─────────────────────────────────────────────────────────────────────────────
// TESTS
// ─────────────────────────────────────────────────────────────────────────────

void main() {
  // ── 1. Smoke ───────────────────────────────────────────────────────────────
  testWidgets('1. ARNotAvailableWidget renders without crash', (tester) async {
    await _pumpNotAvailableWidget(tester);
    expect(find.byType(ARNotAvailableWidget), findsOneWidget);
    expect(find.byType(ErrorWidget), findsNothing);
  });

  // ── 2. Portuguese title ────────────────────────────────────────────────────
  testWidgets('2. Shows title in Portuguese', (tester) async {
    await _pumpNotAvailableWidget(
      tester,
      languageFactory: _FixedPortugueseNotifier.new,
    );
    expect(find.text('AR não disponível neste dispositivo'), findsOneWidget);
  });

  // ── 3. English title ───────────────────────────────────────────────────────
  testWidgets('3. Shows title in English', (tester) async {
    await _pumpNotAvailableWidget(
      tester,
      languageFactory: _FixedEnglishNotifier.new,
    );
    expect(find.text('AR not available on this device'), findsOneWidget);
  });

  // ── 4. CTA button present ─────────────────────────────────────────────────
  testWidgets('4. Shows Explore Offline Panorama CTA button', (tester) async {
    await _pumpNotAvailableWidget(tester);
    // The button text in Portuguese
    expect(find.text('Explorar Panorama Offline'), findsOneWidget);
  });

  // ── 5. CTA calls setLiveMode(false) ───────────────────────────────────────
  testWidgets('5. Tapping CTA switches to offline mode', (tester) async {
    final container = await _pumpNotAvailableWidget(tester, isLive: true);

    // Controller should start in live mode.
    expect(
      container.read(panoramaARControllerProvider).isLiveMode,
      isTrue,
      reason: 'Stub starts in live mode',
    );

    // Tap the CTA button.
    await tester.tap(find.text('Explorar Panorama Offline'));
    await tester.pump();

    // setLiveMode(false) should have been called → isLiveMode becomes false.
    expect(
      container.read(panoramaARControllerProvider).isLiveMode,
      isFalse,
      reason: 'After tapping CTA, controller should be in offline mode',
    );
  });

  // ── 6. PanoramaARView + unavailable → shows ARNotAvailableWidget ──────────
  testWidgets(
    '6. PanoramaARView in live mode + unavailable shows ARNotAvailableWidget',
    (tester) async {
      await _pumpPanoramaARView(
        tester,
        availability: ArAvailability.unavailable,
        isLive: true,
      );
      expect(find.byType(ARNotAvailableWidget), findsOneWidget);
      expect(find.byType(ErrorWidget), findsNothing);
    },
  );

  // ── 7. PanoramaARView + available → does NOT show ARNotAvailableWidget ─────
  testWidgets(
    '7. PanoramaARView in live mode + available does not show ARNotAvailableWidget',
    (tester) async {
      await _pumpPanoramaARView(
        tester,
        availability: ArAvailability.available,
        isLive: true,
      );
      expect(find.byType(ARNotAvailableWidget), findsNothing);
    },
  );

  // ── 8. PanoramaARView in offline mode → no ARNotAvailableWidget ───────────
  testWidgets(
    '8. PanoramaARView in offline mode never shows ARNotAvailableWidget',
    (tester) async {
      await _pumpPanoramaARView(
        tester,
        availability: ArAvailability.unavailable,
        isLive: false,
      );
      // Offline mode does not trigger the availability check UI.
      expect(find.byType(ARNotAvailableWidget), findsNothing);
    },
  );
}
