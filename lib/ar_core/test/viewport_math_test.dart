// =============================================================================
// VIEWPORT MATH — UNIT TESTS
// =============================================================================
//
// Pure unit tests for [computeFitToViewport] and [computeMarkerScreenPosition].
// No Flutter widgets, no image loading — runs in milliseconds.
//
// Run with:
//   flutter test lib/ar_core/test/viewport_math_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/ar_core/utils/viewport_math.dart';

void main() {
  // ─────────────────────────────────────────────────────────────────────────
  // computeFitToViewport — pure viewport math
  // ─────────────────────────────────────────────────────────────────────────
  group('computeFitToViewport', () {
    // Real-world case from browser logs: canvas=510×361, img=2393×817
    test('landscape panorama: scale is constrained by height', () {
      final r = computeFitToViewport(
        imgW: 2393,
        imgH: 817,
        canvasW: 510,
        canvasH: 361,
      );
      // scaleX = (510-32)/2393 ≈ 0.1998, scaleY = (361-32)/817 ≈ 0.4028 → scale=0.1998
      expect(r.scale, closeTo(0.1998, 0.001));
    });

    test('landscape panorama: scaled image is centred horizontally', () {
      final r = computeFitToViewport(
        imgW: 2393,
        imgH: 817,
        canvasW: 510,
        canvasH: 361,
      );
      const double imgW = 2393, canvasW = 510;
      final centerX = (canvasW - imgW) / 2.0;
      final screenCentreX = r.scale * (centerX + imgW / 2) + r.tx;
      expect(screenCentreX, closeTo(canvasW / 2, 0.5));
    });

    test('landscape panorama: scaled image is centred vertically', () {
      final r = computeFitToViewport(
        imgW: 2393,
        imgH: 817,
        canvasW: 510,
        canvasH: 361,
      );
      const double imgH = 817, canvasH = 361;
      final centerY = (canvasH - imgH) / 2.0;
      final screenCentreY = r.scale * (centerY + imgH / 2) + r.ty;
      expect(screenCentreY, closeTo(canvasH / 2, 0.5));
    });

    test('portrait image: scale constrained by width', () {
      final r = computeFitToViewport(
        imgW: 400,
        imgH: 1200,
        canvasW: 600,
        canvasH: 800,
      );
      // scaleX = (600-32)/400 = 1.42, scaleY = (800-32)/1200 ≈ 0.64 → scale=0.64
      expect(r.scale, closeTo(0.64, 0.01));
    });

    test('square image fits equally in square canvas', () {
      final r = computeFitToViewport(
        imgW: 1000,
        imgH: 1000,
        canvasW: 500,
        canvasH: 500,
      );
      expect(r.scale, closeTo((500 - 32) / 1000, 0.001));
    });

    test('scale clamped to minimum 0.05', () {
      final r = computeFitToViewport(
        imgW: 100000,
        imgH: 100000,
        canvasW: 100,
        canvasH: 100,
      );
      expect(r.scale, equals(0.05));
    });

    test('scale clamped to maximum 8.0', () {
      final r = computeFitToViewport(
        imgW: 1,
        imgH: 1,
        canvasW: 5000,
        canvasH: 5000,
      );
      expect(r.scale, equals(8.0));
    });

    test('zero margin: image fills canvas exactly', () {
      final r = computeFitToViewport(
        imgW: 800,
        imgH: 600,
        canvasW: 800,
        canvasH: 600,
        margin: 0,
      );
      expect(r.scale, closeTo(1.0, 0.001));
    });

    test('custom margin=8: scaleX uses canvasW-16 budget', () {
      final r = computeFitToViewport(
        imgW: 100,
        imgH: 50,
        canvasW: 200,
        canvasH: 300,
        margin: 8,
      );
      // scaleX=(200-16)/100=1.84, scaleY=(300-16)/50=5.68 → scale=1.84
      expect(r.scale, closeTo(1.84, 0.01));
    });

    test('large margin reduces effective scale', () {
      final rSmall = computeFitToViewport(
        imgW: 500,
        imgH: 500,
        canvasW: 600,
        canvasH: 600,
        margin: 10,
      );
      final rLarge = computeFitToViewport(
        imgW: 500,
        imgH: 500,
        canvasW: 600,
        canvasH: 600,
        margin: 50,
      );
      expect(rLarge.scale, lessThan(rSmall.scale));
    });

    test('FitToViewportResult.toString contains scale, tx, ty', () {
      const r = FitToViewportResult(scale: 0.5, tx: 10.0, ty: -5.0);
      final s = r.toString();
      expect(s, contains('scale=0.5'));
      expect(s, contains('tx=10.0'));
      expect(s, contains('ty=-5.0'));
    });

    test('square canvas with square image: tx equals ty', () {
      final r = computeFitToViewport(
        imgW: 800,
        imgH: 800,
        canvasW: 400,
        canvasH: 400,
      );
      expect(r.tx, closeTo(r.ty, 0.001));
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // computeMarkerScreenPosition — pure marker math
  // ─────────────────────────────────────────────────────────────────────────
  group('computeMarkerScreenPosition', () {
    // Helper: compute fit then marker position in one call
    ({double screenX, double screenY}) fitAndPlace({
      required double imgW,
      required double imgH,
      required double canvasW,
      required double canvasH,
      required double normX,
      required double normY,
    }) {
      final fit = computeFitToViewport(
        imgW: imgW,
        imgH: imgH,
        canvasW: canvasW,
        canvasH: canvasH,
      );
      return computeMarkerScreenPosition(
        normX: normX,
        normY: normY,
        imgW: imgW,
        imgH: imgH,
        canvasW: canvasW,
        canvasH: canvasH,
        scale: fit.scale,
        tx: fit.tx,
        ty: fit.ty,
      );
    }

    test('centre POI maps to canvas centre (landscape panorama)', () {
      final pos = fitAndPlace(
        imgW: 2393,
        imgH: 817,
        canvasW: 510,
        canvasH: 361,
        normX: 0.5,
        normY: 0.5,
      );
      expect(pos.screenX, closeTo(510 / 2, 1.0));
      expect(pos.screenY, closeTo(361 / 2, 1.0));
    });

    test('centre POI maps to canvas centre (portrait image)', () {
      final pos = fitAndPlace(
        imgW: 400,
        imgH: 1200,
        canvasW: 600,
        canvasH: 800,
        normX: 0.5,
        normY: 0.5,
      );
      expect(pos.screenX, closeTo(600 / 2, 1.0));
      expect(pos.screenY, closeTo(800 / 2, 1.0));
    });

    test('top-left POI (0,0) is within canvas after fit', () {
      final pos = fitAndPlace(
        imgW: 2393,
        imgH: 817,
        canvasW: 510,
        canvasH: 361,
        normX: 0.0,
        normY: 0.0,
      );
      expect(pos.screenX, greaterThanOrEqualTo(0));
      expect(pos.screenY, greaterThanOrEqualTo(0));
    });

    test('bottom-right POI (1,1) is within canvas after fit', () {
      final pos = fitAndPlace(
        imgW: 2393,
        imgH: 817,
        canvasW: 510,
        canvasH: 361,
        normX: 1.0,
        normY: 1.0,
      );
      expect(pos.screenX, lessThanOrEqualTo(510));
      expect(pos.screenY, lessThanOrEqualTo(361));
    });

    test('first browser-log POI: norm=(0.112, 0.074) → on screen', () {
      final pos = fitAndPlace(
        imgW: 2393,
        imgH: 817,
        canvasW: 510,
        canvasH: 361,
        normX: 0.112,
        normY: 0.074,
      );
      expect(pos.screenX, inInclusiveRange(0.0, 510.0));
      expect(pos.screenY, inInclusiveRange(0.0, 361.0));
    });

    test('explicit scale/tx/ty: known values produce known screen position', () {
      // img=100×100, canvas=200×200, scale=1, tx=0, ty=0
      // centerOffset=50, POI at (0.5,0.5) → ptX=100, ptY=100 → screen=(100,100)
      final pos = computeMarkerScreenPosition(
        normX: 0.5,
        normY: 0.5,
        imgW: 100,
        imgH: 100,
        canvasW: 200,
        canvasH: 200,
        scale: 1.0,
        tx: 0.0,
        ty: 0.0,
      );
      expect(pos.screenX, closeTo(100.0, 0.01));
      expect(pos.screenY, closeTo(100.0, 0.01));
    });

    test('explicit scale/tx/ty: scale=2 doubles position from origin', () {
      // img=100×100, canvas=200×200, scale=2, tx=0, ty=0
      // centerOffset=50, POI at (0,0) → viewport=(50,50) → screen=(100,100)
      final pos = computeMarkerScreenPosition(
        normX: 0.0,
        normY: 0.0,
        imgW: 100,
        imgH: 100,
        canvasW: 200,
        canvasH: 200,
        scale: 2.0,
        tx: 0.0,
        ty: 0.0,
      );
      expect(pos.screenX, closeTo(100.0, 0.01));
      expect(pos.screenY, closeTo(100.0, 0.01));
    });

    test('non-zero tx shifts marker screenX by tx', () {
      final pos = computeMarkerScreenPosition(
        normX: 0.5,
        normY: 0.5,
        imgW: 100,
        imgH: 100,
        canvasW: 200,
        canvasH: 200,
        scale: 1.0,
        tx: 10.0,
        ty: 0.0,
      );
      expect(pos.screenX, closeTo(110.0, 0.01));
      expect(pos.screenY, closeTo(100.0, 0.01));
    });

    test('non-zero ty shifts marker screenY by ty', () {
      final pos = computeMarkerScreenPosition(
        normX: 0.5,
        normY: 0.5,
        imgW: 100,
        imgH: 100,
        canvasW: 200,
        canvasH: 200,
        scale: 1.0,
        tx: 0.0,
        ty: -20.0,
      );
      expect(pos.screenX, closeTo(100.0, 0.01));
      expect(pos.screenY, closeTo(80.0, 0.01));
    });

    test('scale=0.5 halves the distance from origin', () {
      final pos = computeMarkerScreenPosition(
        normX: 0.5,
        normY: 0.5,
        imgW: 100,
        imgH: 100,
        canvasW: 200,
        canvasH: 200,
        scale: 0.5,
        tx: 0.0,
        ty: 0.0,
      );
      expect(pos.screenX, closeTo(50.0, 0.01));
      expect(pos.screenY, closeTo(50.0, 0.01));
    });
  });
}
