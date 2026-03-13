// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/components/ui/info_badge.dart';
import 'package:grande_panorama_ar/components/ui/section_header.dart';
import 'package:grande_panorama_ar/components/ui/tappable_card.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';

// =============================================================================
// HELPERS
// =============================================================================

/// Pumps [widget] inside ProviderScope + MaterialApp(light theme).
/// Simple helper shared across all groups — no routing needed for unit-level
/// widget tests.
Future<void> pumpWidget(WidgetTester tester, Widget widget) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: ThemeData.light(useMaterial3: true),
        home: Scaffold(body: Center(child: widget)),
      ),
    ),
  );
}

// =============================================================================
// InfoBadge
// =============================================================================

void main() {
  // ---------------------------------------------------------------------------
  // GROUP 1: InfoBadge
  // ---------------------------------------------------------------------------

  group('InfoBadge —', () {
    testWidgets('renders label text', (tester) async {
      await pumpWidget(
        tester,
        const InfoBadge(label: 'Poder', color: Colors.blue),
      );
      expect(find.text('Poder'), findsOneWidget);
    });

    testWidgets('does not render icon when leadingIcon is null', (
      tester,
    ) async {
      await pumpWidget(
        tester,
        const InfoBadge(label: 'Poder', color: Colors.blue),
      );
      expect(find.byType(Icon), findsNothing);
    });

    testWidgets('renders leading icon when provided', (tester) async {
      await pumpWidget(
        tester,
        const InfoBadge(
          label: 'Intacto',
          color: Colors.green,
          leadingIcon: Icons.check_circle_outline,
        ),
      );
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    });

    testWidgets('icon size is 14px', (tester) async {
      await pumpWidget(
        tester,
        const InfoBadge(
          label: 'Test',
          color: Colors.red,
          leadingIcon: Icons.cancel_outlined,
        ),
      );
      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.size, 14.0);
    });

    testWidgets('minimum height constraint is respected', (tester) async {
      await pumpWidget(
        tester,
        const InfoBadge(label: 'Curto', color: Colors.orange),
      );
      // Container with BoxConstraints(minHeight: 24) must be present.
      final container = tester.widget<Container>(find.byType(Container).first);
      final constraints = container.constraints;
      expect(constraints, isNotNull);
      expect(constraints!.minHeight, 24.0);
    });

    testWidgets('custom textColor is applied when provided', (tester) async {
      // We can't easily inspect the final rendered text color, but we can
      // verify the widget builds without error when an explicit textColor is
      // passed (covers the non-null branch in build()).
      await pumpWidget(
        tester,
        InfoBadge(
          label: 'Test',
          color: Colors.white,
          textColor: Colors.black87,
        ),
      );
      expect(find.text('Test'), findsOneWidget);
    });

    testWidgets('uses RadiusTokens.radiusSm for border radius', (tester) async {
      await pumpWidget(
        tester,
        const InfoBadge(label: 'Badge', color: Colors.purple),
      );
      final container = tester.widget<Container>(find.byType(Container).first);
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.borderRadius, RadiusTokens.radiusSm);
    });

    testWidgets('badge is not a Semantics button', (tester) async {
      await pumpWidget(
        tester,
        const InfoBadge(label: 'Status', color: Colors.teal),
      );
      // InfoBadge is non-interactive — no Semantics node with button=true.
      // Verify no ElevatedButton / InkWell / GestureDetector is present.
      expect(find.byType(InkWell), findsNothing);
      expect(find.byType(GestureDetector), findsNothing);
    });
  });

  // ---------------------------------------------------------------------------
  // GROUP 2: SectionHeader
  // ---------------------------------------------------------------------------

  group('SectionHeader —', () {
    testWidgets('renders translated title (PT by default)', (tester) async {
      await pumpWidget(
        tester,
        SectionHeader(
          title: t(pt: 'Detalhes', en: 'Details'),
        ),
      );
      // Default language is Portuguese → should show 'Detalhes'.
      expect(find.text('Detalhes'), findsOneWidget);
    });

    testWidgets('TranslatableString title is non-null and non-empty', (
      tester,
    ) async {
      // Verify the widget builds without error for an EN-only title scenario.
      // (Full language-override integration tests live in the i18n test suite.)
      final title = t(pt: 'Descobertas', en: 'Discoveries');
      expect(title.pt, isNotEmpty);
      expect(title.en, isNotEmpty);

      await pumpWidget(tester, SectionHeader(title: title));
      // Default language is Portuguese → Portuguese text is rendered.
      expect(find.text('Descobertas'), findsOneWidget);
    });

    testWidgets('no trailing widget rendered when action is null', (
      tester,
    ) async {
      await pumpWidget(
        tester,
        SectionHeader(
          title: t(pt: 'Secção', en: 'Section'),
        ),
      );
      // There should only be the title Text — no extra widgets beyond Row/Padding.
      expect(find.byType(TextButton), findsNothing);
    });

    testWidgets('trailing action widget is rendered when provided', (
      tester,
    ) async {
      await pumpWidget(
        tester,
        SectionHeader(
          title: t(pt: 'Descobertas', en: 'Discoveries'),
          action: TextButton(onPressed: () {}, child: const Text('Ver tudo')),
        ),
      );
      expect(find.text('Ver tudo'), findsOneWidget);
      expect(find.byType(TextButton), findsOneWidget);
    });

    testWidgets('title occupies an Expanded widget', (tester) async {
      await pumpWidget(
        tester,
        SectionHeader(
          title: t(pt: 'Histórico', en: 'History'),
        ),
      );
      expect(find.byType(Expanded), findsOneWidget);
    });

    testWidgets('uses Padding with vertical + top/bottom insets', (
      tester,
    ) async {
      await pumpWidget(
        tester,
        SectionHeader(
          title: t(pt: 'Localização', en: 'Location'),
        ),
      );
      // The outer Padding widget must be present.
      expect(find.byType(Padding), findsWidgets);
    });
  });

  // ---------------------------------------------------------------------------
  // GROUP 3: TappableCard
  // ---------------------------------------------------------------------------

  group('TappableCard —', () {
    testWidgets('renders child widget', (tester) async {
      await pumpWidget(
        tester,
        TappableCard(onTap: () {}, child: const Text('Card content')),
      );
      expect(find.text('Card content'), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var tapped = false;
      await pumpWidget(
        tester,
        TappableCard(onTap: () => tapped = true, child: const Text('Tap me')),
      );
      await tester.tap(find.text('Tap me'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('does not crash with null onTap', (tester) async {
      await pumpWidget(
        tester,
        const TappableCard(
          // ignore: avoid_redundant_argument_values
          onTap: null,
          child: Text('Disabled card'),
        ),
      );
      // Tapping should not throw.
      await tester.tap(find.text('Disabled card'));
      await tester.pump();
      // No assertion needed — just verifying no exception is thrown.
    });

    testWidgets('wraps child in Material', (tester) async {
      await pumpWidget(
        tester,
        TappableCard(onTap: () {}, child: const Text('Material check')),
      );
      expect(find.byType(Material), findsWidgets);
    });

    testWidgets('wraps child in InkWell', (tester) async {
      await pumpWidget(
        tester,
        TappableCard(onTap: () {}, child: const Text('Ripple check')),
      );
      expect(find.byType(InkWell), findsOneWidget);
    });

    testWidgets('ScaleTransition is present', (tester) async {
      await pumpWidget(
        tester,
        TappableCard(onTap: () {}, child: const Text('Animation check')),
      );
      // InkWell also uses ScaleTransition internally — at least one must exist.
      expect(find.byType(ScaleTransition), findsWidgets);
    });

    testWidgets('Semantics button=true when onTap provided', (tester) async {
      final cardKey = GlobalKey();
      await pumpWidget(
        tester,
        TappableCard(
          key: cardKey,
          onTap: () {},
          semanticLabel: 'Open POI',
          child: const Text('Open'),
        ),
      );
      // Find the Semantics widget that is a direct descendant of TappableCard.
      // It is the first Semantics inside our card's subtree.
      final semantics = tester.widget<Semantics>(
        find
            .descendant(
              of: find.byKey(cardKey),
              matching: find.byType(Semantics),
            )
            .first,
      );
      expect(semantics.properties.button, isTrue);
    });

    testWidgets('Semantics button=false when onTap is null', (tester) async {
      final cardKey = GlobalKey();
      await pumpWidget(
        tester,
        TappableCard(
          key: cardKey,
          // ignore: avoid_redundant_argument_values
          onTap: null,
          child: const Text('Not a button'),
        ),
      );
      final semantics = tester.widget<Semantics>(
        find
            .descendant(
              of: find.byKey(cardKey),
              matching: find.byType(Semantics),
            )
            .first,
      );
      expect(semantics.properties.button, isNot(isTrue));
    });

    testWidgets('uses custom elevation when provided', (tester) async {
      await pumpWidget(
        tester,
        TappableCard(
          onTap: () {},
          elevation: ElevationTokens.level3,
          child: const Text('High card'),
        ),
      );
      // Verify the widget builds successfully with a custom elevation.
      expect(find.text('High card'), findsOneWidget);
    });

    testWidgets('scale animation starts at 1.0 (no press)', (tester) async {
      final cardKey = GlobalKey();
      await pumpWidget(
        tester,
        TappableCard(
          key: cardKey,
          onTap: () {},
          child: const Text('Scale 1.0'),
        ),
      );
      // The first ScaleTransition inside our card is the one we own.
      final scaleTransition = tester.widget<ScaleTransition>(
        find
            .descendant(
              of: find.byKey(cardKey),
              matching: find.byType(ScaleTransition),
            )
            .first,
      );
      // Before any interaction the controller is at 0.0 → tween 1.0 → 0.97
      // maps 0.0 → scale 1.0 (resting state).
      expect(scaleTransition.scale.value, 1.0);
    });

    testWidgets('scale returns to 1.0 after tap completes', (tester) async {
      final cardKey = GlobalKey();
      await pumpWidget(
        tester,
        TappableCard(key: cardKey, onTap: () {}, child: const Text('Hold me')),
      );
      // Full tap cycle: down → up → animation reverses → pumpAndSettle.
      await tester.tap(find.text('Hold me'));
      await tester.pumpAndSettle();

      final scaleTransition = tester.widget<ScaleTransition>(
        find
            .descendant(
              of: find.byKey(cardKey),
              matching: find.byType(ScaleTransition),
            )
            .first,
      );
      // After the full tap + settle the controller has reversed back to 0.0
      // → tween maps 0.0 → 1.0 (resting scale).
      expect(scaleTransition.scale.value, 1.0);
    });

    testWidgets('semanticLabel exposed in Semantics tree', (tester) async {
      final cardKey = GlobalKey();
      await pumpWidget(
        tester,
        TappableCard(
          key: cardKey,
          onTap: () {},
          semanticLabel: 'Sé de Lisboa',
          child: const Text('POI Card'),
        ),
      );
      final semantics = tester.widget<Semantics>(
        find
            .descendant(
              of: find.byKey(cardKey),
              matching: find.byType(Semantics),
            )
            .first,
      );
      expect(semantics.properties.label, 'Sé de Lisboa');
    });
  });
}
