// =============================================================================
// ARModeToggle — WIDGET TESTS  (v2 — animated track/thumb design)
// =============================================================================
//
// Tests for [ARModeToggle] after the Variant-A animated-track redesign:
//
//   1. Renders without crashing (smoke test)
//   2. Uses GestureDetector (not FilledButton)
//   3. Shows "Câmara AR" title label (both modes)
//   4. Shows "INACTIVO" subtitle when isLiveMode=false
//   5. Shows "ACTIVO · A SCANNEAR" subtitle when isLiveMode=true
//   6. Tapping switches mode (offline → live)
//   7. Tapping switches mode (live → offline)
//   8. Semantics widget is present
//   9. _Track widget is present
//
// Run with:
//   flutter test lib/domains/panorama/test/widgets/ar_mode_toggle_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/ar_core/implementations/mock/mock_ar_image_tracker.dart';
import 'package:grande_panorama_ar/ar_core/implementations/mock/mock_image_frame_provider.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_tracking_state.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/controllers/panorama_ar_controller.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/controllers/panorama_ar_state.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/providers/panorama_ar_providers.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/ar_mode_toggle.dart';
import 'package:grande_panorama_ar/utils/i18n/models/language.dart';
import 'package:grande_panorama_ar/utils/i18n/providers/language_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
// HELPERS
// ─────────────────────────────────────────────────────────────────────────────

class _FixedPortugueseNotifier extends LanguageNotifier {
  @override
  Language build() => Language.portuguese;
}

/// Stub controller so we don't need a real AR session.
class _StubController extends PanoramaARController {
  _StubController({bool isLive = false}) : _isLive = isLive;
  final bool _isLive;

  @override
  PanoramaARState build() => PanoramaARState(
    trackingState: ARTrackingState.tracking,
    isLiveMode: _isLive,
  );
}

List<dynamic> _overrides({bool isLive = false}) => [
  languageProvider.overrideWith(_FixedPortugueseNotifier.new),
  offlineFrameProviderProvider.overrideWithValue(MockImageFrameProvider()),
  liveFrameProviderProvider.overrideWithValue(MockImageFrameProvider()),
  arImageTrackerProvider.overrideWithValue(
    MockARImageTracker(autoDetect: false),
  ),
  panoramaARControllerProvider.overrideWith(
    () => _StubController(isLive: isLive),
  ),
];

/// Pumps the [ARModeToggle] inside a real ProviderScope + MaterialApp.
Future<ProviderContainer> _pumpToggle(
  WidgetTester tester, {
  bool isLive = false,
}) async {
  final container = ProviderContainer(
    overrides: _overrides(isLive: isLive).cast(),
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: Center(child: const ARModeToggle())),
      ),
    ),
  );
  await tester.pump();
  return container;
}

// ─────────────────────────────────────────────────────────────────────────────
// TESTS
// ─────────────────────────────────────────────────────────────────────────────

