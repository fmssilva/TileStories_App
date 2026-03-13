// // =============================================================================
// // ZOOM CONTROLLER — UNIT TESTS
// // =============================================================================
// //
// // Unit tests for [ZoomController] and its @visibleForTesting static helpers.

// // ignore_for_file: depend_on_referenced_packages
// //
// // TWO LAYERS:
// //
// //   Layer 1 — Static helpers (pure functions, zero Flutter overhead):
// //     computeScrollScale — direction, step, clamp
// //     computePinchScale  — dampening, clamp
// //     computeNextLevelIndex — cycling
// //     computeFitRectangleScale — aspect fit, clamp, empty guards
// //
// //   Layer 2 — Instance methods (ChangeNotifier mutations):
// //     zoomByDelta        — state changes, listeners notified
// //     cycleLevel         — level advances, scale matches level
// //     fitRectangle       — scale matches fit computation
// //     zoomOutByFactor    — scale reduced by factor
// //     reset              — returns to levels[0]
// //
// // Run with:
// //   flutter test lib/design/zoom/test/zoom_controller_test.dart
// //
// // =============================================================================

// import 'package:flutter/painting.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:grande_panorama_ar/utils/zoom/zoom_controller.dart';

// void main() {
//   // ---------------------------------------------------------------------------
//   // LAYER 1: computeScrollScale
//   // ---------------------------------------------------------------------------
//   group('Static - computeScrollScale', () {
//     test('positive dy (scroll down) → decreases scale', () {
//       final result = ZoomController.computeScrollScale(
//         currentScale: 2.0,
//         scrollDeltaDy: 10,
//         sensitivity: 0.1,
//         minScale: 0.5,
//         maxScale: 5.0,
//       );
//       expect(result, closeTo(1.9, 1e-10));
//     });

//     test('negative dy (scroll up) → increases scale', () {
//       final result = ZoomController.computeScrollScale(
//         currentScale: 2.0,
//         scrollDeltaDy: -10,
//         sensitivity: 0.1,
//         minScale: 0.5,
//         maxScale: 5.0,
//       );
//       expect(result, closeTo(2.1, 1e-10));
//     });

//     test('result is clamped at maxScale', () {
//       final result = ZoomController.computeScrollScale(
//         currentScale: 4.95,
//         scrollDeltaDy: -10,
//         sensitivity: 0.1,
//         minScale: 0.5,
//         maxScale: 5.0,
//       );
//       expect(result, 5.0);
//     });

//     test('result is clamped at minScale', () {
//       final result = ZoomController.computeScrollScale(
//         currentScale: 0.55,
//         scrollDeltaDy: 10,
//         sensitivity: 0.1,
//         minScale: 0.5,
//         maxScale: 5.0,
//       );
//       expect(result, 0.5);
//     });

//     test('result always within [min, max] for any input', () {
//       const min = 0.5;
//       const max = 5.0;
//       for (double current = 0.0; current <= 6.0; current += 0.5) {
//         for (final dy in [-100.0, -10.0, -1.0, 0.01, 1.0, 10.0, 100.0]) {
//           final result = ZoomController.computeScrollScale(
//             currentScale: current,
//             scrollDeltaDy: dy,
//             sensitivity: 0.5,
//             minScale: min,
//             maxScale: max,
//           );
//           expect(result, inInclusiveRange(min, max));
//         }
//       }
//     });
//   });

//   // ---------------------------------------------------------------------------
//   // LAYER 1: computePinchScale
//   // ---------------------------------------------------------------------------
//   group('Static - computePinchScale', () {
//     test('gesture scale 1.0 → no change', () {
//       final result = ZoomController.computePinchScale(
//         startScale: 2.0,
//         gestureScale: 1.0,
//         minScale: 0.5,
//         maxScale: 5.0,
//       );
//       expect(result, closeTo(2.0, 1e-6));
//     });

//     test('gesture scale > 1 → zooms in (from dampened multiply)', () {
//       // dampening = 0.7; dampened = 1 + (2.0 - 1) * 0.7 = 1.7
//       // result = 1.0 * 1.7 = 1.7
//       final result = ZoomController.computePinchScale(
//         startScale: 1.0,
//         gestureScale: 2.0,
//         minScale: 0.5,
//         maxScale: 5.0,
//       );
//       expect(result, closeTo(1.7, 1e-6));
//     });

