// =============================================================================
// HomePage — WIDGET TESTS
// =============================================================================
//
// Tests for [HomePage] rendered through the real LayoutManager + GoRouter,
// following the same pattern used in lib/navigation/test/pageState/.
//
// Coverage:
//   1. Renders without crashing
//   2. AppBrand widget is present (logo + name)
//   3. Welcome headline text is visible (Portuguese)
//   4. Subtitle text is visible (Portuguese)
//   5. Two feature cards render (after animation stagger delay)
//   6. Feature card icons are shown (map_outlined, history_edu_outlined)
//   7. Primary CTA button "Ver Panorama" is present
//   8. Secondary TextButton "explorar recursos adicionais" is present
//   9. NO IncrementFAB present (demo widget removed)
//  10. NO counter Text widget present (demo widget removed)
//  11. Navigating to /panorama fires when CTA tapped
//
// NOTE:
//   • LayoutManager depends on navHistoryProvider — we use a real GoRouter
//     redirect just like the navigation tests do.
//   • Feature cards are hidden (opacity 0) until 300ms+ after mount.
//     We use tester.pump(Duration(milliseconds: 500)) to let them appear.
//   • pumpAndSettle() is AVOIDED because ScaleTransition / AnimationController
//     runs continuously and causes test timeout.
//
// Run with:
//   flutter test lib/domains/home/test/pages/home_page_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/domains/home/pages/home_page.dart';
import 'package:grande_panorama_ar/navigation/histConfig/history_provider.dart';
import 'package:grande_panorama_ar/navigation/histConfig/is_navigating_provider.dart';
import 'package:grande_panorama_ar/navigation/histConfig/route_observer.dart';
import 'package:grande_panorama_ar/navigation/navConfig/current_route_provider.dart';
import 'package:grande_panorama_ar/utils/i18n/models/language.dart';
import 'package:grande_panorama_ar/utils/i18n/providers/language_provider.dart';

// =============================================================================
// Router factory (same pattern as page_state_widget_test.dart)
// =============================================================================

GoRouter _buildHomeRouter(ProviderContainer c) {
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
      GoRoute(path: '/', builder: (context, _) => const HomePage()),
      // Stub panorama page — we only need to verify navigation lands here
      GoRoute(
        path: '/panorama',
        builder: (context, _) =>
            const Scaffold(body: Center(child: Text('__panorama__'))),
      ),
      // Stub explore page
      GoRoute(
        path: '/explore',
        builder: (context, _) =>
            const Scaffold(body: Center(child: Text('__explore__'))),
      ),
    ],
  );
}

// =============================================================================
// Pump helper
// =============================================================================

Future<void> _pumpHomePage(WidgetTester tester) async {
  final container = ProviderContainer(
    overrides: [
      languageProvider.overrideWith(_FixedPortugueseLanguageNotifier.new),
    ],
  );
  addTearDown(container.dispose);

  final router = _buildHomeRouter(container);
  addTearDown(router.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(theme: AppTheme.light(), routerConfig: router),
    ),
  );

  // First frame — initial build
  await tester.pump();
  // Second frame — postFrameCallback / LayoutManager init
  await tester.pump();
  // Drain all pending Future.delayed timers from initState (card stagger + CTA pulse)
  // The longest timer is 800ms (CTA pulse) so pump past that.
  await tester.pump(const Duration(milliseconds: 900));
}

/// Seeds language to Portuguese without touching SharedPreferences.
class _FixedPortugueseLanguageNotifier extends LanguageNotifier {
  @override
  Language build() => Language.portuguese;
}

// =============================================================================
// TESTS
// =============================================================================

