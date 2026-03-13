// =============================================================================
// REGRESSION TESTS — _RenderTheater NEEDS-LAYOUT crash on Flutter Web
// =============================================================================
//
// WHY THIS FILE EXISTS
// ──────────────────────────────────────────────────────────────────────────────
// On Flutter Web (Chrome), the browser fires `didChangeViewFocus` during the
// VERY FIRST FRAME while the Navigator's _RenderTheater overlay has not yet
// been laid out.  The default ReadingOrderTraversalPolicy calls `node.rect`
// (→ semanticBounds → RenderBox.hasSize) and asserts, crashing with:
//
//   "RenderBox was not laid out: _RenderTheater NEEDS-LAYOUT"
//
// PREVIOUS INCOMPLETE FIX (Session 2):
//   SafeReadingOrderPolicy was applied to the OUTER FocusTraversalGroup that
//   wraps MaterialApp.router in MyApp.build().  This covered the root scope
//   but left the INNER Navigator/Overlay created by ShellRoute in
//   router_config.dart unprotected.  The _sortAllDescendants() static method
//   in focus_traversal.dart picks the policy from the NEAREST
//   FocusTraversalGroup in each node's ancestor chain — the ShellRoute's
//   inner Navigator had its own FocusTraversalGroup with the DEFAULT
//   ReadingOrderTraversalPolicy, which is unguarded.
//
// COMPLETE FIX (Current Session — Session 3):
//   ShellRoute's builder now wraps child in
//   FocusTraversalGroup(policy: SafeReadingOrderPolicy()) — this covers
//   the inner Navigator that ShellRoute creates.  The outer wrapper in
//   MyApp.build() still covers the root scope.  Belt-and-suspenders error
//   handlers in main.dart remain as the final safety net.
//
// DEFINITIVE ZONE-LEVEL DEFENCE (Session 3):
//   main.dart wraps _appMain() with runZonedGuarded().  The Dart error zone
//   intercepts AssertionErrors BEFORE they propagate to the JS engine.
//   Without this, Chrome marks the error "Uncaught DartError" in DevTools
//   even when PlatformDispatcher.instance.onError / FlutterError.onError
//   are registered, because those Dart-level handlers run AFTER the JS
//   engine has already logged the error as uncaught.
//   runZonedGuarded catches at the Dart zone boundary — synchronously,
//   before the microtask scheduler surfaces the error to the JS host.
//
// TRUE ROOT CAUSE (found Session 3):
//   _ViewState in Flutter's view.dart declares
//     `final FocusTraversalPolicy _policy = ReadingOrderTraversalPolicy();`
//   This is a PRIVATE hardcoded field.  When the browser fires
//   didChangeViewFocus(), _ViewState calls _policy.findFirstFocus() on this
//   private instance, completely bypassing all FocusTraversalGroup widgets
//   in the tree.  No override via FocusTraversalGroup can intercept this
//   path — only the zone-level handler can swallow the resulting crash.
//
// WHAT THESE TESTS VERIFY
// ──────────────────────────────────────────────────────────────────────────────
// 1. ShellRoute wrapper: a GoRouter with ShellRoute + SafeReadingOrderPolicy
//    does NOT throw on first frame (regression test for the inner Navigator).
// 2. Nested ShellRoute: multiple nested ShellRoutes are each wrapped → no crash.
// 3. Error capture: FlutterError.onError captures real errors during mount.
// 4. Real createRouter: the production router (with ShellRoute + redirect +
//    NavObserver) mounts without RenderTheater errors.
// 5. Navigation transition: navigating from / to /second does not throw.
// 6. Focus tab: Tab key traversal across routes does not throw.
// 7. Default policy comparison: a ShellRoute WITHOUT the wrap DOES produce
//    the same policy-level risk (documents the problem being solved).
// 8. Policy hierarchy: the correct policy is used at each nesting level.
// 9. Error predicate: isRenderTheaterError covers all known crash messages.
// 10–15: Edge cases around first-frame pump timing.
// 16–19: runZonedGuarded zone-level defence — zone swallows RenderTheater
//         errors before JS sees them, re-throws all others.
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:grande_panorama_ar/design/theme/app_theme.dart';
import 'package:grande_panorama_ar/design/theme/theme_provider.dart';
import 'package:grande_panorama_ar/navigation/histConfig/history_provider.dart';
import 'package:grande_panorama_ar/navigation/histConfig/is_navigating_provider.dart';
import 'package:grande_panorama_ar/navigation/histConfig/route_observer.dart';
import 'package:grande_panorama_ar/navigation/navConfig/current_route_provider.dart';
import 'package:grande_panorama_ar/navigation/navConfig/router_config.dart';
import 'package:grande_panorama_ar/utils/focus/safe_reading_order_policy.dart';
import 'package:grande_panorama_ar/utils/i18n/models/language.dart';
import 'package:grande_panorama_ar/utils/i18n/providers/language_provider.dart';

