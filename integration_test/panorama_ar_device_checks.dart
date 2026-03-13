// Device-focused checks for Panorama AR
// - Offline marker positioning tests (deterministic)
// - Live camera startup verification (gated by --dart-define=RUN_REAL_CAMERA=true)
//
// ignore_for_file: deprecated_member_use
// Run (offline checks only):
//   flutter test integration_test/panorama_ar_device_checks.dart -d <DEVICE_ID>
// Run live camera check (user must allow camera permission on device):
//   flutter test integration_test/panorama_ar_device_checks.dart -d <DEVICE_ID> --dart-define=RUN_REAL_CAMERA=true

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:integration_test/integration_test.dart';
import 'package:go_router/go_router.dart';
import 'package:grande_panorama_ar/domains/panorama/pages/panorama_ar_page.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/providers/panorama_ar_providers.dart';
import 'package:grande_panorama_ar/ar_core/implementations/mock/mock_ar_image_tracker.dart';
import 'package:grande_panorama_ar/ar_core/implementations/mock/mock_image_frame_provider.dart';
import 'package:grande_panorama_ar/ar_core/implementations/static_image/static_image_frame_provider.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/ar_poi_marker.dart';
import 'package:grande_panorama_ar/domains/home/pages/home_page.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/utils/i18n/providers/language_provider.dart';
import 'package:grande_panorama_ar/utils/i18n/models/language.dart';

import 'package:grande_panorama_ar/domains/panorama/models/poi.dart';

const bool kRunRealCamera = bool.fromEnvironment('RUN_REAL_CAMERA');

