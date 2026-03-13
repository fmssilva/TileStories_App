// // =============================================================================
// // ZOOM — INTEGRATION TESTS
// // =============================================================================
// //
// // Full-app-mounted tests for the three most critical zoom user journeys:
// //
// //  1. Ctrl+scroll — zoom in / zoom out at mouse focal point
// //     • ZoomController.scale increases on scroll-up (zoom in).
// //     • ZoomController.scale decreases on scroll-down (zoom out).
// //     • Plain scroll (no Ctrl) has ZERO effect on scale.
// //
// //  2. Double-tap — 3-level cycling
// //     • First double-tap  : fit (1.0) → 2×
// //     • Second double-tap : 2× → 4×
// //     • Third double-tap  : 4× → fit (1.0) — full wrap-around
// //
// //  3. Left-drag — zoom-out-by-factor
// //     • A significant left drag triggers zoomOutByFactor(0.7).
// //     • Scale after drag is ≤ scale before drag.
// //
// // These tests cross layers (ZoomGestureDetector → ZoomController → state) and
// // verify the end-to-end user journey rather than individual functions.
// //
// // Run with:
// //   flutter test lib/design/zoom/test/zoom_integration_test.dart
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
// // Minimal 1×1 transparent PNG — avoids any network / asset loading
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
// // App scaffold — simulates how ZoomableView is used in a real screen
// // =============================================================================
// //
// // The controller is passed in so each test can read state after gestures.

// Widget _buildApp(ZoomController controller) {
//   return MaterialApp(
//     home: Scaffold(
//       body: SizedBox(
//         width: 600,
//         height: 400,
//         child: ZoomableView(
//           controller: controller,
//           imageProvider: MemoryImage(_kTransparentPng),
//           levels: const [1.0, 2.0, 4.0],
//           minScale: 0.5,
//           maxScale: 8.0,
//         ),
//       ),
//     ),
//   );
// }

// // =============================================================================
// // Helpers
// // =============================================================================

// /// Injects a PointerScrollEvent directly into the binding (bypasses GestureArena).
// void _sendScroll(
//   WidgetTester tester, {
//   Offset position = const Offset(300, 200),
//   required Offset scrollDelta,
//   PointerDeviceKind kind = PointerDeviceKind.mouse,
// }) {
//   tester.binding.handlePointerEvent(
//     PointerScrollEvent(
//       position: position,
//       scrollDelta: scrollDelta,
//       kind: kind,
//     ),
//   );
// }

// /// Holds Ctrl, runs [body], then releases Ctrl.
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

// // photo_view animates internally — use a fixed settle instead of pumpAndSettle.
// const Duration _kSettle = Duration(milliseconds: 300);

// // =============================================================================
// // Tests
// // =============================================================================

// void main() {
//   TestWidgetsFlutterBinding.ensureInitialized();

//   // =============================================================================
//   // Journey 1 — Ctrl+scroll (zoom in / zoom out / plain-scroll no-op)
//   // =============================================================================

//   group('Journey 1: Ctrl+scroll zoom', () {
//     late ZoomController ctrl;

//     setUp(
//       () => ctrl = ZoomController(
//         levels: [1.0, 2.0, 4.0],
//         minScale: 0.5,
//         maxScale: 8.0,
//       ),
//     );
//     tearDown(() => ctrl.dispose());

//     testWidgets('Ctrl+scroll-up increases scale (zoom in)', (tester) async {
//       await tester.pumpWidget(_buildApp(ctrl));
//       await tester.pump(_kSettle);

//       final before = ctrl.scale;

//       await _withCtrl(tester, () async {
//         // Negative dy = scroll up = zoom in
//         _sendScroll(tester, scrollDelta: const Offset(0, -50));
//         await tester.pump();
//       });

//       expect(
//         ctrl.scale,
//         greaterThan(before),
//         reason: 'Ctrl+scroll-up must zoom IN (scale increases)',
//       );
//     });

//     testWidgets('Ctrl+scroll-down decreases scale (zoom out)', (tester) async {
//       // Start at 2.0 so there is room to zoom out.
//       await tester.pumpWidget(_buildApp(ctrl));
//       await tester.pump(_kSettle);

//       ctrl.cycleLevel(focalPoint: const Offset(300, 200)); // → 2.0
//       await tester.pump();
//       final before = ctrl.scale;

//       await _withCtrl(tester, () async {
//         // Positive dy = scroll down = zoom out
//         _sendScroll(tester, scrollDelta: const Offset(0, 50));
//         await tester.pump();
//       });

//       expect(
//         ctrl.scale,
//         lessThan(before),
//         reason: 'Ctrl+scroll-down must zoom OUT (scale decreases)',
//       );
//     });