//     test('gesture scale < 1 → zooms out', () {
//       // dampening = 0.7; dampened = 1 + (0.5 - 1) * 0.7 = 1 - 0.35 = 0.65
//       // result = 2.0 * 0.65 = 1.3
//       final result = ZoomController.computePinchScale(
//         startScale: 2.0,
//         gestureScale: 0.5,
//         minScale: 0.5,
//         maxScale: 5.0,
//       );
//       expect(result, closeTo(1.3, 1e-6));
//     });

//     test('result is clamped at maxScale', () {
//       final result = ZoomController.computePinchScale(
//         startScale: 4.0,
//         gestureScale: 5.0,
//         minScale: 0.5,
//         maxScale: 5.0,
//       );
//       expect(result, 5.0);
//     });

//     test('result is clamped at minScale', () {
//       final result = ZoomController.computePinchScale(
//         startScale: 1.0,
//         gestureScale: 0.1,
//         minScale: 0.5,
//         maxScale: 5.0,
//       );
//       expect(result, 0.5);
//     });

//     test('custom dampening 1.0 → direct multiply (no dampening)', () {
//       // dampened = 1 + (3.0 - 1) * 1.0 = 3.0; result = 1.0 * 3.0 = 3.0
//       final result = ZoomController.computePinchScale(
//         startScale: 1.0,
//         gestureScale: 3.0,
//         minScale: 0.5,
//         maxScale: 5.0,
//         dampening: 1.0,
//       );
//       expect(result, closeTo(3.0, 1e-6));
//     });
//   });

//   // ---------------------------------------------------------------------------
//   // LAYER 1: computeNextLevelIndex
//   // ---------------------------------------------------------------------------
//   group('Static - computeNextLevelIndex', () {
//     test('0 of 3 → 1', () {
//       expect(
//         ZoomController.computeNextLevelIndex(currentIndex: 0, totalLevels: 3),
//         1,
//       );
//     });

//     test('1 of 3 → 2', () {
//       expect(
//         ZoomController.computeNextLevelIndex(currentIndex: 1, totalLevels: 3),
//         2,
//       );
//     });

//     test('2 of 3 (last) → 0 (wrap)', () {
//       expect(
//         ZoomController.computeNextLevelIndex(currentIndex: 2, totalLevels: 3),
//         0,
//       );
//     });

//     test('0 of 2 → 1', () {
//       expect(
//         ZoomController.computeNextLevelIndex(currentIndex: 0, totalLevels: 2),
//         1,
//       );
//     });

//     test('1 of 2 (last) → 0', () {
//       expect(
//         ZoomController.computeNextLevelIndex(currentIndex: 1, totalLevels: 2),
//         0,
//       );
//     });
//   });

//   // ---------------------------------------------------------------------------
//   // LAYER 1: computeFitRectangleScale
//   // ---------------------------------------------------------------------------
//   group('Static - computeFitRectangleScale', () {
//     test('wide rect → limited by width (scaleX < scaleY)', () {
//       // Rect 200x100, container 400x400: scaleX=2, scaleY=4 → 2.0
//       final result = ZoomController.computeFitRectangleScale(
//         contentRect: const Rect.fromLTWH(0, 0, 200, 100),
//         containerSize: const Size(400, 400),
//         minScale: 0.5,
//         maxScale: 10.0,
//       );
//       expect(result, closeTo(2.0, 1e-6));
//     });

//     test('tall rect → limited by height (scaleY < scaleX)', () {
//       // Rect 100x200, container 400x400: scaleX=4, scaleY=2 → 2.0
//       final result = ZoomController.computeFitRectangleScale(
//         contentRect: const Rect.fromLTWH(0, 0, 100, 200),
//         containerSize: const Size(400, 400),
//         minScale: 0.5,
//         maxScale: 10.0,
//       );
//       expect(result, closeTo(2.0, 1e-6));
//     });