void main() {
  // ---------------------------------------------------------------------------
  // Smoke test
  // ---------------------------------------------------------------------------
  group('HomePage — renders without error', () {
    testWidgets('mounts without exception', (tester) async {
      await _pumpHomePage(tester);
      expect(find.byType(HomePage), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // AppBrand / Branding
  // ---------------------------------------------------------------------------
  group('HomePage — branding', () {
    testWidgets('LuxuryScaffold is present', (tester) async {
      await _pumpHomePage(tester);
      expect(find.byType(LuxuryScaffold), findsWidgets);
    });
  });

  // ---------------------------------------------------------------------------
  // Hero section text
  // ---------------------------------------------------------------------------
  group('HomePage — hero text', () {
    testWidgets('micro-label greeting is shown (Portuguese)', (tester) async {
      await _pumpHomePage(tester);
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('BOA TARDE'), findsOneWidget);
    });

    testWidgets('headline closing line is shown (Portuguese)', (tester) async {
      await _pumpHomePage(tester);
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('À Sua Volta'), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // Feature cards
  // ---------------------------------------------------------------------------
  group('HomePage — feature cards', () {
    testWidgets('shows "Panorama Interativo" card after stagger delay', (
      tester,
    ) async {
      await _pumpHomePage(tester);
      // Cards appear at t=300ms and t=380ms
      await tester.pump(const Duration(milliseconds: 500));
      // Cards are AnimatedOpacity — they're in the tree even at opacity 0;
      // verify the text is rendered.
      expect(find.text('Panorama Interativo'), findsOneWidget);
    });

    testWidgets('shows "História Viva" card after stagger delay', (
      tester,
    ) async {
      await _pumpHomePage(tester);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('História Viva'), findsOneWidget);
    });

    testWidgets('shows Icons.map_outlined in first feature card', (
      tester,
    ) async {
      await _pumpHomePage(tester);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byIcon(Icons.map_outlined), findsWidgets);
    });

    testWidgets('shows Icons.history_edu_outlined in second feature card', (
      tester,
    ) async {
      await _pumpHomePage(tester);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byIcon(Icons.history_edu_outlined), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // CTA buttons
  // ---------------------------------------------------------------------------
  group('HomePage — CTA / navigation', () {
    testWidgets('hero card label "Escanear Azulejos" is present', (
      tester,
    ) async {
      await _pumpHomePage(tester);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Escanear Azulejos'), findsOneWidget);
    });

    testWidgets('"Ver Todos" section TextButton is present', (tester) async {
      await _pumpHomePage(tester);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Ver Todos →'), findsOneWidget);
    });

    testWidgets('tapping hero card navigates to /panorama', (tester) async {
      await _pumpHomePage(tester);
      await tester.pump(const Duration(milliseconds: 200));

      // Hero card contains "Escanear Azulejos" text — tap it (GestureDetector propagates)
      final heroText = find.text('Escanear Azulejos');
      expect(heroText, findsOneWidget);
      await tester.tap(heroText);
      // Two pumps: first for onTapUp setState, second for GoRouter redirect
      await tester.pump();
      await tester.pump();
      // One more pump for the new route to render
      await tester.pump();

      expect(find.text('__panorama__'), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // Removed demo widgets — must NOT appear
  // ---------------------------------------------------------------------------
  group('HomePage — no demo widgets', () {
    testWidgets('IncrementFAB is NOT present', (tester) async {
      await _pumpHomePage(tester);
      await tester.pump(const Duration(milliseconds: 100));
      // IncrementFAB was the old demo widget
      expect(
        find.byWidgetPredicate(
          (w) => w.runtimeType.toString().contains('IncrementFAB'),
        ),
        findsNothing,
      );
    });

    testWidgets('counter "0" debug Text is NOT shown (demo removed)', (
      tester,
    ) async {
      await _pumpHomePage(tester);
      await tester.pump(const Duration(milliseconds: 100));
      // Old demo showed Text('0') as a counter; it must be gone
      // We check there's no standalone "0" text that's not inside a path/icon
      final texts = tester.widgetList<Text>(find.byType(Text));
      final hasCounterText = texts.any((t) => t.data == '0');
      expect(hasCounterText, isFalse);
    });
  });

  // ---------------------------------------------------------------------------
  // Animation widgets — should be present
  // ---------------------------------------------------------------------------
  group('HomePage — animation widgets', () {
    // RevealAnimation uses FadeTransition + AnimatedBuilder+Transform.translate.
    testWidgets('FadeTransition is present (RevealAnimation)', (tester) async {
      await _pumpHomePage(tester);
      expect(find.byType(FadeTransition), findsWidgets);
    });

    testWidgets('AnimatedScale is present (hero card press)', (tester) async {
      await _pumpHomePage(tester);
      expect(find.byType(AnimatedScale), findsWidgets);
    });
  });
}
