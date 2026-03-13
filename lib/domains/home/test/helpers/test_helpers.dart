// =============================================================================
// TEST HELPERS — Shared utilities for home domain tests
// =============================================================================
//
// Provides:
//   • [buildHomeWidget]      — pumps any widget with ProviderScope + MaterialApp
//                              using AppTheme.light() and fixed Portuguese language
//   • [buildHomeRouter]      — GoRouter with / and /panorama routes for integration
//   • [pumpHomePage]         — pumps the full HomePage via real router + ProviderScope
//   • [FixedPortugueseLanguageNotifier] / [FixedEnglishLanguageNotifier]
//                              — language stubs that skip SharedPreferences
//
// Import this file from any home domain test that needs widget mounting.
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
// LANGUAGE STUBS
// =============================================================================

/// Seeds Portuguese without touching SharedPreferences.
class FixedPortugueseLanguageNotifier extends LanguageNotifier {
  @override
  Language build() => Language.portuguese;
}

/// Seeds English without touching SharedPreferences.
class FixedEnglishLanguageNotifier extends LanguageNotifier {
  @override
  Language build() => Language.english;
}

/// Seeds Spanish without touching SharedPreferences.
class FixedSpanishLanguageNotifier extends LanguageNotifier {
  @override
  Language build() => Language.spanish;
}

// =============================================================================
// WIDGET PUMP HELPER  (Layer 1 & 2)
// =============================================================================

/// Pumps [widget] wrapped in [ProviderScope] + [MaterialApp] using
/// [AppTheme.light()] and Portuguese language — no SharedPreferences needed.
///
/// [overrides] allows individual tests to swap providers.
Future<void> buildHomeWidget(
  WidgetTester tester,
  Widget widget, {
  // ignore: avoid_annotating_with_dynamic
  List<dynamic> overrides = const [],
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        languageProvider.overrideWith(FixedPortugueseLanguageNotifier.new),
        ...overrides,
      ].cast(),
      child: MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: widget),
      ),
    ),
  );
  // Drain any Future.delayed timers created during initState (e.g. RevealAnimation).
  await tester.pump(const Duration(milliseconds: 100));
}

// =============================================================================
// ROUTER FACTORY  (Layer 3 integration)
// =============================================================================

/// Builds a minimal GoRouter that mirrors the production redirect logic.
///
/// Routes:
///   /          → [HomePage]
///   /panorama  → stub page (assert navigation lands here)
///   /explore   → stub page
///
/// Uses the same redirect pattern as the navigation-domain tests so
/// [navHistoryProvider] and [isNavigatingProvider] stay in sync.
GoRouter buildHomeRouter(ProviderContainer c) {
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
      GoRoute(path: '/', builder: (_, __) => const HomePage()),
      GoRoute(
        path: '/panorama',
        builder: (_, __) =>
            const Scaffold(body: Center(child: Text('__panorama__'))),
      ),
      GoRoute(
        path: '/explore',
        builder: (_, __) =>
            const Scaffold(body: Center(child: Text('__explore__'))),
      ),
    ],
  );
}

// =============================================================================
// FULL-APP PUMP  (Layer 3 integration)
// =============================================================================

/// Pumps the full [HomePage] through a real [GoRouter] + [UncontrolledProviderScope].
///
/// [language] controls app language (default: Portuguese).
/// [overrides] allows extra provider overrides for individual tests.
///
/// Drains timers for 900 ms so RevealAnimation and CTA pulse animations settle.
/// Returns the [ProviderContainer] so tests can read provider state afterwards.
Future<ProviderContainer> pumpHomePage(
  WidgetTester tester, {
  Language language = Language.portuguese,
  // ignore: avoid_annotating_with_dynamic
  List<dynamic> overrides = const [],
}) async {
  // Select a fixed-language notifier — avoids touching SharedPreferences.
  final languageOverride = switch (language) {
    Language.portuguese => languageProvider.overrideWith(
      FixedPortugueseLanguageNotifier.new,
    ),
    Language.english => languageProvider.overrideWith(
      FixedEnglishLanguageNotifier.new,
    ),
    Language.spanish => languageProvider.overrideWith(
      FixedSpanishLanguageNotifier.new,
    ),
  };

  final container = ProviderContainer(
    overrides: [languageOverride, ...overrides].cast(),
  );
  addTearDown(container.dispose);

  final router = buildHomeRouter(container);
  addTearDown(router.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(theme: AppTheme.light(), routerConfig: router),
    ),
  );

  // Frame 1: initial build
  await tester.pump();
  // Frame 2: postFrameCallback + LayoutManager init
  await tester.pump();
  // Drain RevealAnimation delays (longest timer is ~800 ms)
  await tester.pump(const Duration(milliseconds: 900));

  return container;
}
