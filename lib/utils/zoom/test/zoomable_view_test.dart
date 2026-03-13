// // =============================================================================
// // ZOOMABLE VIEW — WIDGET TESTS
// // =============================================================================
// //
// // Widget tests for [ZoomableView] and [ZoomGestureDetector].
// //
// // Tests in this file mount [ZoomableView] with a real [MemoryImage] and
// // exercise:
// //   • Widget mounts without crash
// //   • plain scroll does NOT call onScaleChanged
// //   • Ctrl + scroll DOES call onScaleChanged (via ZoomController)
// //   • Trackpad kind without Ctrl does NOT call onScaleChanged (page scrolls)
// //   • Two-finger pinch updates scale
// //   • Double-tap cycles through 3 levels
// //   • External ZoomController: scale readable from outside
// //   • Internal ZoomController: controller created and disposed automatically
// //
// // Run with:
// //   flutter test lib/design/zoom/test/zoomable_view_test.dart
// //
// // =============================================================================

// // ignore_for_file: depend_on_referenced_packages

// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:grande_panorama_ar/utils/zoom/zoom_controller.dart';
// import 'package:grande_panorama_ar/utils/zoom/zoomable_view.dart';

// // =============================================================================
// // Minimal 1x1 transparent PNG (identical to zoom_widget_test.dart helper)
// // =============================================================================

// final Uint8List _kTransparentPng = Uint8List.fromList([
//   0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, // PNG signature
//   0x00, 0x00, 0x00, 0x0d, 0x49, 0x48, 0x44, 0x52, // IHDR chunk
//   0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, // 1x1
//   0x08, 0x06, 0x00, 0x00, 0x00, 0x1f, 0x15, 0xc4, 0x89,
//   0x00, 0x00, 0x00, 0x0b, 0x49, 0x44, 0x41, 0x54, // IDAT chunk
//   0x08, 0xd7, 0x63, 0x60, 0x60, 0x00, 0x00, 0x00, 0x02, 0x00, 0x01,
//   0xe2, 0x21, 0xbc, 0x33,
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
//   0x82, // IEND
// ]);

// // =============================================================================
// // Helpers
// // =============================================================================

// Widget _buildTestWidget({
//   ZoomController? controller,
//   void Function(double)? onScaleChanged,
//   List<double> levels = const [1.0, 2.0, 4.0],
// }) {
//   return MaterialApp(
//     home: Scaffold(
//       body: SizedBox(
//         width: 400,
//         height: 400,
//         child: ZoomableView(
//           controller: controller,
//           imageProvider: MemoryImage(_kTransparentPng),
//           minScale: 0.5,
//           maxScale: 8.0,
//           levels: levels,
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

// // photo_view runs continuous animations — pump a fixed duration instead of
// // pumpAndSettle() to avoid infinite-loop timeout.
// const _kSettle = Duration(milliseconds: 300);

// // =============================================================================
// // Tests
// // =============================================================================

// void main() {
//   TestWidgetsFlutterBinding.ensureInitialized();

//   // ---------------------------------------------------------------------------
//   // Smoke test
//   // ---------------------------------------------------------------------------
//   group('ZoomableView - smoke', () {
//     testWidgets('mounts without crash', (tester) async {
//       await tester.pumpWidget(_buildTestWidget());
//       await tester.pump(_kSettle);
//       expect(find.byType(ZoomableView), findsOneWidget);
//     });

//     testWidgets('mounts with external controller without crash', (
//       tester,
//     ) async {
//       final ctrl = ZoomController();
//       addTearDown(ctrl.dispose);

//       await tester.pumpWidget(_buildTestWidget(controller: ctrl));
//       await tester.pump(_kSettle);
//       expect(find.byType(ZoomableView), findsOneWidget);
//     });
//   });

//   // ---------------------------------------------------------------------------
//   // Plain scroll does NOT zoom
//   // ---------------------------------------------------------------------------
//   group('ZoomableView - plain scroll does NOT zoom', () {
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
//   // Ctrl + scroll DOES zoom
//   // ---------------------------------------------------------------------------
//   group('ZoomableView - Ctrl + scroll DOES zoom', () {
//     testWidgets('Ctrl + scroll down - onScaleChanged called', (tester) async {
//       final scales = <double>[];
//       await tester.pumpWidget(_buildTestWidget(onScaleChanged: scales.add));
//       await tester.pump(_kSettle);

//       await _withCtrl(tester, () async {
//         _scroll(tester, scrollDelta: const Offset(0, 20));
//         await tester.pump();
//       });

//       expect(
//         scales,
//         isNotEmpty,
//         reason: 'Ctrl+scroll must trigger onScaleChanged.',
//       );
//     });

//     testWidgets('Ctrl + scroll up - onScaleChanged called', (tester) async {
//       final scales = <double>[];
//       await tester.pumpWidget(_buildTestWidget(onScaleChanged: scales.add));
//       await tester.pump(_kSettle);

