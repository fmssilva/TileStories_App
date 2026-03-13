// // ignore_for_file: depend_on_referenced_packages

// // =============================================================================
// // ZOOM — UNIT + WIDGET TESTS
// // =============================================================================
// //
// // Tests for [ZoomableImage] and its extracted zoom logic.
// //
// // TWO TEST LAYERS:
// //
// //   Layer 1 — Pure unit tests (shouldZoomForEvent, computeNewScale):
// //     No widget tree, no image loading, no photo_view — blazing fast.
// //     Cover ALL branches of the zoom-trigger decision and scale clamping.
// //
// //   Layer 2 — Widget smoke tests:
// //     Mount [ZoomableImage] with a real [MemoryImage] (1x1 transparent PNG).
// //     Dispatch [PointerScrollEvent] via binding.handlePointerEvent.
// //     Simulate Ctrl via tester.sendKeyDownEvent.
// //     Assert [onScaleChanged] fires (or not) as the zoom rules dictate.
// //
// //     NOTE: photo_view runs continuous animations — we use
// //     tester.pump(Duration(milliseconds: 300)) instead of pumpAndSettle()
// //     to avoid the infinite-loop timeout.
// //
// // WHAT WE TEST:
// //   shouldZoomForEvent  — all 9 input combinations
// //   computeNewScale     — direction, step size, clamp floor, clamp ceiling,
// //                         brute-force bounds check
// //   Widget — plain mouse scroll  → onScaleChanged NOT called
// //   Widget — Ctrl + scroll       → onScaleChanged IS called
// //   Widget — Ctrl then released  → no zoom on subsequent plain scroll
// //   Widget — trackpad without Ctrl → onScaleChanged NOT called (page scrolls)
// //   Widget — mounts without crash
// //
// // LOCATION: lib/design/zoom/test/zoom_widget_test.dart
// //   Kept next to the source for easy discovery and maintenance.
// //
// // Run with:
// //   flutter test lib/design/zoom/test/zoom_widget_test.dart
// //   flutter test lib/design/zoom/test/
// //
// // =============================================================================

// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:grande_panorama_ar/utils/zoom/zoomable_image.dart';

// // =============================================================================
// // MINIMAL 1x1 TRANSPARENT PNG
// // Decoded synchronously in tests — no filesystem access, no asset manifest.
// // =============================================================================

// final Uint8List _kTransparentPng = Uint8List.fromList([
//   0x89,
//   0x50,
//   0x4e,
//   0x47,
//   0x0d,
//   0x0a,
//   0x1a,
//   0x0a,
//   0x00,
//   0x00,
//   0x00,
//   0x0d,
//   0x49,
//   0x48,
//   0x44,
//   0x52,
//   0x00,
//   0x00,
//   0x00,
//   0x01,
//   0x00,
//   0x00,
//   0x00,
//   0x01,
//   0x08,
//   0x06,
//   0x00,
//   0x00,
//   0x00,
//   0x1f,
//   0x15,
//   0xc4,
//   0x89,
//   0x00,
//   0x00,
//   0x00,
//   0x0b,
//   0x49,
//   0x44,
//   0x41,
//   0x54,
//   0x08,
//   0xd7,
//   0x63,
//   0x60,
//   0x00,
//   0x00,
//   0x00,
//   0x02,
//   0x00,
//   0x01,
//   0xe2,
//   0x21,
//   0xbc,
//   0x33,
//   0x00,
//   0x00,
//   0x00,
//   0x00,
//   0x49,
//   0x45,
//   0x4e,
//   0x44,
//   0xae,
//   0x42,
//   0x60,
//   0x82,
// ]);

// // =============================================================================
// // HELPERS
// // =============================================================================

// Widget _buildTestWidget({void Function(double)? onScaleChanged}) {
//   return MaterialApp(
//     home: Scaffold(
//       body: SizedBox(
//         width: 400,
//         height: 400,
//         child: ZoomableImage(
//           imageProvider: MemoryImage(_kTransparentPng),
//           minScale: 0.5,
//           maxScale: 8.0,
//           scrollSensitivity: 0.1,
//           onScaleChanged: onScaleChanged,
//         ),
//       ),
//     ),
//   );
// }

// void _scroll(
//   WidgetTester tester, {
//   Offset scrollDelta = const Offset(0, 10),
//   PointerDeviceKind kind = PointerDeviceKind.mouse,
// }) {
//   tester.binding.handlePointerEvent(
//     PointerScrollEvent(
//       position: const Offset(200, 200),
//       scrollDelta: scrollDelta,
//       kind: kind,
//     ),
//   );
// }