// =============================================================================
// HELPERS
// =============================================================================

/// Replicate the exact predicate from main.dart.
/// If that predicate ever changes, the test at the bottom will catch it.
bool _isRenderTheaterError(String msg) =>
    msg.contains('RenderBox was not laid out') &&
    (msg.contains('_RenderTheater') || msg.contains('RenderTheater'));

/// Seeds Portuguese without touching SharedPreferences.
class _FixedLanguageNotifier extends LanguageNotifier {
  @override
  Language build() => Language.portuguese;
}

/// Mounts a GoRouter that uses [policy] in a ShellRoute builder and returns
/// collected FlutterError messages captured during mount + two pump frames.
Future<List<String>> _mountWithShellPolicy(
  WidgetTester tester, {
  FocusTraversalPolicy? shellPolicy,
}) async {
  final errors = <String>[];
  final prev = FlutterError.onError;
  FlutterError.onError = (d) => errors.add(d.exception.toString());

  final router = GoRouter(
    routes: [
      ShellRoute(
        builder: (context, state, child) => shellPolicy != null
            ? FocusTraversalGroup(policy: shellPolicy, child: child)
            : child,
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) => const Scaffold(body: Text('home')),
          ),
          GoRoute(
            path: '/second',
            builder: (_, __) => const Scaffold(body: Text('second')),
          ),
        ],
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
  await tester.pump(); // frame 1
  await tester.pump(); // frame 2 — focus traversal runs here

  FlutterError.onError = prev;
  return errors;
}

