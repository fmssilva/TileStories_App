import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/utils/i18n/models/language.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';

void main() {
  group('Language.fromCode()', () {
    test('returns portuguese for "pt"', () {
      expect(Language.fromCode('pt'), Language.portuguese);
    });

    test('returns english for "en"', () {
      expect(Language.fromCode('en'), Language.english);
    });

    test('returns spanish for "es"', () {
      expect(Language.fromCode('es'), Language.spanish);
    });

    test('returns defaultLanguage (portuguese) for unknown code', () {
      expect(Language.fromCode('zz'), Language.portuguese);
    });

    test('returns defaultLanguage (portuguese) for empty string', () {
      expect(Language.fromCode(''), Language.portuguese);
    });
  });

  group('TranslatableString.translate()', () {
    const full = TranslatableString(pt: 'Olá', en: 'Hello', es: 'Hola');

    test('returns Portuguese text', () {
      expect(full.translate(Language.portuguese), 'Olá');
    });

    test('returns English text', () {
      expect(full.translate(Language.english), 'Hello');
    });

    test('returns Spanish text when provided', () {
      expect(full.translate(Language.spanish), 'Hola');
    });

    test('falls back to English when Spanish is null', () {
      const noEs = TranslatableString(pt: 'Olá', en: 'Hello');
      expect(noEs.translate(Language.spanish), 'Hello');
    });
  });

  group('t() shorthand', () {
    test('creates TranslatableString with all three languages', () {
      final ts = t(pt: 'Azulejo', en: 'Tile', es: 'Azulejo');
      expect(ts.pt, 'Azulejo');
      expect(ts.en, 'Tile');
      expect(ts.es, 'Azulejo');
    });

    test('creates TranslatableString without Spanish (es is null)', () {
      final ts = t(pt: 'Azulejo', en: 'Tile');
      expect(ts.es, isNull);
      expect(ts.translate(Language.spanish), 'Tile'); // fallback
    });
  });
}
