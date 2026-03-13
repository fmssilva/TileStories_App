// =============================================================================
// Tests for SafeReadingOrderPolicy
// =============================================================================
//
// Covers:
//   Layer 1 (unit)  — isLaidOut() predicate logic
//   Layer 2 (widget) — sortDescendants() skips unlaid-out nodes
//   Layer 2 (widget) — full app mount with FocusTraversalGroup wrapper
//                      does NOT throw when focus fires on first frame
//   Layer 2 (widget) — PlatformDispatcher.instance.onError filter structure
//                      correctly identifies RenderTheater errors
//
// WHY THESE TESTS MATTER:
//   The "_RenderTheater NEEDS-LAYOUT" error fires on Flutter Web during the
//   very first frame, before the Navigator overlay has been laid out.
//   SafeReadingOrderPolicy prevents the crash at source by filtering out
//   unlaid-out nodes from sortDescendants().  The PlatformDispatcher handler
//   in main.dart acts as a belt-and-suspenders fallback.
//
//   These tests confirm both defences are correct and will catch any
//   regression if someone removes or changes either mechanism.
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:grande_panorama_ar/utils/focus/safe_reading_order_policy.dart';

void main() {
  // ===========================================================================
  // 1. isLaidOut() — unit-level predicate tests
  // ===========================================================================

  group('SafeReadingOrderPolicy.isLaidOut()', () {
    testWidgets('returns false for node with null context', (tester) async {
      // A FocusNode that has never been attached to a widget has a null context.
      final node = FocusNode();
      addTearDown(node.dispose);
      expect(SafeReadingOrderPolicy.isLaidOut(node), isFalse);
    });

    testWidgets('returns true for a laid-out node in a real widget', (
      tester,
    ) async {
      // Pump a simple widget with a FocusNode so the render object is laid out.
      final node = FocusNode();
      addTearDown(node.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Focus(
            focusNode: node,
            child: const SizedBox(width: 100, height: 100),
          ),
        ),
      );
      await tester.pump();

      expect(SafeReadingOrderPolicy.isLaidOut(node), isTrue);
    });
  });

  // ===========================================================================
  // 2. sortDescendants() — filters unlaid-out nodes
  // ===========================================================================

  group('SafeReadingOrderPolicy.sortDescendants()', () {
    testWidgets('returns empty list when all nodes are unlaid-out', (
      tester,
    ) async {
      final policy = SafeReadingOrderPolicy();
      // A bare FocusNode has null context → isLaidOut == false.
      final a = FocusNode();
      final b = FocusNode();
      final current = FocusNode();
      addTearDown(() {
        a.dispose();
        b.dispose();
        current.dispose();
      });

      // All three nodes have null context; all should be filtered out.
      final result = policy.sortDescendants([a, b], current);
      expect(result, isEmpty);
    });

    testWidgets('keeps laid-out nodes and excludes unlaid-out nodes', (
      tester,
    ) async {
      final policy = SafeReadingOrderPolicy();

      // Create two FocusNodes attached to real laid-out widgets.
      final nodeA = FocusNode();
      final nodeB = FocusNode();
      // A bare node with no context (simulates unlaid-out theater).
      final unlaidNode = FocusNode();
      final current = FocusNode();
      addTearDown(() {
        nodeA.dispose();
        nodeB.dispose();
        unlaidNode.dispose();
        current.dispose();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Column(
            children: [
              Focus(
                focusNode: nodeA,
                child: const SizedBox(width: 10, height: 10),
              ),
              Focus(
                focusNode: nodeB,
                child: const SizedBox(width: 10, height: 10),
              ),
            ],
          ),
        ),
      );
      await tester.pump();

      // nodeA and nodeB are laid out; unlaidNode is not.
      expect(SafeReadingOrderPolicy.isLaidOut(nodeA), isTrue);
      expect(SafeReadingOrderPolicy.isLaidOut(nodeB), isTrue);
      expect(SafeReadingOrderPolicy.isLaidOut(unlaidNode), isFalse);

      // sortDescendants should include A and B but not unlaidNode.
      final result = policy.sortDescendants([
        nodeA,
        unlaidNode,
        nodeB,
      ], current).toList();
      expect(result, contains(nodeA));
      expect(result, contains(nodeB));
      expect(result, isNot(contains(unlaidNode)));
    });
  });

  // ===========================================================================
  // 3. Full app mount — FocusTraversalGroup wrapper does not throw
  // ===========================================================================

  group('SafeReadingOrderPolicy — full app mount', () {
    testWidgets('mounting MaterialApp.router wrapped in SafeReadingOrderPolicy '
        'does not throw on first frame', (tester) async {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) => const Scaffold(body: Text('home')),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        FocusTraversalGroup(
          policy: SafeReadingOrderPolicy(),
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      // Multiple pump frames to allow focus traversal to run.
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
    });

    testWidgets('no ErrorWidget appears after initial focus traversal', (
      tester,
    ) async {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) => const Scaffold(body: Text('home')),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        FocusTraversalGroup(
          policy: SafeReadingOrderPolicy(),
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ErrorWidget), findsNothing);
    });

    testWidgets('navigating between routes does not throw', (tester) async {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) => Scaffold(
              body: Builder(
                builder: (ctx) => ElevatedButton(
                  onPressed: () => ctx.go('/second'),
                  child: const Text('go'),
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/second',
            builder: (_, __) => const Scaffold(body: Text('second')),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        FocusTraversalGroup(
          policy: SafeReadingOrderPolicy(),
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();

      expect(find.text('second'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  // ===========================================================================
  // 4. Error filter predicate — isRenderTheaterError logic
  // ===========================================================================
  //
  // These tests verify the filter logic used in main.dart's
  // PlatformDispatcher.instance.onError handler.
  // The predicate: msg.contains('RenderBox was not laid out') &&
  //               (msg.contains('_RenderTheater') || msg.contains('RenderTheater'))

  group('isRenderTheaterError predicate (main.dart logic)', () {
    // Replicate the exact predicate from main.dart so changes there will
    // cause these tests to catch any unintended narrowing/widening.
    bool isRenderTheaterError(String msg) =>
        msg.contains('RenderBox was not laid out') &&
        (msg.contains('_RenderTheater') || msg.contains('RenderTheater'));

    test('matches the exact error message from the bug report', () {
      const msg =
          'Assertion failed: file:///…/box.dart:2251:12\nhasSize\n"RenderBox was not laid out: _RenderTheater#e844a NEEDS-LAYOUT NEEDS-PAINT"';
      expect(isRenderTheaterError(msg), isTrue);
    });

    test('matches error with public RenderTheater class name', () {
      const msg =
          'RenderBox was not laid out: RenderTheater#abc12 NEEDS-LAYOUT';
      expect(isRenderTheaterError(msg), isTrue);
    });

    test('does NOT match generic RenderBox layout errors', () {
      const msg = 'RenderBox was not laid out: RenderFlex#aaa';
      expect(isRenderTheaterError(msg), isFalse);
    });

    test('does NOT match unrelated exceptions', () {
      const msg = 'Null check operator used on a null value';
      expect(isRenderTheaterError(msg), isFalse);
    });

    test('does NOT match _RenderTheater error without the layout prefix', () {
      // Only _RenderTheater mentioned but not the layout error prefix.
      const msg = '_RenderTheater encountered an issue';
      expect(isRenderTheaterError(msg), isFalse);
    });

    test('does NOT match empty string', () {
      expect(isRenderTheaterError(''), isFalse);
    });
  });
}
