/// Unit tests for [AnchorStabilizer].
///
/// Run:
///   flutter test lib/ar_core/test/anchor_stabilizer_test.dart
library;

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/ar_core/utils/anchor_stabilizer.dart';
import 'package:vector_math/vector_math_64.dart';

// ── helpers ────────────────────────────────────────────────────────────────

/// Creates a Matrix4 with a given translation and identity rotation/scale.
Matrix4 _tx(double x, double y, double z) =>
    Matrix4.identity()..setTranslationRaw(x, y, z);

/// Extracts the translation vector from a Matrix4.
Vector3 _t(Matrix4 m) => m.getTranslation();

// ── tests ──────────────────────────────────────────────────────────────────

void main() {
  group('AnchorStabilizer — cold start', () {
    test('first smooth() returns the incoming matrix unchanged', () {
      final stab = AnchorStabilizer();
      final input = _tx(1.0, 2.0, 3.0);
      final result = stab.smooth(input);

      expect(_t(result).x, closeTo(1.0, 1e-6));
      expect(_t(result).y, closeTo(2.0, 1e-6));
      expect(_t(result).z, closeTo(3.0, 1e-6));
    });

    test('first call returns a clone, not the same object', () {
      final stab = AnchorStabilizer();
      final input = _tx(5.0, 5.0, 5.0);
      final result = stab.smooth(input);
      // Mutating input must not affect result
      input.setTranslationRaw(0.0, 0.0, 0.0);
      expect(_t(result).x, closeTo(5.0, 1e-6));
    });
  });

  group('AnchorStabilizer — EMA blending', () {
    test('second call blends toward new position with alpha=0.5', () {
      final stab = AnchorStabilizer(alpha: 0.5);
      stab.smooth(_tx(0.0, 0.0, 0.0)); // cold start at origin

      final result = stab.smooth(_tx(10.0, 0.0, 0.0));
      // EMA: s + alpha*(t-s) = 0 + 0.5*(10-0) = 5.0
      expect(_t(result).x, closeTo(5.0, 1e-6));
    });

    test('alpha=1.0 is a passthrough (no smoothing)', () {
      final stab = AnchorStabilizer(alpha: 1.0);
      stab.smooth(_tx(0.0, 0.0, 0.0));

      final result = stab.smooth(_tx(7.0, 3.0, -1.0));
      expect(_t(result).x, closeTo(7.0, 1e-6));
      expect(_t(result).y, closeTo(3.0, 1e-6));
      expect(_t(result).z, closeTo(-1.0, 1e-6));
    });

    test('alpha=0.0 freezes at first sample', () {
      final stab = AnchorStabilizer(alpha: 0.0);
      stab.smooth(_tx(1.0, 2.0, 3.0));

      final result = stab.smooth(_tx(100.0, 200.0, 300.0));
      expect(_t(result).x, closeTo(1.0, 1e-6));
      expect(_t(result).y, closeTo(2.0, 1e-6));
      expect(_t(result).z, closeTo(3.0, 1e-6));
    });

    test('translation converges toward target over multiple frames', () {
      final stab = AnchorStabilizer(alpha: 0.5);
      stab.smooth(_tx(0.0, 0.0, 0.0));

      double x = 0.0;
      for (int i = 0; i < 20; i++) {
        final r = stab.smooth(_tx(10.0, 0.0, 0.0));
        x = _t(r).x;
      }
      // After 20 iterations with alpha=0.5, must be very close to 10.0
      expect(x, greaterThan(9.9));
    });
  });

  group('AnchorStabilizer — rotation/scale passthrough', () {
    test('rotation from incoming matrix is preserved (not blended)', () {
      final stab = AnchorStabilizer(alpha: 0.3);
      stab.smooth(Matrix4.identity()); // cold start

      // Matrix with a rotation component
      final rotated = Matrix4.rotationY(1.57); // ~90 degrees
      final result = stab.smooth(rotated);

      // The rotation part (m[0]..m[10] excluding translation) should match
      // the incoming, not the previous identity rotation.
      expect(result.storage[0], closeTo(rotated.storage[0], 1e-4));
      expect(result.storage[5], closeTo(rotated.storage[5], 1e-4));
    });
  });

  group('AnchorStabilizer — reset', () {
    test('reset() after tracking makes next smooth() a cold start again', () {
      final stab = AnchorStabilizer(alpha: 0.5);
      stab.smooth(_tx(0.0, 0.0, 0.0)); // init
      stab.smooth(_tx(10.0, 0.0, 0.0)); // EMA in progress

      stab.reset();

      // First call after reset returns exact value (cold start)
      final result = stab.smooth(_tx(42.0, 0.0, 0.0));
      expect(_t(result).x, closeTo(42.0, 1e-6));
    });

    test('reset() on a fresh stabilizer does not crash', () {
      final stab = AnchorStabilizer();
      expect(() => stab.reset(), returnsNormally);
    });
  });

  group('AnchorStabilizer — constructor validation', () {
    test('alpha < 0 throws assertion', () {
      expect(() => AnchorStabilizer(alpha: -0.1), throwsAssertionError);
    });

    test('alpha > 1 throws assertion', () {
      expect(() => AnchorStabilizer(alpha: 1.1), throwsAssertionError);
    });

    test('alpha = 0 is valid', () {
      expect(() => AnchorStabilizer(alpha: 0.0), returnsNormally);
    });

    test('alpha = 1 is valid', () {
      expect(() => AnchorStabilizer(alpha: 1.0), returnsNormally);
    });
  });
}