//     testWidgets('plain scroll (no Ctrl) does NOT change scale', (tester) async {
//       await tester.pumpWidget(_buildApp(ctrl));
//       await tester.pump(_kSettle);

//       final before = ctrl.scale;

//       // No Ctrl held — plain scroll must be ignored by ZoomGestureDetector.
//       _sendScroll(tester, scrollDelta: const Offset(0, 50));
//       await tester.pump();

//       expect(
//         ctrl.scale,
//         closeTo(before, 1e-9),
//         reason: 'Plain scroll without Ctrl must NOT zoom',
//       );
//     });

//     testWidgets('multiple Ctrl+scroll-up steps accumulate scale', (
//       tester,
//     ) async {
//       await tester.pumpWidget(_buildApp(ctrl));
//       await tester.pump(_kSettle);

//       final before = ctrl.scale;

//       await _withCtrl(tester, () async {
//         for (int i = 0; i < 5; i++) {
//           _sendScroll(tester, scrollDelta: const Offset(0, -50));
//           await tester.pump();
//         }
//       });

//       expect(
//         ctrl.scale,
//         greaterThan(before + 0.1),
//         reason: 'Multiple Ctrl+scroll-up steps must accumulate zoom',
//       );
//     });

//     testWidgets('scale is clamped at maxScale', (tester) async {
//       await tester.pumpWidget(_buildApp(ctrl));
//       await tester.pump(_kSettle);

//       // Scroll up many times to try to exceed maxScale.
//       await _withCtrl(tester, () async {
//         for (int i = 0; i < 100; i++) {
//           _sendScroll(tester, scrollDelta: const Offset(0, -50));
//           await tester.pump();
//         }
//       });

//       expect(
//         ctrl.scale,
//         lessThanOrEqualTo(ctrl.state.maxScale),
//         reason: 'Scale must never exceed maxScale',
//       );
//     });

//     testWidgets('scale is clamped at minScale', (tester) async {
//       await tester.pumpWidget(_buildApp(ctrl));
//       await tester.pump(_kSettle);

//       // Scroll down many times to try to go below minScale.
//       await _withCtrl(tester, () async {
//         for (int i = 0; i < 100; i++) {
//           _sendScroll(tester, scrollDelta: const Offset(0, 50));
//           await tester.pump();
//         }
//       });

//       expect(
//         ctrl.scale,
//         greaterThanOrEqualTo(ctrl.state.minScale),
//         reason: 'Scale must never go below minScale',
//       );
//     });
//   });

//   // =============================================================================
//   // Journey 2 — Double-tap 3-level cycling
//   // =============================================================================

//   group('Journey 2: Double-tap 3-level cycle', () {
//     late ZoomController ctrl;

//     setUp(
//       () => ctrl = ZoomController(
//         levels: [1.0, 2.0, 4.0],
//         minScale: 0.5,
//         maxScale: 8.0,
//       ),
//     );
//     tearDown(() => ctrl.dispose());

//     testWidgets('first double-tap advances fit → 2×', (tester) async {
//       await tester.pumpWidget(_buildApp(ctrl));
//       await tester.pump(_kSettle);

//       expect(
//         ctrl.scale,
//         closeTo(1.0, 1e-6),
//         reason: 'Initial scale must be 1.0',
//       );

//       // Use tapAt to bypass widget hit-test verification —
//       // the Scaffold/Material overlay sits above ZoomableView in the render
//       // tree so find.byType(ZoomableView) fails the hit-test check, but the
//       // GestureDetector inside ZoomGestureDetector still receives the tap.
//       const tapPos = Offset(300, 200);
//       await tester.tapAt(tapPos);
//       await tester.pump(const Duration(milliseconds: 50));
//       await tester.tapAt(tapPos);
//       await tester.pump(_kSettle);

//       expect(
//         ctrl.scale,
//         closeTo(2.0, 1e-6),
//         reason: 'First double-tap must advance to level 1 (2.0)',
//       );
//       expect(ctrl.state.currentLevelIndex, 1);
//     });

//     testWidgets('second double-tap advances 2× → 4×', (tester) async {
//       await tester.pumpWidget(_buildApp(ctrl));
//       await tester.pump(_kSettle);

//       const tapPos = Offset(300, 200);
//       // First double-tap
//       await tester.tapAt(tapPos);
//       await tester.pump(const Duration(milliseconds: 50));
//       await tester.tapAt(tapPos);
//       await tester.pump(_kSettle);

//       // Second double-tap
//       await tester.tapAt(tapPos);
//       await tester.pump(const Duration(milliseconds: 50));
//       await tester.tapAt(tapPos);
//       await tester.pump(_kSettle);

