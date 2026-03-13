// // =============================================================================
// // ZOOM STATE — UNIT TESTS
// // =============================================================================
// //
// // Pure unit tests for [ZoomState].  No Flutter widgets, no photo_view,
// // no image loading — these run in milliseconds.
// //
// // Coverage:
// //   • Construction defaults
// //   • copyWith — partial and full overrides
// //   • clampScale — below/at/above min; below/at/above max
// //   • applyDelta — zoom in, zoom out, clamp floor, clamp ceiling, focal point
// //   • advanceLevel — step through full cycle; wraps at end
// //   • resetToFit — always returns to levels[0] and index 0
// //   • fitRectangle — correct scale, clamped scale, empty rect guard
// //   • nextLevelIndex — cycles correctly
// //   • equality and hashCode
// //   • toString — smoke test
// //
// // Run with:
// //   flutter test lib/design/zoom/test/zoom_state_test.dart
// //
// // =============================================================================

// // ignore_for_file: depend_on_referenced_packages

// import 'package:flutter/painting.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:grande_panorama_ar/utils/zoom/zoom_state.dart';

// void main() {
//   // ---------------------------------------------------------------------------
//   // Construction defaults
//   // ---------------------------------------------------------------------------
//   group('ZoomState - construction defaults', () {
//     test('default scale is 1.0', () {
//       expect(const ZoomState().scale, 1.0);
//     });

//     test('default focalPoint is Offset.zero', () {
//       expect(const ZoomState().focalPoint, Offset.zero);
//     });

//     test('default minScale is 0.8', () {
//       expect(const ZoomState().minScale, 0.8);
//     });

//     test('default maxScale is 5.0', () {
//       expect(const ZoomState().maxScale, 5.0);
//     });

//     test('default levels are [1.0, 2.0, 4.0]', () {
//       expect(const ZoomState().levels, [1.0, 2.0, 4.0]);
//     });

//     test('default currentLevelIndex is 0', () {
//       expect(const ZoomState().currentLevelIndex, 0);
//     });
//   });

//   // ---------------------------------------------------------------------------
//   // copyWith
//   // ---------------------------------------------------------------------------
//   group('ZoomState - copyWith', () {
//     const base = ZoomState(
//       scale: 2.0,
//       focalPoint: Offset(100, 200),
//       minScale: 0.5,
//       maxScale: 8.0,
//       levels: [1.0, 2.0, 4.0],
//       currentLevelIndex: 1,
//     );

//     test('returns identical values when nothing overridden', () {
//       final copy = base.copyWith();
//       expect(copy.scale, base.scale);
//       expect(copy.focalPoint, base.focalPoint);
//       expect(copy.minScale, base.minScale);
//       expect(copy.maxScale, base.maxScale);
//       expect(copy.currentLevelIndex, base.currentLevelIndex);
//     });

//     test('overrides only scale', () {
//       final copy = base.copyWith(scale: 3.5);
//       expect(copy.scale, 3.5);
//       expect(copy.focalPoint, base.focalPoint);
//       expect(copy.currentLevelIndex, base.currentLevelIndex);
//     });

//     test('overrides only focalPoint', () {
//       final copy = base.copyWith(focalPoint: const Offset(50, 60));
//       expect(copy.focalPoint, const Offset(50, 60));
//       expect(copy.scale, base.scale);
//     });

//     test('overrides only currentLevelIndex', () {
//       final copy = base.copyWith(currentLevelIndex: -1);
//       expect(copy.currentLevelIndex, -1);
//       expect(copy.scale, base.scale);
//     });
//   });

//   // ---------------------------------------------------------------------------
//   // clampScale
//   // ---------------------------------------------------------------------------
//   group('ZoomState - clampScale', () {
//     const state = ZoomState(minScale: 1.0, maxScale: 4.0);

//     test('value below minScale → minScale', () {
//       expect(state.clampScale(0.5), 1.0);
//     });

//     test('value at minScale → minScale', () {
//       expect(state.clampScale(1.0), 1.0);
//     });

//     test('value within range → unchanged', () {
//       expect(state.clampScale(2.5), 2.5);
//     });

//     test('value at maxScale → maxScale', () {
//       expect(state.clampScale(4.0), 4.0);
//     });

//     test('value above maxScale → maxScale', () {
//       expect(state.clampScale(6.0), 4.0);
//     });
//   });

//   // ---------------------------------------------------------------------------
//   // applyDelta
//   // ---------------------------------------------------------------------------
//   group('ZoomState - applyDelta', () {
//     const focal = Offset(100, 200);
//     const state = ZoomState(
//       scale: 2.0,
//       minScale: 0.8,
//       maxScale: 5.0,
//       currentLevelIndex: 1,
//     );