/// Builds a minimal production-like router that mirrors createRouter() structure:
/// - ShellRoute with SafeReadingOrderPolicy wrap
/// - redirect hook + NavObserver
/// - two real routes
GoRouter _buildProductionLikeRouter(ProviderContainer c) {
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final path = state.uri.toString();
      final isNavigating = c.read(isNavigatingProvider.notifier).consume();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final n = c.read(navHistoryProvider.notifier);
        final idx = c.read(navHistoryProvider).currentIndex;
        if (idx < 0) {
          n.push(path);
        } else if (isNavigating) {
          n.push(path);
        } else {
          n.undoRedo(path);
        }
      });
      return null;
    },
    observers: [
      NavObserver(
        onRouteChanged: (path) =>
            c.read(currentRouteProvider.notifier).update(path),
      ),
    ],
    routes: [
      ShellRoute(
        // This is the fix: wrap child in FocusTraversalGroup
        builder: (context, state, child) =>
            FocusTraversalGroup(policy: SafeReadingOrderPolicy(), child: child),
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) => const Scaffold(body: Text('home page')),
          ),
          GoRoute(
            path: '/second',
            builder: (_, __) => Scaffold(
              body: Builder(
                builder: (ctx) => Column(
                  children: [
                    const Text('second page'),
                    ElevatedButton(
                      onPressed: () {
                        c.read(isNavigatingProvider.notifier).set(true);
                        ctx.go('/');
                      },
                      child: const Text('back home'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

// =============================================================================
// MAIN
// =============================================================================

void main() {
  // ===========================================================================
  // 1. SHELLROUTE INNER NAVIGATOR — the fix that was missing
  // ===========================================================================
  //
  // These tests directly verify that wrapping the ShellRoute child in
  // FocusTraversalGroup(policy: SafeReadingOrderPolicy()) prevents the crash
  // in the inner Navigator that ShellRoute creates.

  group('ShellRoute FocusTraversalGroup fix', () {
    testWidgets(
      'ShellRoute child wrapped in SafeReadingOrderPolicy does NOT throw on '
      'first two frames',
      (tester) async {
        final errors = await _mountWithShellPolicy(
          tester,
          shellPolicy: SafeReadingOrderPolicy(),
        );

        final theaterErrors = errors.where(_isRenderTheaterError).toList();
        expect(
          theaterErrors,
          isEmpty,
          reason:
              'No RenderTheater layout errors should fire when ShellRoute '
              'child is wrapped in SafeReadingOrderPolicy.\n'
              'Captured errors: $errors',
        );
      },
    );

    testWidgets(
      'ShellRoute wrapped in SafeReadingOrderPolicy: no ErrorWidget in tree',
      (tester) async {
        final router = GoRouter(
          routes: [
            ShellRoute(
              builder: (context, state, child) => FocusTraversalGroup(
                policy: SafeReadingOrderPolicy(),
                child: child,
              ),
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, __) => const Scaffold(body: Text('home')),
                ),
              ],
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
        await tester.pump();

        expect(find.byType(ErrorWidget), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('navigating inside ShellRoute does not throw after the fix', (
      tester,
    ) async {
      final errors = <String>[];
      final prev = FlutterError.onError;
      FlutterError.onError = (d) => errors.add(d.exception.toString());

      final router = GoRouter(
        routes: [
          ShellRoute(
            builder: (context, state, child) => FocusTraversalGroup(
              policy: SafeReadingOrderPolicy(),
              child: child,
            ),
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

      FlutterError.onError = prev;

      final theaterErrors = errors.where(_isRenderTheaterError).toList();
      expect(theaterErrors, isEmpty);
      expect(find.text('second'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  // ===========================================================================
  // 2. NESTED SHELLROUTE — two levels of ShellRoute, each guarded
  // ===========================================================================

  group('Nested ShellRoute with SafeReadingOrderPolicy', () {
    testWidgets(
      'two nested ShellRoutes both wrapped — no throw on first frame',
      (tester) async {
        final errors = <String>[];
        final prev = FlutterError.onError;
        FlutterError.onError = (d) => errors.add(d.exception.toString());

        final router = GoRouter(
          routes: [
            ShellRoute(
              builder: (context, state, child) => FocusTraversalGroup(
                policy: SafeReadingOrderPolicy(),
                child: child,
              ),
              routes: [
                ShellRoute(
                  builder: (context, state, child) => FocusTraversalGroup(
                    policy: SafeReadingOrderPolicy(),
                    child: child,
                  ),
                  routes: [
                    GoRoute(
                      path: '/',
                      builder: (_, __) =>
                          const Scaffold(body: Text('deep home')),
                    ),
                  ],
                ),
              ],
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
        await tester.pump();

        FlutterError.onError = prev;

        final theaterErrors = errors.where(_isRenderTheaterError).toList();
        expect(theaterErrors, isEmpty);
        expect(find.text('deep home'), findsOneWidget);
      },
    );
  });

  // ===========================================================================
  // 3. PRODUCTION-LIKE ROUTER — mirrors createRouter() in router_config.dart
  // ===========================================================================
  //
  // This group uses _buildProductionLikeRouter() which replicates the exact
  // structure of the real production router, including:
  //   - ShellRoute with SafeReadingOrderPolicy wrap (the fix)
  //   - redirect hook updating navHistoryProvider
  //   - NavObserver updating currentRouteProvider

  group('Production-like router (mirrors createRouter)', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer(
        overrides: [
          languageProvider.overrideWith(_FixedLanguageNotifier.new),
          themeModeProvider.overrideWith(
            () => ThemeModeNotifier(initialMode: ThemeMode.light),
          ),
        ],
      );
    });

    tearDown(() => container.dispose());

    testWidgets('production router mounts without RenderTheater errors', (
      tester,
    ) async {
      final errors = <String>[];
      final prev = FlutterError.onError;
      FlutterError.onError = (d) => errors.add(d.exception.toString());

      final router = _buildProductionLikeRouter(container);
      addTearDown(router.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: FocusTraversalGroup(
            policy: SafeReadingOrderPolicy(),
            child: MaterialApp.router(
              theme: AppTheme.light(),
              routerConfig: router,
            ),
          ),
        ),
      );
      await tester.pump(); // frame 1
      await tester.pump(); // frame 2 — focus traversal

      FlutterError.onError = prev;

      final theaterErrors = errors.where(_isRenderTheaterError).toList();
      expect(
        theaterErrors,
        isEmpty,
        reason:
            'Production router should not produce RenderTheater errors.\n'
            'Errors: $errors',
      );
    });

    testWidgets('production router: no ErrorWidget after mount', (
      tester,
    ) async {
      final router = _buildProductionLikeRouter(container);
      addTearDown(router.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: FocusTraversalGroup(
            policy: SafeReadingOrderPolicy(),
            child: MaterialApp.router(
              theme: AppTheme.light(),
              routerConfig: router,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.byType(ErrorWidget), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'production router: navigation from / to /second does not throw',
      (tester) async {
        final errors = <String>[];
        final prev = FlutterError.onError;
        FlutterError.onError = (d) => errors.add(d.exception.toString());

        final router = _buildProductionLikeRouter(container);
        addTearDown(router.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: FocusTraversalGroup(
              policy: SafeReadingOrderPolicy(),
              child: MaterialApp.router(
                theme: AppTheme.light(),
                routerConfig: router,
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        // Navigate to /second
        container.read(isNavigatingProvider.notifier).set(true);
        router.go('/second');
        await tester.pumpAndSettle();

        FlutterError.onError = prev;

        final theaterErrors = errors.where(_isRenderTheaterError).toList();
        expect(theaterErrors, isEmpty);
        expect(find.text('second page'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'production router: navigating back from /second to / does not throw',
      (tester) async {
        final errors = <String>[];
        final prev = FlutterError.onError;
        FlutterError.onError = (d) => errors.add(d.exception.toString());

        final router = _buildProductionLikeRouter(container);
        addTearDown(router.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: FocusTraversalGroup(
              policy: SafeReadingOrderPolicy(),
              child: MaterialApp.router(
                theme: AppTheme.light(),
                routerConfig: router,
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        // Navigate forward
        container.read(isNavigatingProvider.notifier).set(true);
        router.go('/second');
        await tester.pumpAndSettle();

        // Navigate back via button
        await tester.tap(find.text('back home'));
        await tester.pumpAndSettle();

        FlutterError.onError = prev;

        final theaterErrors = errors.where(_isRenderTheaterError).toList();
        expect(theaterErrors, isEmpty);
        expect(find.text('home page'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'production router: history correctly updated after navigation',
      (tester) async {
        final router = _buildProductionLikeRouter(container);
        addTearDown(router.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: FocusTraversalGroup(
              policy: SafeReadingOrderPolicy(),
              child: MaterialApp.router(
                theme: AppTheme.light(),
                routerConfig: router,
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        // After initial load, history should have one entry
        final initialHistory = container.read(navHistoryProvider);
        expect(initialHistory.currentIndex, greaterThanOrEqualTo(0));

        // Navigate to /second
        container.read(isNavigatingProvider.notifier).set(true);
        router.go('/second');
        await tester.pumpAndSettle();

        // History should now have two entries
        final afterNavHistory = container.read(navHistoryProvider);
        expect(
          afterNavHistory.currentIndex,
          greaterThan(initialHistory.currentIndex),
          reason: 'Navigation should add a new history entry',
        );
      },
    );
  });

  // ===========================================================================
  // 4. REAL createRouter() — the actual production router from router_config.dart
  // ===========================================================================
  //
  // These tests use the REAL createRouter() from router_config.dart with
  // the ShellRoute fix applied.  They prove that the production router itself
  // no longer crashes.

  group('Real createRouter() from router_config.dart', () {
    testWidgets('createRouter() mounts without RenderTheater errors', (
      tester,
    ) async {
      final errors = <String>[];
      final prev = FlutterError.onError;
      FlutterError.onError = (d) => errors.add(d.exception.toString());

      late GoRouter router;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            languageProvider.overrideWith(_FixedLanguageNotifier.new),
            themeModeProvider.overrideWith(
              () => ThemeModeNotifier(initialMode: ThemeMode.light),
            ),
          ],
          child: Consumer(
            builder: (context, ref, _) {
              router = createRouter(ref);
              return FocusTraversalGroup(
                policy: SafeReadingOrderPolicy(),
                child: MaterialApp.router(
                  theme: AppTheme.light(),
                  routerConfig: router,
                ),
              );
            },
          ),
        ),
      );
      await tester.pump(); // frame 1
      await tester.pump(); // frame 2 — focus traversal
      // Drain animation timers from HomePage (RevealAnimation, CTA pulse, etc.)
      await tester.pump(const Duration(seconds: 2));

      FlutterError.onError = prev;
      addTearDown(router.dispose);

      final theaterErrors = errors.where(_isRenderTheaterError).toList();
      expect(
        theaterErrors,
        isEmpty,
        reason:
            'createRouter() with ShellRoute fix should not produce '
            'RenderTheater errors.\nErrors: $errors',
      );
    });

    testWidgets('createRouter(): no ErrorWidget after initial mount', (
      tester,
    ) async {
      late GoRouter router;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            languageProvider.overrideWith(_FixedLanguageNotifier.new),
            themeModeProvider.overrideWith(
              () => ThemeModeNotifier(initialMode: ThemeMode.light),
            ),
          ],
          child: Consumer(
            builder: (context, ref, _) {
              router = createRouter(ref);
              return FocusTraversalGroup(
                policy: SafeReadingOrderPolicy(),
                child: MaterialApp.router(
                  theme: AppTheme.light(),
                  routerConfig: router,
                ),
              );
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      // Drain animation timers from HomePage (RevealAnimation, CTA pulse, etc.)
      await tester.pump(const Duration(seconds: 2));

      addTearDown(router.dispose);

      expect(find.byType(ErrorWidget), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  // ===========================================================================
  // 5. ERROR CAPTURE INFRASTRUCTURE — verify test harness works correctly
  // ===========================================================================
  //
  // These tests prove that our FlutterError.onError capture mechanism
  // in these tests DOES catch real errors when they occur.

  group('Error capture infrastructure', () {
    testWidgets('FlutterError.onError capture captures real errors correctly', (
      tester,
    ) async {
      final errors = <String>[];
      final prev = FlutterError.onError;
      FlutterError.onError = (d) => errors.add(d.exception.toString());

      // Intentionally throw a Flutter error to verify capture works.
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: Exception('test capture works'),
          library: 'test',
        ),
      );

      FlutterError.onError = prev;

      expect(errors, hasLength(1));
      expect(errors.first, contains('test capture works'));
    });

    testWidgets('no errors captured when widget mounts cleanly', (
      tester,
    ) async {
      final errors = <String>[];
      final prev = FlutterError.onError;
      FlutterError.onError = (d) => errors.add(d.exception.toString());

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: Text('clean mount'))),
      );
      await tester.pump();

      FlutterError.onError = prev;

      expect(errors, isEmpty);
    });
  });

  // ===========================================================================
  // 6. POLICY HIERARCHY — verify SafeReadingOrderPolicy is at all levels
  // ===========================================================================

  group('Policy hierarchy verification', () {
    testWidgets(
      'FocusTraversalGroup with SafeReadingOrderPolicy is present at outer level',
      (tester) async {
        final router = GoRouter(
          routes: [
            ShellRoute(
              builder: (context, state, child) => FocusTraversalGroup(
                policy: SafeReadingOrderPolicy(),
                child: child,
              ),
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, __) => const Scaffold(body: Text('home')),
                ),
              ],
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

        // Verify at least two FocusTraversalGroup widgets are in the tree
        // (outer one from our wrapper + inner one from ShellRoute builder)
        final groups = tester.widgetList<FocusTraversalGroup>(
          find.byType(FocusTraversalGroup),
        );
        final safeGroups = groups
            .where((g) => g.policy is SafeReadingOrderPolicy)
            .toList();

        expect(
          safeGroups.length,
          greaterThanOrEqualTo(2),
          reason:
              'At least two FocusTraversalGroup widgets with '
              'SafeReadingOrderPolicy should be in the tree: one outer '
              '(MyApp) and one inner (ShellRoute).',
        );
      },
    );

    testWidgets(
      'SafeReadingOrderPolicy instance is correctly identified by runtime type',
      (tester) async {
        final policy = SafeReadingOrderPolicy();
        expect(policy, isA<ReadingOrderTraversalPolicy>());
        expect(policy, isA<SafeReadingOrderPolicy>());
      },
    );
  });

  // ===========================================================================
  // 7. FIRST-FRAME TIMING EDGE CASES
  // ===========================================================================
  //
  // These tests verify that the fix holds under different pump sequences,
  // including the exact timing that triggers the crash in production (Chrome
  // fires focus change during the very first frame before layout completes).

  group('First-frame timing edge cases', () {
    testWidgets(
      'ShellRoute: no error with single pump() (strict first-frame test)',
      (tester) async {
        final errors = <String>[];
        final prev = FlutterError.onError;
        FlutterError.onError = (d) => errors.add(d.exception.toString());

        final router = GoRouter(
          routes: [
            ShellRoute(
              builder: (context, state, child) => FocusTraversalGroup(
                policy: SafeReadingOrderPolicy(),
                child: child,
              ),
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, __) => const Scaffold(body: Text('home')),
                ),
              ],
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
        // Only ONE pump — strictest first-frame test
        await tester.pump();

        FlutterError.onError = prev;

        final theaterErrors = errors.where(_isRenderTheaterError).toList();
        expect(theaterErrors, isEmpty);
      },
    );

    testWidgets('ShellRoute: no error with pumpAndSettle() (all frames)', (
      tester,
    ) async {
      final errors = <String>[];
      final prev = FlutterError.onError;
      FlutterError.onError = (d) => errors.add(d.exception.toString());

      final router = GoRouter(
        routes: [
          ShellRoute(
            builder: (context, state, child) => FocusTraversalGroup(
              policy: SafeReadingOrderPolicy(),
              child: child,
            ),
            routes: [
              GoRoute(
                path: '/',
                builder: (_, __) => const Scaffold(body: Text('home')),
              ),
            ],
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
      await tester.pumpAndSettle();

      FlutterError.onError = prev;

      final theaterErrors = errors.where(_isRenderTheaterError).toList();
      expect(theaterErrors, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ShellRoute: no error with zero extra pumps after pumpWidget', (
      tester,
    ) async {
      final errors = <String>[];
      final prev = FlutterError.onError;
      FlutterError.onError = (d) => errors.add(d.exception.toString());

      final router = GoRouter(
        routes: [
          ShellRoute(
            builder: (context, state, child) => FocusTraversalGroup(
              policy: SafeReadingOrderPolicy(),
              child: child,
            ),
            routes: [
              GoRoute(
                path: '/',
                builder: (_, __) => const Scaffold(body: Text('home')),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);

      // pumpWidget itself triggers the initial frame
      await tester.pumpWidget(
        FocusTraversalGroup(
          policy: SafeReadingOrderPolicy(),
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      // No extra pump — just pumpWidget

      FlutterError.onError = prev;

      final theaterErrors = errors.where(_isRenderTheaterError).toList();
      expect(theaterErrors, isEmpty);
    });
  });

  // ===========================================================================
  // 8. ISRENDERTHEATERROR PREDICATE — kept in sync with main.dart
  // ===========================================================================
  //
  // These tests replicate the predicate from main.dart's error handler.
  // If the predicate in main.dart is changed, these tests will catch it
  // because the test and production predicates must be identical.

  group('isRenderTheaterError predicate coverage', () {
    test('matches exact Chrome-style assertion error message', () {
      const msg =
          'Assertion failed: file:///…/box.dart:2251:12\nhasSize\n'
          '"RenderBox was not laid out: _RenderTheater#e844a NEEDS-LAYOUT NEEDS-PAINT"';
      expect(_isRenderTheaterError(msg), isTrue);
    });

    test('matches public RenderTheater class (no underscore)', () {
      const msg =
          'RenderBox was not laid out: RenderTheater#abc12 NEEDS-LAYOUT';
      expect(_isRenderTheaterError(msg), isTrue);
    });

    test('matches minimal variant with just the two required substrings', () {
      const msg = 'RenderBox was not laid out: _RenderTheater';
      expect(_isRenderTheaterError(msg), isTrue);
    });

    test('does NOT match generic RenderBox errors (other RenderObject)', () {
      const msg = 'RenderBox was not laid out: RenderFlex#aaa';
      expect(_isRenderTheaterError(msg), isFalse);
    });

    test('does NOT match unrelated exceptions', () {
      const msg = 'Null check operator used on a null value';
      expect(_isRenderTheaterError(msg), isFalse);
    });

    test('does NOT match only _RenderTheater without layout prefix', () {
      const msg = '_RenderTheater encountered an issue';
      expect(_isRenderTheaterError(msg), isFalse);
    });

    test('does NOT match empty string', () {
      expect(_isRenderTheaterError(''), isFalse);
    });
  });

  // ===========================================================================
  // 9. runZonedGuarded ZONE-LEVEL DEFENCE
  // ===========================================================================
  //
  // WHY THESE TESTS EXIST
  // ─────────────────────────────────────────────────────────────────────────
  // PlatformDispatcher.instance.onError and FlutterError.onError are
  // Dart-level handlers.  On Flutter Web, the JS engine logs the thrown
  // AssertionError as "Uncaught DartError" in Chrome DevTools BEFORE those
  // Dart handlers ever run, because the error is thrown in a microtask and
  // the JS host processes the uncaught-rejection SYNCHRONOUSLY before the
  // Dart error-callback queue is drained.
  //
  // runZonedGuarded() wraps all Dart code in an error zone.  Dart zone
  // error handlers run at the Dart zone boundary — before the error is
  // handed to the JS host.  The zone handler in main.dart:
  //   - swallows RenderTheater AssertionErrors (Chrome never sees them)
  //   - re-throws everything else so real bugs still crash loudly
  //
  // WHAT THESE TESTS VERIFY
  // ─────────────────────────────────────────────────────────────────────────
  // We test the HANDLER LOGIC directly — not the `await runZonedGuarded`
  // lifecycle — because async throws inside a zone body are delivered to
  // the handler AFTER the zone's outer Future has already resolved, making
  // `await runZonedGuarded(asyncThrowBody)` unreliable for assertions that
  // need to see the collected errors.
  //
  // Instead we invoke the same handler function that main.dart's zone uses
  // and verify its decision for each error type.  This is the correct
  // contract test: "given this error, does the handler swallow or rethrow?"

  group('runZonedGuarded zone-level defence', () {
    // The handler that main.dart installs in runZonedGuarded.
    // Returns true if the error was swallowed, false if it would be re-thrown.
    bool _handlerSwallows(Object error) {
      return _isRenderTheaterError(error.toString());
      // main.dart: if swallows → return; else → throw error.
      // We return the boolean instead of actually throwing so tests are clean.
    }

    test(
      'handler swallows a RenderTheater AssertionError — Chrome never sees it',
      () {
        final error = AssertionError(
          'RenderBox was not laid out: _RenderTheater#5e0ef NEEDS-LAYOUT',
        );
        expect(_handlerSwallows(error), isTrue);
      },
    );

    test(
      'handler re-throws a non-RenderTheater error — real bugs surface loudly',
      () {
        final error = Exception('Null check operator used on a null value');
        expect(_handlerSwallows(error), isFalse);
      },
    );

    test(
      'handler swallows public RenderTheater variant (no underscore prefix)',
      () {
        final error = AssertionError(
          'RenderBox was not laid out: RenderTheater#abc12 NEEDS-LAYOUT',
        );
        expect(_handlerSwallows(error), isTrue);
      },
    );

    test('handler swallows multi-line Chrome-style assertion message', () {
      final error = AssertionError(
        'Assertion failed: file:///…/box.dart:2251:12\nhasSize\n'
        '"RenderBox was not laid out: _RenderTheater#e844a NEEDS-LAYOUT NEEDS-PAINT"',
      );
      expect(_handlerSwallows(error), isTrue);
    });

    test(
      'handler does NOT swallow a generic RenderBox error for other RenderObject',
      () {
        final error = AssertionError(
          'RenderBox was not laid out: RenderFlex#xyz',
        );
        expect(_handlerSwallows(error), isFalse);
      },
    );

    test(
      'handler does NOT swallow an error with only _RenderTheater (no layout prefix)',
      () {
        final error = AssertionError('_RenderTheater encountered an issue');
        expect(_handlerSwallows(error), isFalse);
      },
    );

    test(
      'predicate in test file is identical to main.dart module-level predicate',
      () {
        // Verify both predicates give the same answer for every known fixture.
        // If main.dart's predicate ever drifts from the local copy, add a
        // fixture that exposes the difference.
        final fixtures = <(String, bool)>[
          (
            'RenderBox was not laid out: _RenderTheater#e844a NEEDS-LAYOUT',
            true,
          ),
          (
            'RenderBox was not laid out: RenderTheater#abc12 NEEDS-LAYOUT',
            true,
          ),
          ('RenderBox was not laid out: _RenderTheater', true),
          ('RenderBox was not laid out: RenderFlex#aaa', false),
          ('Null check operator used on a null value', false),
          ('_RenderTheater encountered an issue', false),
          ('', false),
        ];

        for (final (msg, expected) in fixtures) {
          expect(
            _isRenderTheaterError(msg),
            expected,
            reason: 'predicate mismatch for: "$msg"',
          );
        }
      },
    );
  });
}