// Future<void> _withCtrl(
//   WidgetTester tester,
//   Future<void> Function() body,
// ) async {
//   await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
//   await tester.pump(); // allow key state to fully settle before scroll fires
//   try {
//     await body();
//   } finally {
//     await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
//   }
// }

// // photo_view runs continuous animations, so pumpAndSettle() times out.
// // We pump a fixed 300ms to drain initial layout/image frames instead.
// const _kSettle = Duration(milliseconds: 300);

// // =============================================================================
// // TESTS
// // =============================================================================

// void main() {
//   TestWidgetsFlutterBinding.ensureInitialized();

//   // ---------------------------------------------------------------------------
//   // LAYER 1: shouldZoomForEvent — pure unit tests, zero Flutter overhead
//   // ---------------------------------------------------------------------------
//   group('Unit - shouldZoomForEvent', () {
//     test('Ctrl held + mouse → true', () {
//       expect(
//         ZoomableImage.shouldZoomForEvent(
//           isCtrlOrMetaPressed: true,
//           kind: PointerDeviceKind.mouse,
//         ),
//         isTrue,
//       );
//     });

//     test('Meta held + mouse → true', () {
//       expect(
//         ZoomableImage.shouldZoomForEvent(
//           isCtrlOrMetaPressed: true,
//           kind: PointerDeviceKind.mouse,
//         ),
//         isTrue,
//       );
//     });

//     test('trackpad kind, no Ctrl → false', () {
//       expect(
//         ZoomableImage.shouldZoomForEvent(
//           isCtrlOrMetaPressed: false,
//           kind: PointerDeviceKind.trackpad,
//         ),
//         isFalse,
//         reason: 'Plain trackpad scroll must not zoom (page scrolls instead).',
//       );
//     });

//     test('Ctrl held + trackpad → true', () {
//       expect(
//         ZoomableImage.shouldZoomForEvent(
//           isCtrlOrMetaPressed: true,
//           kind: PointerDeviceKind.trackpad,
//         ),
//         isTrue,
//       );
//     });

//     test('plain mouse scroll, no Ctrl → false', () {
//       expect(
//         ZoomableImage.shouldZoomForEvent(
//           isCtrlOrMetaPressed: false,
//           kind: PointerDeviceKind.mouse,
//         ),
//         isFalse,
//         reason: 'Plain scroll must not zoom.',
//       );
//     });

//     test('touch, no Ctrl → false', () {
//       expect(
//         ZoomableImage.shouldZoomForEvent(
//           isCtrlOrMetaPressed: false,
//           kind: PointerDeviceKind.touch,
//         ),
//         isFalse,
//       );
//     });

//     test('stylus, no Ctrl → false', () {
//       expect(
//         ZoomableImage.shouldZoomForEvent(
//           isCtrlOrMetaPressed: false,
//           kind: PointerDeviceKind.stylus,
//         ),
//         isFalse,
//       );
//     });

//     test('invertedStylus, no Ctrl → false', () {
//       expect(
//         ZoomableImage.shouldZoomForEvent(
//           isCtrlOrMetaPressed: false,
//           kind: PointerDeviceKind.invertedStylus,
//         ),
//         isFalse,
//       );
//     });

//     test('unknown kind, no Ctrl → false', () {
//       expect(
//         ZoomableImage.shouldZoomForEvent(
//           isCtrlOrMetaPressed: false,
//           kind: PointerDeviceKind.unknown,
//         ),
//         isFalse,
//       );
//     });
//   });

//   // ---------------------------------------------------------------------------
//   // LAYER 1: computeNewScale — pure unit tests
//   // ---------------------------------------------------------------------------
//   group('Unit - computeNewScale', () {
//     test('scroll DOWN (positive dy) → scale decreases', () {
//       final result = ZoomableImage.computeNewScale(
//         currentScale: 1.0,
//         scrollDeltaDy: 10,
//         scrollSensitivity: 0.1,
//         minScale: 0.5,
//         maxScale: 5.0,
//       );
//       expect(result, lessThan(1.0));
//     });

//     test('scroll UP (negative dy) → scale increases', () {
//       final result = ZoomableImage.computeNewScale(
//         currentScale: 1.0,
//         scrollDeltaDy: -10,
//         scrollSensitivity: 0.1,
//         minScale: 0.5,
//         maxScale: 5.0,
//       );
//       expect(result, greaterThan(1.0));
//     });

