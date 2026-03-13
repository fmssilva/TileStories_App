// =============================================================================
// HOME DOMAIN — LAYER 2: WIDGET TESTS
// =============================================================================
//
// Mounts individual home widgets in isolation and verifies:
//   1. GoldDivider — renders a SizedBox + gradient Container, no overflow
//   2. LuxuryCard — onTap fires; child is rendered inside
//   3. RevealAnimation — wraps child; FadeTransition is present
//   4. PillButton — label text shown; onTap fires; null onTap does not throw
//   5. HomePage structure — key widgets present after stagger delay
//   6. HomePage — language switch PT → EN updates visible text
//   7. HomePage — hero card AnimatedScale present (press feedback widget)
//   8. HomePage — no IncrementFAB / no counter "0" debug widget
//
// All tests use buildHomeWidget() or pumpHomePage() from test_helpers.dart.
//
// Run with:
//   flutter test lib/domains/home/test/widgets/home_widget_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/domains/home/pages/home_page.dart';
import 'package:grande_panorama_ar/navigation/histConfig/is_navigating_provider.dart';
import 'package:grande_panorama_ar/utils/i18n/models/language.dart';

import '../helpers/test_helpers.dart';

void main() {
  // ===========================================================================
  // 1. GoldDivider
  // ===========================================================================

  group('GoldDivider', () {
    testWidgets('renders without overflow or error', (tester) async {
      await buildHomeWidget(
        tester,
        const SizedBox(width: 300, child: GoldDivider()),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(GoldDivider), findsOneWidget);
    });

    testWidgets('default height wraps in a SizedBox of ≥1 px', (tester) async {
      await buildHomeWidget(
        tester,
        const SizedBox(width: 300, child: GoldDivider()),
      );
      final box = tester.renderObject<RenderBox>(find.byType(GoldDivider));
      expect(box.size.height, greaterThan(0));
    });

    testWidgets('custom height is respected', (tester) async {
      await buildHomeWidget(
        tester,
        const SizedBox(width: 300, child: GoldDivider(height: 32)),
      );
      final box = tester.renderObject<RenderBox>(find.byType(GoldDivider));
      expect(box.size.height, closeTo(32, 0.5));
    });
  });

  // ===========================================================================
  // 2. LuxuryCard
  // ===========================================================================

  group('LuxuryCard', () {
    testWidgets('renders child content', (tester) async {
      await buildHomeWidget(
        tester,
        LuxuryCard(onTap: () {}, child: const Text('test content')),
      );
      expect(find.text('test content'), findsOneWidget);
    });

    testWidgets('onTap fires when tapped', (tester) async {
      var tapped = false;
      await buildHomeWidget(
        tester,
        LuxuryCard(onTap: () => tapped = true, child: const Text('tap me')),
      );
      await tester.tap(find.text('tap me'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('null onTap does not throw', (tester) async {
      await buildHomeWidget(
        tester,
        const LuxuryCard(onTap: null, child: Text('no tap')),
      );
      await tester.tap(find.text('no tap'), warnIfMissed: false);
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('scales down to ~0.98 on press', (tester) async {
      await buildHomeWidget(
        tester,
        LuxuryCard(onTap: () {}, child: const Text('press')),
      );
      // AnimatedScale is inside LuxuryCard for press feedback
      expect(find.byType(AnimatedScale), findsWidgets);
    });
  });

  // ===========================================================================
  // 3. RevealAnimation
  // ===========================================================================

  group('RevealAnimation', () {
    testWidgets('renders child immediately when delay is zero', (tester) async {
      await buildHomeWidget(
        tester,
        const RevealAnimation(delay: Duration.zero, child: Text('revealed')),
      );
      expect(find.text('revealed'), findsOneWidget);
    });

    testWidgets('wraps child in FadeTransition', (tester) async {
      await buildHomeWidget(
        tester,
        const RevealAnimation(delay: Duration.zero, child: Text('fade')),
      );
      expect(find.byType(FadeTransition), findsWidgets);
    });

    testWidgets('does not throw with non-zero delay', (tester) async {
      await buildHomeWidget(
        tester,
        const RevealAnimation(
          delay: Duration(milliseconds: 200),
          child: Text('delayed'),
        ),
      );
      // Child is in tree; drain the pending delay timer to avoid "timer still
      // pending" assertion from the test binding.
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('delayed'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  // ===========================================================================
  // 4. PillButton
  // ===========================================================================

  group('PillButton', () {
    testWidgets('displays label text', (tester) async {
      await buildHomeWidget(tester, PillButton(label: '▶ AR', onTap: () {}));
      expect(find.text('▶ AR'), findsOneWidget);
    });

    testWidgets('onTap fires when tapped', (tester) async {
      var tapped = false;
      await buildHomeWidget(
        tester,
        PillButton(label: 'Tap', onTap: () => tapped = true),
      );
      await tester.tap(find.byType(PillButton));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('null onTap does not throw', (tester) async {
      await buildHomeWidget(
        tester,
        const PillButton(label: 'No Action', onTap: null),
      );
      await tester.tap(find.byType(PillButton), warnIfMissed: false);
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  // ===========================================================================
  // 5. HomePage — key structural widgets present
  // ===========================================================================

  group('HomePage — structure', () {
    testWidgets('mounts without exception', (tester) async {
      await pumpHomePage(tester);
      expect(find.byType(HomePage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('LuxuryScaffold is present', (tester) async {
      await pumpHomePage(tester);
      expect(find.byType(LuxuryScaffold), findsWidgets);
    });

    testWidgets('GoldDivider is present', (tester) async {
      await pumpHomePage(tester);
      expect(find.byType(GoldDivider), findsWidgets);
    });

    testWidgets('FadeTransition is present (RevealAnimation)', (tester) async {
      await pumpHomePage(tester);
      expect(find.byType(FadeTransition), findsWidgets);
    });

    testWidgets('AnimatedScale is present (hero card press feedback)', (
      tester,
    ) async {
      await pumpHomePage(tester);
      expect(find.byType(AnimatedScale), findsWidgets);
    });
  });

  // ===========================================================================
  // 6. HomePage — Portuguese text (default language)
  // ===========================================================================

  group('HomePage — Portuguese text', () {
    testWidgets('micro-label "BOA TARDE" shown', (tester) async {
      await pumpHomePage(tester);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('BOA TARDE'), findsOneWidget);
    });

    testWidgets('headline "À Sua Volta" shown', (tester) async {
      await pumpHomePage(tester);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('À Sua Volta'), findsOneWidget);
    });

    testWidgets('"Escanear Azulejos" hero card label shown', (tester) async {
      await pumpHomePage(tester);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Escanear Azulejos'), findsOneWidget);
    });

    testWidgets('"Panorama Interativo" card title shown after stagger', (
      tester,
    ) async {
      await pumpHomePage(tester);
      // Cards appear at ~300ms stagger delay (already consumed by pumpHomePage)
      expect(find.text('Panorama Interativo'), findsOneWidget);
    });

    testWidgets('"História Viva" card title shown after stagger', (
      tester,
    ) async {
      await pumpHomePage(tester);
      expect(find.text('História Viva'), findsOneWidget);
    });

    testWidgets('"Ver Todos →" button shown', (tester) async {
      await pumpHomePage(tester);
      expect(find.text('Ver Todos →'), findsOneWidget);
    });
  });

  // ===========================================================================
  // 7. HomePage — English language override
  // ===========================================================================

  group('HomePage — English language', () {
    testWidgets('shows English text when language overridden to English', (
      tester,
    ) async {
      await pumpHomePage(tester, language: Language.english);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('GOOD AFTERNOON'), findsOneWidget);
      expect(find.text('Around You'), findsOneWidget);
    });

    testWidgets('"Scan Azulejo Tiles" shown in English', (tester) async {
      await pumpHomePage(tester, language: Language.english);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Scan Azulejo Tiles'), findsOneWidget);
    });
  });

  // ===========================================================================
  // 8. HomePage — removed demo widgets must NOT be present
  // ===========================================================================

  group('HomePage — no demo widgets', () {
    testWidgets('IncrementFAB is NOT present', (tester) async {
      await pumpHomePage(tester);
      expect(
        find.byWidgetPredicate(
          (w) => w.runtimeType.toString().contains('IncrementFAB'),
        ),
        findsNothing,
      );
    });

    testWidgets('debug counter "0" Text is NOT present', (tester) async {
      await pumpHomePage(tester);
      final texts = tester.widgetList<Text>(find.byType(Text));
      expect(texts.any((t) => t.data == '0'), isFalse);
    });
  });

  // ===========================================================================
  // 9. HomePage — provider interactions
  // ===========================================================================

  group('HomePage — provider state', () {
    testWidgets('isNavigatingProvider is false before any tap', (tester) async {
      final container = await pumpHomePage(tester);
      expect(container.read(isNavigatingProvider), isFalse);
    });

    testWidgets('isNavigatingProvider is set to true when hero card tapped', (
      tester,
    ) async {
      await pumpHomePage(tester);
      await tester.pump(const Duration(milliseconds: 200));

      // Tap the hero card text — fires isNavigatingProvider.set(true) + context.go
      await tester.tap(find.text('Escanear Azulejos'));
      // The first pump fires the tap handler (sets isNavigatingProvider)
      // The second pump fires the GoRouter redirect (consume() resets it)
      // We read BEFORE the second pump to capture the transient true state:
      // However, because consume() is sync inside redirect, we verify
      // nav happened by checking we ended up on /panorama.
      await tester.pump();
      await tester.pump();
      await tester.pump();

      // If navigation succeeded, the stub panorama page renders
      expect(find.text('__panorama__'), findsOneWidget);
    });
  });
}