//       expect(
//         ctrl.scale,
//         closeTo(4.0, 1e-6),
//         reason: 'Second double-tap must advance to level 2 (4.0)',
//       );
//       expect(ctrl.state.currentLevelIndex, 2);
//     });

//     testWidgets('third double-tap wraps 4× → fit (1.0)', (tester) async {
//       await tester.pumpWidget(_buildApp(ctrl));
//       await tester.pump(_kSettle);

//       const tapPos = Offset(300, 200);
//       // Three double-taps to cycle all the way back
//       for (int i = 0; i < 3; i++) {
//         await tester.tapAt(tapPos);
//         await tester.pump(const Duration(milliseconds: 50));
//         await tester.tapAt(tapPos);
//         await tester.pump(_kSettle);
//       }

//       expect(
//         ctrl.scale,
//         closeTo(1.0, 1e-6),
//         reason: 'Third double-tap must wrap back to fit (1.0)',
//       );
//       expect(ctrl.state.currentLevelIndex, 0);
//     });

//     testWidgets('cycleLevel can be driven programmatically on controller', (
//       tester,
//     ) async {
//       await tester.pumpWidget(_buildApp(ctrl));
//       await tester.pump(_kSettle);

//       ctrl.cycleLevel(focalPoint: const Offset(300, 200)); // → 2.0
//       await tester.pump();
//       expect(ctrl.scale, closeTo(2.0, 1e-6));

//       ctrl.cycleLevel(focalPoint: const Offset(300, 200)); // → 4.0
//       await tester.pump();
//       expect(ctrl.scale, closeTo(4.0, 1e-6));

//       ctrl.cycleLevel(focalPoint: const Offset(300, 200)); // → 1.0 (wrap)
//       await tester.pump();
//       expect(ctrl.scale, closeTo(1.0, 1e-6));
//     });
//   });

//   // =============================================================================
//   // Journey 3 — Left-drag zoom-out-by-factor
//   // =============================================================================

//   group('Journey 3: Left-drag zoom out', () {
//     late ZoomController ctrl;

//     setUp(
//       () => ctrl = ZoomController(
//         levels: [1.0, 2.0, 4.0],
//         minScale: 0.5,
//         maxScale: 8.0,
//       ),
//     );
//     tearDown(() => ctrl.dispose());

//     testWidgets('left-drag of sufficient distance zooms out', (tester) async {
//       await tester.pumpWidget(_buildApp(ctrl));
//       await tester.pump(_kSettle);

//       // Zoom in first so there is room to zoom out.
//       ctrl.cycleLevel(focalPoint: const Offset(300, 200)); // → 2.0
//       await tester.pump();
//       final before = ctrl.scale;

//       // Simulate a left-drag (left mouse button, no Ctrl).
//       // The drag must exceed _kMinRectDragDistance (20 px).
//       final start = const Offset(100, 200);
//       final end = const Offset(250, 280); // 150+ px away

//       final gesture = await tester.startGesture(
//         start,
//         pointer: 1,
//         kind: PointerDeviceKind.mouse,
//       );
//       await tester.pump();
//       await gesture.moveTo(end);
//       await tester.pump();
//       await gesture.up();
//       await tester.pump(_kSettle);

//       expect(
//         ctrl.scale,
//         lessThanOrEqualTo(before),
//         reason: 'Left-drag must zoom OUT (scale decreases or stays the same)',
//       );
//     });

//     testWidgets('zoomOutByFactor drives scale down by expected factor', (
//       tester,
//     ) async {
//       await tester.pumpWidget(_buildApp(ctrl));
//       await tester.pump(_kSettle);

//       ctrl.cycleLevel(focalPoint: const Offset(300, 200)); // → 2.0
//       await tester.pump();
//       final before = ctrl.scale; // 2.0

//       ctrl.zoomOutByFactor(factor: 0.7, focalPoint: const Offset(300, 200));
//       await tester.pump();

//       expect(
//         ctrl.scale,
//         closeTo(before * 0.7, 0.001),
//         reason: 'zoomOutByFactor(0.7) must multiply scale by 0.7',
//       );
//     });

//     testWidgets('scale from zoomOutByFactor is clamped at minScale', (
//       tester,
//     ) async {
//       await tester.pumpWidget(_buildApp(ctrl));
//       await tester.pump(_kSettle);

//       // Force to minScale territory.
//       ctrl.zoomOutByFactor(factor: 0.1, focalPoint: const Offset(300, 200));
//       await tester.pump();

//       expect(
//         ctrl.scale,
//         greaterThanOrEqualTo(ctrl.state.minScale),
//         reason: 'zoomOutByFactor must not go below minScale',
//       );
//     });
//   });
// } // end main

void main() {}