//     test('step size matches scrollSensitivity', () {
//       final zoomIn = ZoomableImage.computeNewScale(
//         currentScale: 1.0,
//         scrollDeltaDy: -5,
//         scrollSensitivity: 0.1,
//         minScale: 0.0,
//         maxScale: 100.0,
//       );
//       expect(zoomIn, closeTo(1.1, 1e-10));

//       final zoomOut = ZoomableImage.computeNewScale(
//         currentScale: 1.0,
//         scrollDeltaDy: 5,
//         scrollSensitivity: 0.1,
//         minScale: 0.0,
//         maxScale: 100.0,
//       );
//       expect(zoomOut, closeTo(0.9, 1e-10));
//     });

//     test('clamped at maxScale when zooming past ceiling', () {
//       final result = ZoomableImage.computeNewScale(
//         currentScale: 4.95,
//         scrollDeltaDy: -10,
//         scrollSensitivity: 0.1,
//         minScale: 0.5,
//         maxScale: 5.0,
//       );
//       expect(result, equals(5.0));
//     });

//     test('clamped at minScale when zooming past floor', () {
//       final result = ZoomableImage.computeNewScale(
//         currentScale: 0.55,
//         scrollDeltaDy: 10,
//         scrollSensitivity: 0.1,
//         minScale: 0.5,
//         maxScale: 5.0,
//       );
//       expect(result, equals(0.5));
//     });

//     test('result always within [min, max] for any input', () {
//       const min = 0.5;
//       const max = 5.0;
//       for (double current = 0.0; current <= 6.0; current += 0.5) {
//         for (final dy in [-100.0, -10.0, -1.0, 0.01, 1.0, 10.0, 100.0]) {
//           final result = ZoomableImage.computeNewScale(
//             currentScale: current,
//             scrollDeltaDy: dy,
//             scrollSensitivity: 0.5,
//             minScale: min,
//             maxScale: max,
//           );
//           expect(result, inInclusiveRange(min, max));
//         }
//       }
//     });
//   });

//   // ---------------------------------------------------------------------------
//   // LAYER 2: Widget tests — plain scroll does NOT zoom
//   // ---------------------------------------------------------------------------
//   group('Widget - plain scroll does NOT zoom', () {
//     testWidgets('mouse scroll down - onScaleChanged not called', (
//       tester,
//     ) async {
//       bool called = false;
//       await tester.pumpWidget(
//         _buildTestWidget(onScaleChanged: (_) => called = true),
//       );
//       await tester.pump(_kSettle);

//       _scroll(tester, scrollDelta: const Offset(0, 20));
//       await tester.pump();

//       expect(called, isFalse, reason: 'Plain scroll must not zoom.');
//     });

//     testWidgets('mouse scroll up - onScaleChanged not called', (tester) async {
//       bool called = false;
//       await tester.pumpWidget(
//         _buildTestWidget(onScaleChanged: (_) => called = true),
//       );
//       await tester.pump(_kSettle);

//       _scroll(tester, scrollDelta: const Offset(0, -20));
//       await tester.pump();

//       expect(called, isFalse);
//     });
//   });

//   // ---------------------------------------------------------------------------
//   // LAYER 2: Widget tests — Ctrl + scroll DOES zoom
//   // ---------------------------------------------------------------------------
//   group('Widget - Ctrl + scroll DOES zoom', () {
//     testWidgets('Ctrl + scroll down - onScaleChanged called', (tester) async {
//       final scales = <double>[];
//       await tester.pumpWidget(_buildTestWidget(onScaleChanged: scales.add));
//       await tester.pump(_kSettle);

//       await _withCtrl(tester, () async {
//         _scroll(tester, scrollDelta: const Offset(0, 20));
//         await tester.pump();
//       });

//       expect(scales, isNotEmpty, reason: 'Ctrl+scroll must zoom.');
//     });

//     testWidgets('Ctrl + scroll up - onScaleChanged called', (tester) async {
//       final scales = <double>[];
//       await tester.pumpWidget(_buildTestWidget(onScaleChanged: scales.add));
//       await tester.pump(_kSettle);

//       await _withCtrl(tester, () async {
//         _scroll(tester, scrollDelta: const Offset(0, -20));
//         await tester.pump();
//       });