class _FixedPortugueseNotifier extends LanguageNotifier {
  @override
  Language build() => Language.portuguese;
}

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
  await tester.pump(const Duration(milliseconds: 200));
  return container;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Device checks — Offline marker positioning', () {
    /// Shared logic: sets the IV transform to place [target] POI near the
    /// centre of the InteractiveViewer, then verifies that the ARPOIMarker
    /// whose screen-rect is closest to the computed expected screen position
    /// belongs to [target].
    Future<void> runMarkerPositionCheck(
      WidgetTester tester,
      ProviderContainer container,
      POI target,
    ) async {
      final provider =
          container.read(offlineFrameProviderProvider)
              as StaticImageFrameProvider;

      final ivFinder = find.byType(InteractiveViewer);
      expect(ivFinder, findsOneWidget);

      // Screen-space origin of the IV widget
      final ivTopLeft = tester.getTopLeft(ivFinder);
      final viewportSize = tester.getSize(ivFinder);

      provider.updateViewportSize(viewportSize);

      // ── Compute transform matrix to centre the target POI ──────────────
      final imageW = provider.imageSize.width;
      final imageH = provider.imageSize.height;
      final scaleX = viewportSize.width / imageW;
      final scaleY = viewportSize.height / imageH;
      final scale = scaleX < scaleY ? scaleX : scaleY;

      final poiPixelX = target.x * imageW;
      final poiPixelY = target.y * imageH;

      // Matrix that places poiPixel → viewport centre
      final dx = viewportSize.width / 2.0 - scale * poiPixelX;
      final dy = viewportSize.height / 2.0 - scale * poiPixelY;

      final matrix = Matrix4.identity()
        ..translate(dx, dy, 0.0)
        ..scale(scale);

      provider.transformationController.value = matrix;
      await tester.pumpAndSettle(const Duration(milliseconds: 400));

      // ── Compute where we expect the target marker's screen-rect centre ─
      // The Positioned inside the IV Stack has:
      //   left = poiPixelX - halfSize,  top = poiPixelY - halfSize
      // After the matrix transform it ends up at:
      //   screenX_local = scale * (poiPixelX - 8) + dx
      //   screenY_local = scale * (poiPixelY - 8) + dy
      // + the IV widget's screen-space top-left offset.
      const halfSize = 8.0;
      final expectedLocal = Offset(
        scale * (poiPixelX - halfSize) + dx,
        scale * (poiPixelY - halfSize) + dy,
      );
      final expectedScreen = ivTopLeft + expectedLocal;

      debugPrint(
        '[TEST] target=${target.id} expectedScreen=$expectedScreen ivTopLeft=$ivTopLeft',
      );

      // ── Find the closest ARPOIMarker by screen-rect centre ─────────────
      final markers = find.byType(ARPOIMarker);
      expect(
        markers,
        findsWidgets,
        reason: 'No ARPOIMarker widgets found — check tracking state',
      );

      double closest = double.infinity;
      String? closestId;
      for (var i = 0; i < markers.evaluate().length; i++) {
        final f = markers.at(i);
        final rect = tester.getRect(f);
        final dist = (rect.center - expectedScreen).distance;
        debugPrint(
          '[TEST] marker ${tester.widget<ARPOIMarker>(f).poi.id} center=${rect.center} dist=$dist',
        );
        if (dist < closest) {
          closest = dist;
          closestId = tester.widget<ARPOIMarker>(f).poi.id;
        }
      }

      // Allow up to 60 logical pixels — covers sub-pixel layout differences
      // between test device DPRs.
      expect(
        closest,
        lessThan(60.0),
        reason:
            'Closest marker ($closestId) is too far ($closest px) from expected position $expectedScreen',
      );
      expect(
        closestId,
        equals(target.id),
        reason:
            'Wrong marker at expected position: got $closestId, want ${target.id}',
      );
    }

    testWidgets(
      'Left-side POI (Torre de Belém x≈0.08) is at correct screen position',
      (tester) async {
        final overrides = [
          languageProvider.overrideWith(_FixedPortugueseNotifier.new),
          liveFrameProviderProvider.overrideWithValue(MockImageFrameProvider()),
          arImageTrackerProvider.overrideWithValue(MockARImageTracker()),
        ];

        final container = await _pumpToPanorama(tester, overrides);
        await tester.pump(const Duration(milliseconds: 600));

        final pois = container.read(panoramaARControllerProvider).allPOIs;
        expect(pois.length, greaterThanOrEqualTo(1));

        // Pick the leftmost POI (x < 0.2 — Torre de Belém, x=0.08)
        final target = pois.firstWhere(
          (p) => p.x < 0.2,
          orElse: () => pois.reduce((a, b) => a.x < b.x ? a : b),
        );

        debugPrint(
          '[TEST] left POI: id=${target.id} name=${target.name.pt} x=${target.x} y=${target.y}',
        );
        await runMarkerPositionCheck(tester, container, target);
      },
    );

    testWidgets(
      'Right-side POI (Santa Engrácia x≈0.82) is at correct screen position',
      (tester) async {
        final overrides = [
          languageProvider.overrideWith(_FixedPortugueseNotifier.new),
          liveFrameProviderProvider.overrideWithValue(MockImageFrameProvider()),
          arImageTrackerProvider.overrideWithValue(MockARImageTracker()),
        ];

        final container = await _pumpToPanorama(tester, overrides);
        await tester.pump(const Duration(milliseconds: 600));

        final pois = container.read(panoramaARControllerProvider).allPOIs;

        // Pick the rightmost POI (x > 0.6 — Santa Engrácia, x=0.82)
        final target = pois.firstWhere(
          (p) => p.x > 0.6,
          orElse: () => pois.reduce((a, b) => a.x > b.x ? a : b),
        );

        debugPrint(
          '[TEST] right POI: id=${target.id} name=${target.name.pt} x=${target.x} y=${target.y}',
        );
        await runMarkerPositionCheck(tester, container, target);
      },
    );

    testWidgets(
      'Panning from left POI to right POI updates which marker is closest',
      (tester) async {
        final overrides = [
          languageProvider.overrideWith(_FixedPortugueseNotifier.new),
          liveFrameProviderProvider.overrideWithValue(MockImageFrameProvider()),
          arImageTrackerProvider.overrideWithValue(MockARImageTracker()),
        ];

        final container = await _pumpToPanorama(tester, overrides);
        await tester.pump(const Duration(milliseconds: 600));

        final pois = container.read(panoramaARControllerProvider).allPOIs;

        final leftPOI = pois.firstWhere(
          (p) => p.x < 0.2,
          orElse: () => pois.reduce((a, b) => a.x < b.x ? a : b),
        );
        final rightPOI = pois.firstWhere(
          (p) => p.x > 0.6,
          orElse: () => pois.reduce((a, b) => a.x > b.x ? a : b),
        );

        // Centre on left POI first
        await runMarkerPositionCheck(tester, container, leftPOI);

        // Now centre on right POI
        await runMarkerPositionCheck(tester, container, rightPOI);
      },
    );
  });

  group('Device checks — Live camera startup (gated)', () {
    testWidgets(
      'Live camera starts when switching to AR Live (requires RUN_REAL_CAMERA=true)',
      (tester) async {
        if (!kRunRealCamera) {
          // Skip unless explicitly enabled to avoid accidental camera access.
          return;
        }

        final overrides = [
          languageProvider.overrideWith(_FixedPortugueseNotifier.new),
          arImageTrackerProvider.overrideWithValue(MockARImageTracker()),
          // Note: DO NOT override liveFrameProviderProvider — use real CameraFrameProvider
        ];

        final container = await _pumpToPanorama(tester, overrides);

        // Wait some time for camera permission dialog to be accepted manually.
        await tester.pump(const Duration(milliseconds: 300));

        // Tap AR Live segment
        final liveFinder = find.text('AR ao Vivo');
        if (liveFinder.evaluate().isEmpty) {
          // Fallback to English label
          await tester.tap(find.text('AR Live'));
        } else {
          await tester.tap(liveFinder);
        }
        await tester.pumpAndSettle(const Duration(seconds: 5));

        // Now assert live frame provider reports active (camera started)
        final liveProvider = container.read(liveFrameProviderProvider);
        await tester.pump(const Duration(milliseconds: 500));
        // isActive may only become true after initialization — allow some time
        var active = false;
        for (var i = 0; i < 20; i++) {
          active = liveProvider.isActive;
          if (active) break;
          await tester.pump(const Duration(milliseconds: 500));
        }

        expect(
          active,
          isTrue,
          reason: 'Camera did not start: ensure permission accepted on device',
        );
      },
      timeout: const Timeout(Duration(seconds: 120)),
    );
  });
}