//     test('clamped at maxScale', () {
//       final result = ZoomController.computeFitRectangleScale(
//         contentRect: const Rect.fromLTWH(0, 0, 5, 5),
//         containerSize: const Size(400, 400),
//         minScale: 0.5,
//         maxScale: 10.0,
//       );
//       expect(result, 10.0);
//     });

//     test('clamped at minScale', () {
//       final result = ZoomController.computeFitRectangleScale(
//         contentRect: const Rect.fromLTWH(0, 0, 5000, 5000),
//         containerSize: const Size(100, 100),
//         minScale: 0.5,
//         maxScale: 10.0,
//       );
//       expect(result, 0.5);
//     });

//     test('empty rect returns minScale', () {
//       final result = ZoomController.computeFitRectangleScale(
//         contentRect: Rect.zero,
//         containerSize: const Size(400, 400),
//         minScale: 0.5,
//         maxScale: 10.0,
//       );
//       expect(result, 0.5);
//     });

//     test('empty container returns minScale', () {
//       final result = ZoomController.computeFitRectangleScale(
//         contentRect: const Rect.fromLTWH(0, 0, 100, 100),
//         containerSize: Size.zero,
//         minScale: 0.5,
//         maxScale: 10.0,
//       );
//       expect(result, 0.5);
//     });
//   });

//   // ---------------------------------------------------------------------------
//   // LAYER 2: ZoomController instance methods
//   // ---------------------------------------------------------------------------
//   group('ZoomController - zoomByDelta', () {
//     late ZoomController controller;

//     setUp(() {
//       controller = ZoomController(
//         levels: [1.0, 2.0, 4.0],
//         minScale: 0.5,
//         maxScale: 5.0,
//       );
//     });

//     tearDown(() => controller.dispose());

//     test('positive delta increases scale', () {
//       controller.zoomByDelta(delta: 0.5, focalPoint: Offset.zero);
//       expect(controller.scale, closeTo(1.5, 1e-6));
//     });

//     test('negative delta decreases scale', () {
//       controller.zoomByDelta(delta: -0.2, focalPoint: Offset.zero);
//       expect(controller.scale, closeTo(0.8, 1e-6));
//     });

//     test('clamped at maxScale', () {
//       controller.zoomByDelta(delta: 100, focalPoint: Offset.zero);
//       expect(controller.scale, 5.0);
//     });

//     test('clamped at minScale', () {
//       controller.zoomByDelta(delta: -100, focalPoint: Offset.zero);
//       expect(controller.scale, 0.5);
//     });

//     test('listener is notified', () {
//       var notified = false;
//       controller.addListener(() => notified = true);
//       controller.zoomByDelta(delta: 0.1, focalPoint: Offset.zero);
//       expect(notified, isTrue);
//     });

//     test('focalPoint is stored in state', () {
//       const focal = Offset(100, 200);
//       controller.zoomByDelta(delta: 0.1, focalPoint: focal);
//       expect(controller.state.focalPoint, focal);
//     });

//     test('same delta twice → listener fires twice', () {
//       var count = 0;
//       controller.addListener(() => count++);
//       controller.zoomByDelta(delta: 0.1, focalPoint: Offset.zero);
//       controller.zoomByDelta(delta: 0.1, focalPoint: Offset.zero);
//       expect(count, 2);
//     });
//   });

//   group('ZoomController - cycleLevel', () {
//     late ZoomController controller;

//     setUp(() {
//       controller = ZoomController(
//         levels: [1.0, 2.0, 4.0],
//         minScale: 0.8,
//         maxScale: 5.0,
//       );
//     });

//     tearDown(() => controller.dispose());

//     test('first cycle → level 1 (scale 2.0)', () {
//       controller.cycleLevel(focalPoint: Offset.zero);
//       expect(controller.scale, closeTo(2.0, 1e-6));
//       expect(controller.state.currentLevelIndex, 1);
//     });

//     test('second cycle → level 2 (scale 4.0)', () {
//       controller.cycleLevel(focalPoint: Offset.zero);
//       controller.cycleLevel(focalPoint: Offset.zero);
//       expect(controller.scale, closeTo(4.0, 1e-6));
//       expect(controller.state.currentLevelIndex, 2);
//     });