//       await _withCtrl(tester, () async {
//         _scroll(tester, scrollDelta: const Offset(0, -20));
//         await tester.pump();
//       });

//       expect(scales, isNotEmpty);
//     });

//     testWidgets('Ctrl released - subsequent plain scroll does not zoom', (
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
//   // Trackpad kind WITHOUT Ctrl does NOT zoom
//   // ---------------------------------------------------------------------------
//   group('ZoomableView - trackpad without Ctrl does NOT zoom', () {
//     testWidgets('kind=trackpad without Ctrl - onScaleChanged NOT called', (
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
//   // External ZoomController: state is readable from outside
//   // ---------------------------------------------------------------------------
//   group('ZoomableView - external ZoomController', () {
//     testWidgets('Ctrl+scroll updates external controller scale', (
//       tester,
//     ) async {
//       final ctrl = ZoomController(minScale: 0.5, maxScale: 8.0);
//       addTearDown(ctrl.dispose);

//       await tester.pumpWidget(_buildTestWidget(controller: ctrl));
//       await tester.pump(_kSettle);

//       final before = ctrl.scale;

//       await _withCtrl(tester, () async {
//         _scroll(tester, scrollDelta: const Offset(0, -20));
//         await tester.pump();
//       });

//       expect(
//         ctrl.scale,
//         greaterThan(before),
//         reason: 'External controller should reflect Ctrl+scroll zoom-in.',
//       );
//     });

//     testWidgets('cycleLevel on controller changes scale', (tester) async {
//       final ctrl = ZoomController(
//         levels: [1.0, 2.0, 4.0],
//         minScale: 0.5,
//         maxScale: 8.0,
//       );
//       addTearDown(ctrl.dispose);

//       await tester.pumpWidget(_buildTestWidget(controller: ctrl));
//       await tester.pump(_kSettle);

//       final before = ctrl.scale;
//       ctrl.cycleLevel(focalPoint: Offset.zero);
//       await tester.pump();

//       expect(ctrl.scale, greaterThan(before));
//     });

//     testWidgets('reset on controller returns to fit scale', (tester) async {
//       final ctrl = ZoomController(
//         levels: [1.0, 2.0, 4.0],
//         minScale: 0.5,
//         maxScale: 8.0,
//       );
//       addTearDown(ctrl.dispose);

//       await tester.pumpWidget(_buildTestWidget(controller: ctrl));
//       await tester.pump(_kSettle);

//       ctrl.cycleLevel(focalPoint: Offset.zero);
//       ctrl.cycleLevel(focalPoint: Offset.zero); // → 4.0
//       ctrl.reset();
//       await tester.pump();

//       expect(ctrl.scale, closeTo(1.0, 1e-6));
//     });
//   });

//   // ---------------------------------------------------------------------------
//   // Two-finger pinch gesture
//   // ---------------------------------------------------------------------------
//   group('ZoomableView - two-finger pinch', () {
//     testWidgets('pinch open gesture does not crash', (tester) async {
//       await tester.pumpWidget(_buildTestWidget());
//       await tester.pump(_kSettle);

//       final center = const Offset(200, 200);
//       final gesture1 = await tester.startGesture(center - const Offset(50, 0));
//       final gesture2 = await tester.startGesture(center + const Offset(50, 0));
//       await tester.pump();
//       await gesture1.moveBy(const Offset(-50, 0));
//       await gesture2.moveBy(const Offset(50, 0));
//       await tester.pump();
//       await gesture1.up();
//       await gesture2.up();
//       await tester.pump(_kSettle);

//       expect(find.byType(ZoomableView), findsOneWidget);
//     });

//     testWidgets('single-finger drag does not crash', (tester) async {
//       await tester.pumpWidget(_buildTestWidget());
//       await tester.pump(_kSettle);

//       await tester.drag(find.byType(ZoomableView), const Offset(0, -100));
//       await tester.pump(_kSettle);

//       expect(find.byType(ZoomableView), findsOneWidget);
//     });
//   });

//   // ---------------------------------------------------------------------------
//   // onScaleChanged callback
//   // ---------------------------------------------------------------------------
//   group('ZoomableView - onScaleChanged', () {
//     testWidgets('onScaleChanged is fired after Ctrl+scroll', (tester) async {
//       double? lastScale;
//       await tester.pumpWidget(
//         _buildTestWidget(onScaleChanged: (s) => lastScale = s),
//       );
//       await tester.pump(_kSettle);

//       await _withCtrl(tester, () async {
//         _scroll(tester, scrollDelta: const Offset(0, -20));
//         await tester.pump();
//       });

//       expect(lastScale, isNotNull);
//       expect(lastScale, greaterThan(1.0));
//     });
//   });
// }

void main() {}