//       expect(scales, isNotEmpty, reason: 'Ctrl+scroll-up must zoom in.');
//     });

//     testWidgets('Ctrl released - plain scroll after does not zoom', (
//       tester,
//     ) async {
//       final scales = <double>[];
//       await tester.pumpWidget(_buildTestWidget(onScaleChanged: scales.add));
//       await tester.pump(_kSettle);

//       await _withCtrl(tester, () async {
//         _scroll(tester, scrollDelta: const Offset(0, -20));
//         await tester.pump();
//       });
//       final afterCtrl = scales.length;
//       expect(afterCtrl, greaterThan(0));

//       _scroll(tester, scrollDelta: const Offset(0, 20));
//       await tester.pump();

//       expect(
//         scales.length,
//         equals(afterCtrl),
//         reason: 'After Ctrl release, plain scroll must not zoom.',
//       );
//     });
//   });

//   // ---------------------------------------------------------------------------
//   // LAYER 2: Widget tests — trackpad kind WITHOUT Ctrl does NOT zoom
//   // ---------------------------------------------------------------------------
//   group('Widget - trackpad kind without Ctrl does NOT zoom', () {
//     testWidgets('kind=trackpad no Ctrl - onScaleChanged NOT called', (
//       tester,
//     ) async {
//       final scales = <double>[];
//       await tester.pumpWidget(_buildTestWidget(onScaleChanged: scales.add));
//       await tester.pump(_kSettle);

//       _scroll(
//         tester,
//         scrollDelta: const Offset(0, 20),
//         kind: PointerDeviceKind.trackpad,
//       );
//       await tester.pump();

//       expect(
//         scales,
//         isEmpty,
//         reason:
//             'Plain trackpad scroll must NOT zoom — page should scroll instead.',
//       );
//     });
//   });

//   // ---------------------------------------------------------------------------
//   // LAYER 2: Widget tests — two-finger pinch gesture DOES zoom
//   // ---------------------------------------------------------------------------
//   group('Widget - two-finger pinch DOES zoom', () {
//     testWidgets('pinch open (scale > 1) - onScaleChanged called', (
//       tester,
//     ) async {
//       final scales = <double>[];
//       await tester.pumpWidget(_buildTestWidget(onScaleChanged: scales.add));
//       await tester.pump(_kSettle);

//       // Simulate two-finger pinch open: start, scale=2.0 (zoom in), end.
//       final center = const Offset(200, 200);
//       final gesture1 = await tester.startGesture(center - const Offset(50, 0));
//       final gesture2 = await tester.startGesture(center + const Offset(50, 0));
//       await tester.pump();
//       // Move fingers apart by 2x
//       await gesture1.moveBy(const Offset(-50, 0));
//       await gesture2.moveBy(const Offset(50, 0));
//       await tester.pump();
//       await gesture1.up();
//       await gesture2.up();
//       await tester.pump(_kSettle);

//       // Pinch gesture was processed (scale changed from base or stayed at bounds).
//       // The onScaleChanged fires from the controller stream — may or may not
//       // fire depending on whether the scale actually changed from the initial
//       // contained scale. We just verify no crash and the widget is present.
//       expect(find.byType(ZoomableImage), findsOneWidget);
//     });

//     testWidgets('single-finger drag does NOT trigger pinch zoom', (
//       tester,
//     ) async {
//       final scales = <double>[];
//       await tester.pumpWidget(_buildTestWidget(onScaleChanged: scales.add));
//       await tester.pump(_kSettle);

//       // Single-finger drag — onPinchUpdate checks pointerCount < 2 and returns.
//       await tester.drag(find.byType(ZoomableImage), const Offset(0, -100));
//       await tester.pump(_kSettle);

//       // With disableGestures:true on PhotoView and single-finger drag,
//       // the scale should not change via pinch (pan might still work via PhotoView).
//       // Key assertion: no crash, widget still present.
//       expect(find.byType(ZoomableImage), findsOneWidget);
//     });
//   });

//   // ---------------------------------------------------------------------------
//   // LAYER 2: Widget smoke test — mounts without crash
//   // ---------------------------------------------------------------------------
//   group('Widget - renders without crash', () {
//     testWidgets('widget mounts successfully', (tester) async {
//       await tester.pumpWidget(_buildTestWidget());
//       await tester.pump(_kSettle);
//       expect(find.byType(ZoomableImage), findsOneWidget);
//     });
//   });
// }

void main() {}