//     test('third cycle → wraps back to level 0 (scale 1.0)', () {
//       controller.cycleLevel(focalPoint: Offset.zero);
//       controller.cycleLevel(focalPoint: Offset.zero);
//       controller.cycleLevel(focalPoint: Offset.zero);
//       expect(controller.scale, closeTo(1.0, 1e-6));
//       expect(controller.state.currentLevelIndex, 0);
//     });

//     test('listener is notified on each cycle', () {
//       var count = 0;
//       controller.addListener(() => count++);
//       controller.cycleLevel(focalPoint: Offset.zero);
//       controller.cycleLevel(focalPoint: Offset.zero);
//       expect(count, 2);
//     });
//   });

//   group('ZoomController - fitRectangle', () {
//     late ZoomController controller;

//     setUp(() {
//       controller = ZoomController(
//         levels: [1.0, 2.0, 4.0],
//         minScale: 0.5,
//         maxScale: 10.0,
//       );
//     });

//     tearDown(() => controller.dispose());

//     test('sets scale to fit rect', () {
//       // Rect 200x200 in container 400x400 → scale 2.0
//       controller.fitRectangle(
//         contentRect: const Rect.fromLTWH(0, 0, 200, 200),
//         containerSize: const Size(400, 400),
//       );
//       expect(controller.scale, closeTo(2.0, 1e-6));
//     });

//     test('listener notified', () {
//       var notified = false;
//       controller.addListener(() => notified = true);
//       controller.fitRectangle(
//         contentRect: const Rect.fromLTWH(0, 0, 200, 200),
//         containerSize: const Size(400, 400),
//       );
//       expect(notified, isTrue);
//     });
//   });

//   group('ZoomController - zoomOutByFactor', () {
//     late ZoomController controller;

//     setUp(() {
//       controller = ZoomController(
//         levels: [1.0, 2.0, 4.0],
//         minScale: 0.5,
//         maxScale: 5.0,
//       );
//     });

//     tearDown(() => controller.dispose());

//     test('factor 0.5 halves the scale', () {
//       controller.cycleLevel(focalPoint: Offset.zero); // → 2.0
//       controller.zoomOutByFactor(factor: 0.5, focalPoint: Offset.zero);
//       expect(controller.scale, closeTo(1.0, 1e-6));
//     });

//     test('clamped at minScale', () {
//       controller.zoomOutByFactor(factor: 0.01, focalPoint: Offset.zero);
//       expect(controller.scale, 0.5);
//     });

//     test('listener notified', () {
//       var notified = false;
//       controller.addListener(() => notified = true);
//       controller.cycleLevel(focalPoint: Offset.zero); // go to 2.0 first
//       notified = false; // reset after cycleLevel
//       controller.zoomOutByFactor(factor: 0.7, focalPoint: Offset.zero);
//       expect(notified, isTrue);
//     });
//   });

//   group('ZoomController - reset', () {
//     late ZoomController controller;

//     setUp(() {
//       controller = ZoomController(
//         levels: [1.0, 2.0, 4.0],
//         minScale: 0.8,
//         maxScale: 5.0,
//       );
//     });

//     tearDown(() => controller.dispose());

//     test('reset returns scale to levels[0] (1.0)', () {
//       controller.cycleLevel(focalPoint: Offset.zero);
//       controller.cycleLevel(focalPoint: Offset.zero); // scale = 4.0
//       controller.reset();
//       expect(controller.scale, closeTo(1.0, 1e-6));
//     });

//     test('currentLevelIndex is 0 after reset', () {
//       controller.cycleLevel(focalPoint: Offset.zero);
//       controller.reset();
//       expect(controller.state.currentLevelIndex, 0);
//     });

//     test('listener notified on reset', () {
//       controller.cycleLevel(focalPoint: Offset.zero); // change first
//       var notified = false;
//       controller.addListener(() => notified = true);
//       controller.reset();
//       expect(notified, isTrue);
//     });
//   });

//   group('ZoomController - dispose', () {
//     test('dispose does not throw', () {
//       final controller = ZoomController();
//       expect(() => controller.dispose(), returnsNormally);
//     });
//   });
// }

void main() {}
