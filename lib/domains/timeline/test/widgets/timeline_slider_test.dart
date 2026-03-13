// =============================================================================
// TimelineSlider + EpochLabel — WIDGET TESTS
// =============================================================================
//
// Tests for [TimelineSlider] and [EpochLabel]:
//
//   TimelineSlider:
//     1. Renders 4 segments (one per TimePeriod)
//     2. Tapping a segment calls setEpoch and updates timelineProvider
//     3. Active segment reflects current provider state
//
//   EpochLabel:
//     4. Displays the current epoch's PT label
//     5. Updates text when timelineProvider changes
//     6. AnimatedSwitcher key changes when epoch changes
//
// Run with:
//   flutter test lib/domains/timeline/test/widgets/timeline_slider_test.dart
//
// =============================================================================

// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/domains/timeline/models/time_period.dart';
import 'package:grande_panorama_ar/domains/timeline/providers/timeline_provider.dart';
import 'package:grande_panorama_ar/domains/timeline/widgets/epoch_label.dart';
import 'package:grande_panorama_ar/domains/timeline/widgets/timeline_slider.dart';
import 'package:grande_panorama_ar/utils/i18n/models/language.dart';
import 'package:grande_panorama_ar/utils/i18n/providers/language_provider.dart';

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// Portuguese language notifier that does not touch SharedPreferences.
class FixedPortugueseLanguageNotifier extends LanguageNotifier {
  @override
  Language build() => Language.portuguese;
}

Future<void> _pump(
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
        home: Scaffold(body: Center(child: widget)),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// TimelineSlider
// ---------------------------------------------------------------------------

void main() {
  group('TimelineSlider — renders', () {
    testWidgets('shows 4 segments', (tester) async {
      await _pump(tester, const TimelineSlider());
      await tester.pump();

      // Each segment in a SegmentedButton is a ButtonSegment rendered as a
      // selectable widget. We verify 4 by checking for all 4 epoch year texts.
      expect(find.text('1700'), findsOneWidget);
      expect(find.text('1755'), findsOneWidget);
      expect(find.text('1780'), findsOneWidget);
      expect(find.text('2025'), findsOneWidget);
    });

    testWidgets('initial segment is Lisboa 1700 (pre1755)', (tester) async {
      await _pump(tester, const TimelineSlider());
      await tester.pump();
      // PT label for pre1755 is 'Lisboa 1700'
      expect(find.text('Lisboa 1700'), findsOneWidget);
    });
  });

  group('TimelineSlider — interaction', () {
    testWidgets('tapping Terramoto 1755 segment updates provider', (
      tester,
    ) async {
      final container = ProviderContainer(
        overrides: [
          languageProvider.overrideWith(FixedPortugueseLanguageNotifier.new),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(body: Center(child: const TimelineSlider())),
          ),
        ),
      );
      await tester.pump();

      // The SegmentedButton segment label text for earthquake epoch
      await tester.tap(find.text('Terramoto 1755'));
      await tester.pump();

      expect(container.read(timelineProvider), TimePeriod.earthquake);
    });

    testWidgets('tapping today epoch updates provider', (tester) async {
      final container = ProviderContainer(
        overrides: [
          languageProvider.overrideWith(FixedPortugueseLanguageNotifier.new),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(body: Center(child: const TimelineSlider())),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Lisboa Hoje'));
      await tester.pump();

      expect(container.read(timelineProvider), TimePeriod.today);
    });
  });

  // ---------------------------------------------------------------------------
  // EpochLabel
  // ---------------------------------------------------------------------------

  group('EpochLabel — renders', () {
    testWidgets('shows PT label for current epoch (pre1755)', (tester) async {
      await _pump(tester, const EpochLabel());
      await tester.pump();

      // Default epoch is pre1755 — label PT is 'Lisboa 1700'
      expect(find.text('Lisboa 1700'), findsOneWidget);
    });

    testWidgets('shows subtitle for current epoch', (tester) async {
      await _pump(tester, const EpochLabel());
      await tester.pump();

      // pre1755 subtitle PT is 'Antes do terramoto'
      expect(find.text('Antes do terramoto'), findsOneWidget);
    });
  });

  group('EpochLabel — updates with provider', () {
    testWidgets('text changes when epoch changes', (tester) async {
      final container = ProviderContainer(
        overrides: [
          languageProvider.overrideWith(FixedPortugueseLanguageNotifier.new),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(body: Center(child: const EpochLabel())),
          ),
        ),
      );
      await tester.pump();

      // Initial: pre1755
      expect(find.text('Lisboa 1700'), findsOneWidget);

      // Change to earthquake
      container.read(timelineProvider.notifier).setEpoch(TimePeriod.earthquake);
      await tester.pumpAndSettle();

      expect(find.text('Terramoto 1755'), findsOneWidget);
      expect(find.text('Lisboa 1700'), findsNothing);
    });

    testWidgets('AnimatedSwitcher key changes when epoch changes', (
      tester,
    ) async {
      final container = ProviderContainer(
        overrides: [
          languageProvider.overrideWith(FixedPortugueseLanguageNotifier.new),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(body: Center(child: const EpochLabel())),
          ),
        ),
      );
      await tester.pump();

      // The _EpochContent widget is keyed with ValueKey(epoch).
      // Changing epoch means a new widget with a new key is inserted.
      // Verify by checking the key of the _EpochContent in the tree.
      final contentFinder = find.byKey(ValueKey(TimePeriod.pre1755));
      expect(contentFinder, findsOneWidget);

      container.read(timelineProvider.notifier).setEpoch(TimePeriod.pombalina);
      await tester.pumpAndSettle();

      final newContentFinder = find.byKey(ValueKey(TimePeriod.pombalina));
      expect(newContentFinder, findsOneWidget);

      // Old key is gone (may still be in AnimatedSwitcher exit animation but
      // pumpAndSettle waits for that to complete)
      expect(find.byKey(ValueKey(TimePeriod.pre1755)), findsNothing);
    });
  });
}
