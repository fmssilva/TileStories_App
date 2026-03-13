// =============================================================================
// EpochLabel — WIDGET TESTS
// =============================================================================
//
// 5 focused assertions for [EpochLabel]:
//
//   1. Renders without crashing
//   2. Shows the correct PT label text for the default epoch (pre1755)
//   3. Semantics has liveRegion=true in the widget tree
//   4. Label text updates when epoch changes to earthquake
//   5. All 4 epoch labels render the correct PT text when set
//
// Run with:
//   flutter test lib/domains/timeline/test/widgets/epoch_label_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/domains/timeline/models/time_period.dart';
import 'package:grande_panorama_ar/domains/timeline/providers/timeline_provider.dart';
import 'package:grande_panorama_ar/domains/timeline/widgets/epoch_label.dart';
import 'package:grande_panorama_ar/utils/i18n/models/language.dart';
import 'package:grande_panorama_ar/utils/i18n/providers/language_provider.dart';

// =============================================================================
// HELPERS
// =============================================================================

/// Portuguese language notifier that never touches SharedPreferences.
class _FixedPortugueseNotifier extends LanguageNotifier {
  @override
  Language build() => Language.portuguese;
}

/// Pumps [EpochLabel] inside a minimal Material app with a fixed Portuguese
/// language and returns the [ProviderContainer] for provider mutation.
Future<ProviderContainer> _pumpLabel(WidgetTester tester) async {
  final container = ProviderContainer(
    overrides: [languageProvider.overrideWith(_FixedPortugueseNotifier.new)],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(body: Center(child: EpochLabel())),
      ),
    ),
  );
  await tester.pump();
  return container;
}

// =============================================================================
// TESTS
// =============================================================================

void main() {
  // --------------------------------------------------------------------------
  // 1. Smoke / render
  // --------------------------------------------------------------------------
  group('EpochLabel — renders', () {
    testWidgets('1. renders without crashing', (tester) async {
      await _pumpLabel(tester);
      expect(find.byType(EpochLabel), findsOneWidget);
    });

    testWidgets('2. shows PT label text for default epoch (pre1755)', (
      tester,
    ) async {
      await _pumpLabel(tester);
      // Default epoch is pre1755 — TimePeriod.label PT is 'Lisboa 1700'.
      expect(find.text('Lisboa 1700'), findsOneWidget);
    });
  });

  // --------------------------------------------------------------------------
  // 3. Accessibility — liveRegion
  // --------------------------------------------------------------------------
  group('EpochLabel — accessibility', () {
    testWidgets('3. Semantics liveRegion=true is present in the tree', (
      tester,
    ) async {
      await _pumpLabel(tester);

      // Semantics(liveRegion: true) wraps the AnimatedSwitcher in EpochLabel.
      final semantics = find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.liveRegion == true,
      );
      expect(
        semantics,
        findsOneWidget,
        reason: 'EpochLabel must expose liveRegion=true for screen readers',
      );
    });
  });

  // --------------------------------------------------------------------------
  // 4. Dynamic update
  // --------------------------------------------------------------------------
  group('EpochLabel — epoch changes', () {
    testWidgets('4. label text updates when epoch changes to earthquake', (
      tester,
    ) async {
      final container = await _pumpLabel(tester);

      // Initial epoch: pre1755.
      expect(find.text('Lisboa 1700'), findsOneWidget);

      // Trigger epoch change.
      container.read(timelineProvider.notifier).setEpoch(TimePeriod.earthquake);
      await tester.pumpAndSettle();

      expect(
        find.text('Terramoto 1755'),
        findsOneWidget,
        reason: 'earthquake label must appear after epoch change',
      );
      expect(
        find.text('Lisboa 1700'),
        findsNothing,
        reason: 'pre1755 label must disappear after epoch change',
      );
    });

    testWidgets('5. all 4 epoch labels display the correct PT text', (
      tester,
    ) async {
      const epochLabels = {
        TimePeriod.pre1755: 'Lisboa 1700',
        TimePeriod.earthquake: 'Terramoto 1755',
        TimePeriod.pombalina: 'Reconstrucao',
        TimePeriod.today: 'Lisboa Hoje',
      };

      final container = await _pumpLabel(tester);

      for (final entry in epochLabels.entries) {
        container.read(timelineProvider.notifier).setEpoch(entry.key);
        await tester.pumpAndSettle();
        expect(
          find.text(entry.value),
          findsOneWidget,
          reason: '${entry.key} must show label "${entry.value}"',
        );
      }
    });
  });
}