//     test('positive delta increases scale', () {
//       final next = state.applyDelta(delta: 0.5, focalPoint: focal);
//       expect(next.scale, 2.5);
//     });

//     test('negative delta decreases scale', () {
//       final next = state.applyDelta(delta: -0.5, focalPoint: focal);
//       expect(next.scale, 1.5);
//     });

//     test('result is clamped at maxScale', () {
//       final next = state.applyDelta(delta: 10.0, focalPoint: focal);
//       expect(next.scale, 5.0);
//     });

//     test('result is clamped at minScale', () {
//       final next = state.applyDelta(delta: -10.0, focalPoint: focal);
//       expect(next.scale, 0.8);
//     });

//     test('focalPoint is stored in result', () {
//       final next = state.applyDelta(delta: 0.1, focalPoint: focal);
//       expect(next.focalPoint, focal);
//     });

//     test('currentLevelIndex is reset to -1', () {
//       final next = state.applyDelta(delta: 0.1, focalPoint: focal);
//       expect(next.currentLevelIndex, -1);
//     });
//   });

//   // ---------------------------------------------------------------------------
//   // advanceLevel
//   // ---------------------------------------------------------------------------
//   group('ZoomState - advanceLevel', () {
//     const focal = Offset(50, 50);
//     const levels = [1.0, 2.0, 4.0];

//     test('from index 0 → index 1 (scale 2.0)', () {
//       const state = ZoomState(levels: levels, currentLevelIndex: 0, scale: 1.0);
//       final next = state.advanceLevel(focalPoint: focal);
//       expect(next.currentLevelIndex, 1);
//       expect(next.scale, 2.0);
//     });

//     test('from index 1 → index 2 (scale 4.0)', () {
//       const state = ZoomState(levels: levels, currentLevelIndex: 1, scale: 2.0);
//       final next = state.advanceLevel(focalPoint: focal);
//       expect(next.currentLevelIndex, 2);
//       expect(next.scale, 4.0);
//     });

//     test('from index 2 (last) → wraps to index 0 (scale 1.0)', () {
//       const state = ZoomState(levels: levels, currentLevelIndex: 2, scale: 4.0);
//       final next = state.advanceLevel(focalPoint: focal);
//       expect(next.currentLevelIndex, 0);
//       expect(next.scale, 1.0);
//     });

//     test('full cycle: 0 → 1 → 2 → 0', () {
//       ZoomState s = const ZoomState(levels: levels, currentLevelIndex: 0);
//       s = s.advanceLevel(focalPoint: focal);
//       expect(s.currentLevelIndex, 1);
//       s = s.advanceLevel(focalPoint: focal);
//       expect(s.currentLevelIndex, 2);
//       s = s.advanceLevel(focalPoint: focal);
//       expect(s.currentLevelIndex, 0);
//       expect(s.scale, 1.0); // back to fit
//     });

//     test('focalPoint is stored in result', () {
//       const state = ZoomState(levels: levels, currentLevelIndex: 0);
//       final next = state.advanceLevel(focalPoint: focal);
//       expect(next.focalPoint, focal);
//     });
//   });

//   // ---------------------------------------------------------------------------
//   // nextLevelIndex
//   // ---------------------------------------------------------------------------
//   group('ZoomState - nextLevelIndex', () {
//     test('0 of 3 → 1', () {
//       const state = ZoomState(levels: [1.0, 2.0, 4.0], currentLevelIndex: 0);
//       expect(state.nextLevelIndex, 1);
//     });

//     test('2 of 3 (last) → 0 (wrap)', () {
//       const state = ZoomState(levels: [1.0, 2.0, 4.0], currentLevelIndex: 2);
//       expect(state.nextLevelIndex, 0);
//     });
//   });

//   // ---------------------------------------------------------------------------
//   // resetToFit
//   // ---------------------------------------------------------------------------
//   group('ZoomState - resetToFit', () {
//     test('returns scale of levels[0]', () {
//       const state = ZoomState(
//         levels: [1.0, 2.0, 4.0],
//         scale: 4.0,
//         currentLevelIndex: 2,
//       );
//       final reset = state.resetToFit();
//       expect(reset.scale, 1.0);
//     });

//     test('currentLevelIndex is 0 after reset', () {
//       const state = ZoomState(currentLevelIndex: 2, scale: 4.0);
//       final reset = state.resetToFit();
//       expect(reset.currentLevelIndex, 0);
//     });

//     test('focalPoint is Offset.zero after reset', () {
//       const state = ZoomState(
//         focalPoint: Offset(100, 200),
//         scale: 4.0,
//         currentLevelIndex: 2,
//       );
//       final reset = state.resetToFit();
//       expect(reset.focalPoint, Offset.zero);
//     });
//   });