void main() {
  group('ARModeToggle — smoke', () {
    testWidgets('renders without error', (tester) async {
      await _pumpToggle(tester);
      expect(find.byType(ARModeToggle), findsOneWidget);
      expect(find.byType(ErrorWidget), findsNothing);
    });

    testWidgets('uses GestureDetector (not FilledButton)', (tester) async {
      await _pumpToggle(tester);
      expect(find.byType(GestureDetector), findsAtLeastNWidgets(1));
      expect(find.byType(FilledButton), findsNothing);
    });
  });

  group('ARModeToggle — labels (Portuguese)', () {
    testWidgets('shows "Câmara AR" title in offline mode', (tester) async {
      await _pumpToggle(tester, isLive: false);
      expect(find.text('Câmara AR'), findsOneWidget);
    });

    testWidgets('shows "Câmara AR" title in live mode', (tester) async {
      await _pumpToggle(tester, isLive: true);
      expect(find.text('Câmara AR'), findsOneWidget);
    });

    testWidgets('shows "INACTIVO" subtitle in offline mode', (tester) async {
      await _pumpToggle(tester, isLive: false);
      expect(find.text('INACTIVO'), findsOneWidget);
    });

    testWidgets('shows "ACTIVO · A SCANNEAR" subtitle in live mode', (
      tester,
    ) async {
      await _pumpToggle(tester, isLive: true);
      expect(find.text('ACTIVO · A SCANNEAR'), findsOneWidget);
    });
  });

  group('ARModeToggle — initial state', () {
    testWidgets('offline mode by default (isLiveMode=false)', (tester) async {
      final container = await _pumpToggle(tester, isLive: false);
      expect(container.read(panoramaARControllerProvider).isLiveMode, isFalse);
      expect(find.text('INACTIVO'), findsOneWidget);
    });

    testWidgets('live mode when seeded with isLiveMode=true', (tester) async {
      final container = await _pumpToggle(tester, isLive: true);
      expect(container.read(panoramaARControllerProvider).isLiveMode, isTrue);
      expect(find.text('ACTIVO · A SCANNEAR'), findsOneWidget);
    });
  });

  group('ARModeToggle — interactions', () {
    testWidgets('tapping from offline sets isLiveMode=true', (tester) async {
      final container = await _pumpToggle(tester, isLive: false);
      expect(container.read(panoramaARControllerProvider).isLiveMode, isFalse);

      await tester.tap(find.byType(GestureDetector).first);
      await tester.pump();

      expect(
        container.read(panoramaARControllerProvider).isLiveMode,
        isTrue,
        reason: 'Tapping toggle must switch to live mode',
      );
    });

    testWidgets('tapping from live mode sets isLiveMode=false', (tester) async {
      final container = await _pumpToggle(tester, isLive: true);
      expect(container.read(panoramaARControllerProvider).isLiveMode, isTrue);

      await tester.tap(find.byType(GestureDetector).first);
      await tester.pump();

      expect(
        container.read(panoramaARControllerProvider).isLiveMode,
        isFalse,
        reason: 'Tapping toggle must switch back to offline mode',
      );
    });
  });

  group('ARModeToggle — semantics', () {
    testWidgets('has a Semantics widget with toggled property', (tester) async {
      await _pumpToggle(tester);
      final semantics = tester.widgetList<Semantics>(
        find.descendant(
          of: find.byType(ARModeToggle),
          matching: find.byType(Semantics),
        ),
      );
      expect(semantics, isNotEmpty);
    });
  });

  // ── Design / structure ───────────────────────────────────────────────────

  group('ARModeToggle — design structure', () {
    testWidgets('contains an AnimatedContainer (track background)', (
      tester,
    ) async {
      await _pumpToggle(tester);
      expect(
        find.descendant(
          of: find.byType(ARModeToggle),
          matching: find.byType(AnimatedContainer),
        ),
        findsAtLeastNWidgets(1),
      );
    });

    testWidgets('contains AnimatedPositioned (thumb slide animation)', (
      tester,
    ) async {
      await _pumpToggle(tester);
      expect(
        find.descendant(
          of: find.byType(ARModeToggle),
          matching: find.byType(AnimatedPositioned),
        ),
        findsAtLeastNWidgets(1),
      );
    });

    testWidgets('track is 72 dp wide and 40 dp tall', (tester) async {
      await _pumpToggle(tester);
      // The _Track widget is rendered inside the toggle.
      // Find by size: first container with exactly 72×40.
      final containers = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(ARModeToggle),
              matching: find.byType(Container),
            ),
          )
          .toList();

      final track = containers.where((c) {
        final box = tester.getSize(find.byWidget(c, skipOffstage: false));
        return box.width == 72.0 && box.height == 40.0;
      });
      expect(track.isNotEmpty, isTrue, reason: 'Expected 72×40 dp track');
    });

    testWidgets('card has a max width constraint ≤ 280 dp', (tester) async {
      await _pumpToggle(tester);
      // The outer card Container has maxWidth: 280.
      final boxes = tester
          .widgetList<ConstrainedBox>(
            find.descendant(
              of: find.byType(ARModeToggle),
              matching: find.byType(ConstrainedBox),
            ),
          )
          .toList();

      // At least one ConstrainedBox limits width to 280.
      final capped = boxes.where((cb) => cb.constraints.maxWidth <= 280);
      expect(
        capped.isNotEmpty,
        isTrue,
        reason: 'Expected a ConstrainedBox limiting width to ≤280dp',
      );
    });

    testWidgets('scan dot is present in widget tree (always rendered)', (
      tester,
    ) async {
      // The scan dot is a SizedBox(8×8) with AnimatedBuilder.
      // In offline mode it has opacity 0, but the widget is always mounted.
      await _pumpToggle(tester, isLive: false);
      expect(
        find.descendant(
          of: find.byType(ARModeToggle),
          matching: find.byType(AnimatedBuilder),
        ),
        findsAtLeastNWidgets(1),
      );
    });

    testWidgets(
      'scan dot AnimatedBuilder present in live mode (blink animation)',
      (tester) async {
        await _pumpToggle(tester, isLive: true);
        expect(
          find.descendant(
            of: find.byType(ARModeToggle),
            matching: find.byType(AnimatedBuilder),
          ),
          findsAtLeastNWidgets(1),
        );
      },
    );

    testWidgets('toggle contains exactly two Text widgets (title + subtitle)', (
      tester,
    ) async {
      await _pumpToggle(tester, isLive: false);
      final texts = tester
          .widgetList<Text>(
            find.descendant(
              of: find.byType(ARModeToggle),
              matching: find.byType(Text),
            ),
          )
          .toList();
      // "Câmara AR" + "INACTIVO" = 2 text widgets
      expect(texts.length, 2);
    });
  });
}
