// =============================================================================
// POIDisplayMode — UNIT TESTS
// =============================================================================
//
// Tests for [POIDisplayMode] enum and [PoiDisplayModeNotifier].
//
//   1. Initial state is [POIDisplayMode.none]
//   2. open(summary) transitions to [POIDisplayMode.summary]
//   3. open(sheet)   transitions to [POIDisplayMode.sheet]
//   4. open(sheet) from summary replaces state (mutual exclusivity)
//   5. close() always returns to [POIDisplayMode.none]
//   6. close() from none is a no-op (stays none)
//   7. Two independent ProviderContainers have isolated state
//   8. POIDisplayMode.none != summary != sheet (enum distinctness)
//
// Run with:
//   flutter test lib/domains/panorama/test/unit/poi_display_mode_notifier_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/domains/panorama/providers/panorama_providers.dart';

void main() {
  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  ProviderContainer makeContainer() {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    return c;
  }

  // ---------------------------------------------------------------------------
  // Enum distinctness
  // ---------------------------------------------------------------------------

  group('POIDisplayMode — enum values', () {
    test('three distinct values exist', () {
      expect(POIDisplayMode.values, hasLength(3));
    });

    test('values are none, summary, sheet in that order', () {
      expect(POIDisplayMode.values, [
        POIDisplayMode.none,
        POIDisplayMode.summary,
        POIDisplayMode.sheet,
      ]);
    });

    test('none != summary', () {
      expect(POIDisplayMode.none, isNot(equals(POIDisplayMode.summary)));
    });

    test('summary != sheet', () {
      expect(POIDisplayMode.summary, isNot(equals(POIDisplayMode.sheet)));
    });

    test('none != sheet', () {
      expect(POIDisplayMode.none, isNot(equals(POIDisplayMode.sheet)));
    });
  });

  // ---------------------------------------------------------------------------
  // PoiDisplayModeNotifier — state transitions
  // ---------------------------------------------------------------------------

  group('PoiDisplayModeNotifier — initial state', () {
    test('starts at POIDisplayMode.none', () {
      final c = makeContainer();
      expect(c.read(poiDisplayModeProvider), POIDisplayMode.none);
    });
  });

  group('PoiDisplayModeNotifier — open()', () {
    test('open(summary) transitions to summary', () {
      final c = makeContainer();
      c.read(poiDisplayModeProvider.notifier).open(POIDisplayMode.summary);
      expect(c.read(poiDisplayModeProvider), POIDisplayMode.summary);
    });

    test('open(sheet) transitions to sheet', () {
      final c = makeContainer();
      c.read(poiDisplayModeProvider.notifier).open(POIDisplayMode.sheet);
      expect(c.read(poiDisplayModeProvider), POIDisplayMode.sheet);
    });

    test('open(sheet) from summary replaces state (mutual exclusivity)', () {
      final c = makeContainer();
      c.read(poiDisplayModeProvider.notifier).open(POIDisplayMode.summary);
      expect(c.read(poiDisplayModeProvider), POIDisplayMode.summary);
      c.read(poiDisplayModeProvider.notifier).open(POIDisplayMode.sheet);
      expect(
        c.read(poiDisplayModeProvider),
        POIDisplayMode.sheet,
        reason: 'Opening sheet must replace summary — never both open',
      );
    });

    test('open(summary) from sheet replaces state', () {
      final c = makeContainer();
      c.read(poiDisplayModeProvider.notifier).open(POIDisplayMode.sheet);
      c.read(poiDisplayModeProvider.notifier).open(POIDisplayMode.summary);
      expect(c.read(poiDisplayModeProvider), POIDisplayMode.summary);
    });

    test('open(none) explicitly sets none', () {
      final c = makeContainer();
      c.read(poiDisplayModeProvider.notifier).open(POIDisplayMode.summary);
      c.read(poiDisplayModeProvider.notifier).open(POIDisplayMode.none);
      expect(c.read(poiDisplayModeProvider), POIDisplayMode.none);
    });
  });

  group('PoiDisplayModeNotifier — close()', () {
    test('close() from summary sets none', () {
      final c = makeContainer();
      c.read(poiDisplayModeProvider.notifier).open(POIDisplayMode.summary);
      c.read(poiDisplayModeProvider.notifier).close();
      expect(c.read(poiDisplayModeProvider), POIDisplayMode.none);
    });

    test('close() from sheet sets none', () {
      final c = makeContainer();
      c.read(poiDisplayModeProvider.notifier).open(POIDisplayMode.sheet);
      c.read(poiDisplayModeProvider.notifier).close();
      expect(c.read(poiDisplayModeProvider), POIDisplayMode.none);
    });

    test('close() from none is a no-op (stays none)', () {
      final c = makeContainer();
      expect(c.read(poiDisplayModeProvider), POIDisplayMode.none); // precond
      c.read(poiDisplayModeProvider.notifier).close(); // should not throw
      expect(c.read(poiDisplayModeProvider), POIDisplayMode.none);
    });

    test('close() after open-open-close returns to none', () {
      final c = makeContainer();
      c.read(poiDisplayModeProvider.notifier).open(POIDisplayMode.summary);
      c.read(poiDisplayModeProvider.notifier).open(POIDisplayMode.sheet);
      c.read(poiDisplayModeProvider.notifier).close();
      expect(c.read(poiDisplayModeProvider), POIDisplayMode.none);
    });
  });

  // ---------------------------------------------------------------------------
  // Isolation: two containers must have independent state
  // ---------------------------------------------------------------------------

  group('PoiDisplayModeNotifier — isolation', () {
    test('two containers have independent state', () {
      final c1 = makeContainer();
      final c2 = makeContainer();

      c1.read(poiDisplayModeProvider.notifier).open(POIDisplayMode.sheet);

      expect(
        c1.read(poiDisplayModeProvider),
        POIDisplayMode.sheet,
        reason: 'container1 should be in sheet mode',
      );
      expect(
        c2.read(poiDisplayModeProvider),
        POIDisplayMode.none,
        reason: 'container2 must not be affected by container1 state change',
      );
    });
  });
}
