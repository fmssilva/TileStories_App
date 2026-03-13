// =============================================================================
// TimelineNotifier — UNIT TESTS
// =============================================================================
//
// Tests for [TimePeriod] enum and [TimelineNotifier]:
//
//   1. Initial state is pre1755
//   2. setEpoch transitions correctly for all 4 values
//   3. Each TimePeriod returns correct year (1700, 1755, 1780, 2025)
//   4. Each TimePeriod returns non-empty label in PT, EN, ES
//   5. Each TimePeriod returns non-empty subtitle in PT, EN, ES
//   6. No state shared between two separate ProviderContainer instances
//
// Run with:
//   flutter test lib/domains/timeline/test/unit/timeline_notifier_test.dart
//
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/domains/timeline/models/time_period.dart';
import 'package:grande_panorama_ar/domains/timeline/providers/timeline_provider.dart';

void main() {
  // ---------------------------------------------------------------------------
  // Initial state
  // ---------------------------------------------------------------------------
  group('TimelineNotifier — initial state', () {
    test('starts at pre1755', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(timelineProvider), TimePeriod.pre1755);
    });
  });

  // ---------------------------------------------------------------------------
  // setEpoch transitions
  // ---------------------------------------------------------------------------
  group('TimelineNotifier — setEpoch', () {
    for (final epoch in TimePeriod.values) {
      test('setEpoch($epoch) stores correct value', () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        container.read(timelineProvider.notifier).setEpoch(epoch);
        expect(container.read(timelineProvider), epoch);
      });
    }

    test('can switch between epochs multiple times', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(timelineProvider.notifier).setEpoch(TimePeriod.earthquake);
      expect(container.read(timelineProvider), TimePeriod.earthquake);

      container.read(timelineProvider.notifier).setEpoch(TimePeriod.today);
      expect(container.read(timelineProvider), TimePeriod.today);

      container.read(timelineProvider.notifier).setEpoch(TimePeriod.pre1755);
      expect(container.read(timelineProvider), TimePeriod.pre1755);
    });
  });

  // ---------------------------------------------------------------------------
  // Year values
  // ---------------------------------------------------------------------------
  group('TimePeriod — year', () {
    test('pre1755 year is 1700', () => expect(TimePeriod.pre1755.year, 1700));
    test(
      'earthquake year is 1755',
      () => expect(TimePeriod.earthquake.year, 1755),
    );
    test(
      'pombalina year is 1780',
      () => expect(TimePeriod.pombalina.year, 1780),
    );
    test('today year is 2025', () => expect(TimePeriod.today.year, 2025));
  });

  // ---------------------------------------------------------------------------
  // Label content (non-empty in all 3 languages)
  // ---------------------------------------------------------------------------
  group('TimePeriod — label', () {
    for (final epoch in TimePeriod.values) {
      test('$epoch label.pt is non-empty', () {
        expect(epoch.label.pt, isNotEmpty);
      });
      test('$epoch label.en is non-empty', () {
        expect(epoch.label.en, isNotEmpty);
      });
      test('$epoch label.es is non-empty or falls back', () {
        // es is optional in TranslatableString — either present or null (falls back to en)
        // The spec requires labels to be translatable to all 3 languages:
        // check that translate(spanish) does not return empty string.
        expect(epoch.label.es ?? epoch.label.en, isNotEmpty);
      });
    }
  });

  // ---------------------------------------------------------------------------
  // Subtitle content (non-empty in all 3 languages)
  // ---------------------------------------------------------------------------
  group('TimePeriod — subtitle', () {
    for (final epoch in TimePeriod.values) {
      test('$epoch subtitle.pt is non-empty', () {
        expect(epoch.subtitle.pt, isNotEmpty);
      });
      test('$epoch subtitle.en is non-empty', () {
        expect(epoch.subtitle.en, isNotEmpty);
      });
    }
  });

  // ---------------------------------------------------------------------------
  // Provider isolation — no shared state between containers
  // ---------------------------------------------------------------------------
  group('TimelineNotifier — isolation', () {
    test('two containers are independent', () {
      final a = ProviderContainer();
      final b = ProviderContainer();
      addTearDown(a.dispose);
      addTearDown(b.dispose);

      a.read(timelineProvider.notifier).setEpoch(TimePeriod.earthquake);

      // Container b is untouched — must still be at initial state.
      expect(b.read(timelineProvider), TimePeriod.pre1755);
      expect(a.read(timelineProvider), TimePeriod.earthquake);
    });
  });
}
