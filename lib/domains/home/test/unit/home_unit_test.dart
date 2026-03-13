// =============================================================================
// HOME DOMAIN — LAYER 1: UNIT TESTS
// =============================================================================
//
// Pure Dart tests — no widgets, no MaterialApp, no routing.
// Uses ProviderContainer to test providers in isolation.
//
// Coverage:
//   1. TranslatableString — t() helper, translate(), equality, JSON round-trip
//   2. Language — all enum values, translate() dispatch
//   3. isNavigatingProvider — set/consume semantics (one-shot flag)
//   4. navHistoryProvider — push, undoRedo (UNDO + REDO), overflow trim,
//      forward trim on push after undo
//
// Acceptance criteria:
//   • All business logic paths covered; state transitions verified
//   • Edge cases: empty strings, overflow (>50), back-stack after undo+push
//   • No mocking of our own code
//
// Run with:
//   flutter test lib/domains/home/test/unit/home_unit_test.dart
//
// =============================================================================

library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/navigation/histConfig/history_provider.dart';
import 'package:grande_panorama_ar/navigation/histConfig/is_navigating_provider.dart';
import 'package:grande_panorama_ar/utils/i18n/models/language.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';

void main() {
  // ===========================================================================
  // 1. TranslatableString / t() helper
  // ===========================================================================

  group('TranslatableString — t() helper', () {
    test('t() creates a TranslatableString with correct fields', () {
      final s = t(pt: 'Olá', en: 'Hello');
      expect(s.pt, 'Olá');
      expect(s.en, 'Hello');
    });

    test('translate(portuguese) returns pt field', () {
      final s = t(pt: 'Bem-vindo', en: 'Welcome');
      expect(s.translate(Language.portuguese), 'Bem-vindo');
    });

    test('translate(english) returns en field', () {
      final s = t(pt: 'Bem-vindo', en: 'Welcome');
      expect(s.translate(Language.english), 'Welcome');
    });

    test('tr() extension is identical to translate()', () {
      final s = t(pt: 'Castelejo', en: 'Castle');
      expect(s.tr(Language.portuguese), s.translate(Language.portuguese));
      expect(s.tr(Language.english), s.translate(Language.english));
    });

    test('empty strings are valid', () {
      final s = t(pt: '', en: '');
      expect(s.pt, '');
      expect(s.en, '');
    });

    test('value equality — same content equals', () {
      final a = t(pt: 'Azulejo', en: 'Tile');
      final b = t(pt: 'Azulejo', en: 'Tile');
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
    });

    test('value equality — different content does not equal', () {
      final a = t(pt: 'Azulejo', en: 'Tile');
      final b = t(pt: 'Azulejo', en: 'Azulejo');
      expect(a, isNot(equals(b)));
    });

    test('JSON round-trip preserves content', () {
      final original = t(pt: 'Lisboa', en: 'Lisbon');
      final json = original.toJson();
      final decoded = TranslatableString.fromJson(json);
      expect(decoded, equals(original));
    });

    test('toString contains both pt and en', () {
      final s = t(pt: 'Fado', en: 'Fado');
      expect(s.toString(), contains('pt: Fado'));
      expect(s.toString(), contains('en: Fado'));
    });
  });

  // ===========================================================================
  // 2. Language enum
  // ===========================================================================

  group('Language enum', () {
    test('Portuguese is the first value', () {
      expect(Language.values.first, Language.portuguese);
    });

    test('all values covered', () {
      // Ensures test is updated if a new language is added (currently PT, EN, ES)
      expect(
        Language.values.length,
        3,
        reason: 'Add new language coverage when Language enum grows',
      );
    });

    test('language display metadata is non-empty', () {
      for (final lang in Language.values) {
        expect(lang.displayName, isNotEmpty);
        expect(lang.code, isNotEmpty);
      }
    });

    test('translate dispatches correctly for all languages', () {
      final s = t(pt: 'PT', en: 'EN');
      for (final lang in Language.values) {
        final result = s.translate(lang);
        switch (lang) {
          case Language.portuguese:
            expect(result, 'PT');
          case Language.english:
            expect(result, 'EN');
          case Language.spanish:
            // No es: provided — TranslatableString falls back to English
            expect(result, 'EN');
        }
      }
    });

    test('translate(spanish) with es: provided returns Spanish', () {
      final s = TranslatableString(pt: 'Olá', en: 'Hello', es: 'Hola');
      expect(s.translate(Language.spanish), 'Hola');
    });

    test('translate(spanish) without es: falls back to English', () {
      final s = t(pt: 'Olá', en: 'Hello'); // no es:
      expect(s.translate(Language.spanish), 'Hello');
    });
  });

  // ===========================================================================
  // 3. isNavigatingProvider — one-shot flag
  // ===========================================================================

  group('isNavigatingProvider — one-shot flag', () {
    late ProviderContainer c;

    setUp(() => c = ProviderContainer());
    tearDown(() => c.dispose());

    test('initial state is false', () {
      expect(c.read(isNavigatingProvider), isFalse);
    });

    test('set(true) makes state true', () {
      c.read(isNavigatingProvider.notifier).set(true);
      expect(c.read(isNavigatingProvider), isTrue);
    });

    test('set(false) after set(true) resets to false', () {
      c.read(isNavigatingProvider.notifier).set(true);
      c.read(isNavigatingProvider.notifier).set(false);
      expect(c.read(isNavigatingProvider), isFalse);
    });

    test('consume() returns current value then resets to false', () {
      c.read(isNavigatingProvider.notifier).set(true);
      final consumed = c.read(isNavigatingProvider.notifier).consume();
      expect(consumed, isTrue, reason: 'consume returns the pre-reset value');
      expect(
        c.read(isNavigatingProvider),
        isFalse,
        reason: 'flag is reset after consume',
      );
    });

    test('consume() on false state returns false and stays false', () {
      final consumed = c.read(isNavigatingProvider.notifier).consume();
      expect(consumed, isFalse);
      expect(c.read(isNavigatingProvider), isFalse);
    });

    test('consume() is idempotent — second call still false', () {
      c.read(isNavigatingProvider.notifier).set(true);
      c.read(isNavigatingProvider.notifier).consume();
      final second = c.read(isNavigatingProvider.notifier).consume();
      expect(second, isFalse);
    });
  });

  // ===========================================================================
  // 4. navHistoryProvider — push / undo / redo / overflow
  // ===========================================================================

  group('navHistoryProvider — push', () {
    late ProviderContainer c;
    late NavHistoryNotifier notifier;

    setUp(() {
      c = ProviderContainer();
      notifier = c.read(navHistoryProvider.notifier);
    });
    tearDown(() => c.dispose());

    test('initial state — empty stack, currentIndex = -1', () {
      final s = c.read(navHistoryProvider);
      expect(s.entries, isEmpty);
      expect(s.currentIndex, -1);
    });

    test('first push adds entry and sets currentIndex to 0', () {
      notifier.push('/');
      final s = c.read(navHistoryProvider);
      expect(s.entries.length, 1);
      expect(s.currentIndex, 0);
      expect(s.current?.path, '/');
    });

    test('second push appends and advances currentIndex', () {
      notifier.push('/');
      notifier.push('/panorama');
      final s = c.read(navHistoryProvider);
      expect(s.entries.length, 2);
      expect(s.currentIndex, 1);
      expect(s.current?.path, '/panorama');
    });

    test('push after undo trims the future entries (forward trim)', () {
      // [/, /panorama, /explore] then UNDO twice to get back to /
      notifier.push('/');
      notifier.push('/panorama');
      notifier.push('/explore');
      // Simulate two browser BACKs
      notifier.undoRedo('/panorama'); // currentIndex: 2 → 1
      notifier.undoRedo('/'); // currentIndex: 1 → 0

      // Now push a new page — /explore and /panorama future should be trimmed
      notifier.push('/gallery');
      final s = c.read(navHistoryProvider);
      expect(s.entries.map((e) => e.path).toList(), ['/', '/gallery']);
      expect(s.currentIndex, 1);
    });
  });

  group('navHistoryProvider — undoRedo', () {
    late ProviderContainer c;
    late NavHistoryNotifier notifier;

    setUp(() {
      c = ProviderContainer();
      notifier = c.read(navHistoryProvider.notifier);
    });
    tearDown(() => c.dispose());

    test('undoRedo goes back (UNDO) when path matches previous entry', () {
      notifier.push('/');
      notifier.push('/panorama');
      notifier.undoRedo('/'); // browser BACK
      expect(c.read(navHistoryProvider).currentIndex, 0);
      expect(c.read(navHistoryProvider).current?.path, '/');
    });

    test('undoRedo goes forward (REDO) when path matches next entry', () {
      notifier.push('/');
      notifier.push('/panorama');
      notifier.undoRedo('/'); // BACK to /
      notifier.undoRedo('/panorama'); // FORWARD to /panorama
      expect(c.read(navHistoryProvider).currentIndex, 1);
      expect(c.read(navHistoryProvider).current?.path, '/panorama');
    });

    test('previous is null when at first entry', () {
      notifier.push('/');
      expect(c.read(navHistoryProvider).previous, isNull);
    });

    test('next is null when at last entry', () {
      notifier.push('/');
      notifier.push('/panorama');
      expect(c.read(navHistoryProvider).next, isNull);
    });
  });

  group('navHistoryProvider — overflow trim', () {
    late ProviderContainer c;
    late NavHistoryNotifier notifier;

    setUp(() {
      c = ProviderContainer();
      notifier = c.read(navHistoryProvider.notifier);
    });
    tearDown(() => c.dispose());

    test('pushing more than maxEntries trims oldest entries', () {
      // Push 55 entries (maxEntries = 50)
      for (var i = 0; i < 55; i++) {
        notifier.push('/page-$i');
      }
      final s = c.read(navHistoryProvider);
      expect(s.entries.length, maxEntries);
      // Oldest entry is /page-5 (first 5 trimmed)
      expect(s.entries.first.path, '/page-5');
      // Most recent is /page-54
      expect(s.entries.last.path, '/page-54');
    });
  });
}
