import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/utils/i18n/models/language.dart';
import 'package:grande_panorama_ar/utils/i18n/providers/language_provider.dart';
import 'package:grande_panorama_ar/utils/i18n/widgets/language_switcher.dart';

// Helper: fixed language notifier for tests
class FixedLanguageNotifier extends LanguageNotifier {
  final Language _language;
  FixedLanguageNotifier(this._language);

  @override
  Language build() => _language;
}

Future<void> pumpSwitcher(
  WidgetTester tester, {
  Language initial = Language.portuguese,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        languageProvider.overrideWith(() => FixedLanguageNotifier(initial)),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          appBar: AppBar(actions: const [LanguageSwitcher()]),
          body: const SizedBox.shrink(),
        ),
      ),
    ),
  );
}

void main() {
  group('LanguageSwitcher', () {
    testWidgets('shows PT/EN/ES options in popup menu', (tester) async {
      await pumpSwitcher(tester);

      // Open the popup
      await tester.tap(find.byType(PopupMenuButton<Language>));
      await tester.pumpAndSettle();

      // All three language display names should appear
      expect(find.text('Português'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Español'), findsOneWidget);
    });

    testWidgets('has Semantics label for accessibility', (tester) async {
      await pumpSwitcher(tester, initial: Language.portuguese);

      // Find the Semantics widget inside LanguageSwitcher that has button=true
      final semanticsWidgets = tester
          .widgetList<Semantics>(
            find.descendant(
              of: find.byType(LanguageSwitcher),
              matching: find.byType(Semantics),
            ),
          )
          .toList();

      final labelledSemantics = semanticsWidgets.where(
        (s) => s.properties.label != null && s.properties.button == true,
      );

      expect(
        labelledSemantics,
        isNotEmpty,
        reason:
            'Expected at least one Semantics with label and button=true inside LanguageSwitcher',
      );
    });

    testWidgets('has Tooltip wrapping the button', (tester) async {
      await pumpSwitcher(tester);
      expect(find.byType(Tooltip), findsWidgets);
    });

    testWidgets('shows checkmark next to active language', (tester) async {
      await pumpSwitcher(tester, initial: Language.english);

      await tester.tap(find.byType(PopupMenuButton<Language>));
      await tester.pumpAndSettle();

      // Check icon should be present once (for English)
      expect(find.byIcon(Icons.check), findsOneWidget);
    });
  });
}