//   // ---------------------------------------------------------------------------
//   // fitRectangle
//   // ---------------------------------------------------------------------------
//   group('ZoomState - fitRectangle', () {
//     const state = ZoomState(minScale: 0.5, maxScale: 10.0);

//     test('wide rect in square container → scale = container/rect width', () {
//       // Rect is 200x100, container is 400x400
//       // scaleX = 400/200 = 2.0, scaleY = 400/100 = 4.0 → min = 2.0
//       final result = state.fitRectangle(
//         contentRect: const Rect.fromLTWH(0, 0, 200, 100),
//         containerSize: const Size(400, 400),
//       );
//       expect(result.scale, closeTo(2.0, 1e-6));
//     });

//     test('tall rect in square container → scale = container/rect height', () {
//       // Rect is 100x200, container is 400x400
//       // scaleX = 4.0, scaleY = 2.0 → min = 2.0
//       final result = state.fitRectangle(
//         contentRect: const Rect.fromLTWH(0, 0, 100, 200),
//         containerSize: const Size(400, 400),
//       );
//       expect(result.scale, closeTo(2.0, 1e-6));
//     });

//     test('computed scale is clamped at maxScale', () {
//       // Tiny rect (5x5) in big container (400x400) → 80.0 → clamped to 10.0
//       final result = state.fitRectangle(
//         contentRect: const Rect.fromLTWH(0, 0, 5, 5),
//         containerSize: const Size(400, 400),
//       );
//       expect(result.scale, 10.0);
//     });

//     test('computed scale is clamped at minScale', () {
//       // Very large rect (5000x5000) in small container → tiny scale → 0.5
//       final result = state.fitRectangle(
//         contentRect: const Rect.fromLTWH(0, 0, 5000, 5000),
//         containerSize: const Size(100, 100),
//       );
//       expect(result.scale, 0.5);
//     });

//     test('focalPoint is center of contentRect', () {
//       final rect = const Rect.fromLTWH(100, 50, 200, 100);
//       final result = state.fitRectangle(
//         contentRect: rect,
//         containerSize: const Size(400, 400),
//       );
//       expect(result.focalPoint, rect.center);
//     });

//     test('currentLevelIndex is -1 after fitRectangle', () {
//       final result = state.fitRectangle(
//         contentRect: const Rect.fromLTWH(0, 0, 100, 100),
//         containerSize: const Size(400, 400),
//       );
//       expect(result.currentLevelIndex, -1);
//     });

//     test('empty contentRect returns original state unchanged', () {
//       final result = state.fitRectangle(
//         contentRect: Rect.zero,
//         containerSize: const Size(400, 400),
//       );
//       expect(result.scale, state.scale);
//     });

//     test('empty containerSize returns original state unchanged', () {
//       final result = state.fitRectangle(
//         contentRect: const Rect.fromLTWH(0, 0, 100, 100),
//         containerSize: Size.zero,
//       );
//       expect(result.scale, state.scale);
//     });
//   });

//   // ---------------------------------------------------------------------------
//   // Equality and hashCode
//   // ---------------------------------------------------------------------------
//   group('ZoomState - equality', () {
//     test('equal states are equal', () {
//       const a = ZoomState(scale: 2.0, focalPoint: Offset(10, 20));
//       const b = ZoomState(scale: 2.0, focalPoint: Offset(10, 20));
//       expect(a, equals(b));
//     });

//     test('different scale → not equal', () {
//       const a = ZoomState(scale: 2.0);
//       const b = ZoomState(scale: 3.0);
//       expect(a, isNot(equals(b)));
//     });

//     test('different focalPoint → not equal', () {
//       const a = ZoomState(focalPoint: Offset(10, 20));
//       const b = ZoomState(focalPoint: Offset(30, 40));
//       expect(a, isNot(equals(b)));
//     });

//     test('equal states have equal hashCode', () {
//       const a = ZoomState(scale: 2.0, focalPoint: Offset(10, 20));
//       const b = ZoomState(scale: 2.0, focalPoint: Offset(10, 20));
//       expect(a.hashCode, equals(b.hashCode));
//     });
//   });

//   // ---------------------------------------------------------------------------
//   // toString — smoke test
//   // ---------------------------------------------------------------------------
//   group('ZoomState - toString', () {
//     test('contains scale and level info', () {
//       const state = ZoomState(scale: 3.0, currentLevelIndex: 1);
//       final s = state.toString();
//       expect(s, contains('3.00'));
//       expect(s, contains('level:'));
//     });
//   });
// }

void main() {}
