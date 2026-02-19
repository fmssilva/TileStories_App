import 'package:freezed_annotation/freezed_annotation.dart';
import 'language.dart';

// Freezed will generate code for immutability and JSON serialization
part 'translatable_string.freezed.dart';
part 'translatable_string.g.dart';

/// @index-model i18n
/// @layer core
/// @description String com traduções inline (PT/EN)
/// @fields pt, en
/// @serialization freezed + json_serializable
/// @domain-usage All domains (names, descriptions, UI labels, messages)
///
/// Represents a string with translations in multiple languages
/// Instead of having separate language files,
/// translations are defined inline where they're used.
///
/// Usage example:
/// For inline usage, use the shorthand `t()` function:
/// Text(ref.tr(t(pt: 'Olá', en: 'Hello')))
///
/// Or create a variable for reuse:
/// final title = TranslatableString(
///   pt: 'Castelo de São Jorge',
///   en: 'St. George Castle',);
///
/// final translated = ref.tr(title);
@freezed
sealed class TranslatableString with _$TranslatableString {
  /// Creates a TranslatableString with Portuguese and English translations
  const factory TranslatableString({
    required String pt, // Portuguese - required
    required String en, // English - required
    // Future languages with fallback:
    // String? es, // Spanish - optional, falls back to English if not provided
    // String? fr, // French - optional, falls back to English if not provided
  }) = _TranslatableString;

  /// Creates TranslatableString from JSON
  ///
  /// Expected JSON format:
  /// {
  ///   "pt": "Texto em português",
  ///   "en": "Text in English"
  /// }
  factory TranslatableString.fromJson(Map<String, dynamic> json) =>
      _$TranslatableStringFromJson(json);

  // Private constructor for methods
  const TranslatableString._();

  /// Returns the text in the requested language.
  String translate(Language language) {
    switch (language) {
      case Language.portuguese:
        return pt;
      case Language.english:
        return en;
      // Future languages with fallback:
      // case Language.spanish:
      //   return es ?? en; // Falls back to English if Spanish not provided
      // case Language.french:
      //   return fr ?? en; // Falls back to English if French not provided
    }
  }
}

/// @index-extension TranslatableString
/// @layer core
/// @description Adds shorthand method tr() to TranslatableString for easy translation
/// @domain-usage All domains (names, descriptions, UI labels, messages)
///
/// Extension to get translated string easily
/// This provides a shorter syntax for getting translations:
/// text.tr(Language.english) // Instead of text.translate(Language.english)
extension TranslatableStringX on TranslatableString {
  String tr(Language language) => translate(language);
}

/// @index-util i18n-helper
/// @layer core
/// @description Shorthand function t() to create TranslatableString inline
/// @domain-usage All domains (UI labels, tooltips, messages)
///
/// Shorthand function for creating inline translations
/// // Simple inline translation
/// Text(ref.tr(t(pt: 'Olá', en: 'Hello')))
///
/// // Store in variable if used multiple times
/// final greeting = t(pt: 'Olá', en: 'Hello');
/// Text(ref.tr(greeting))
TranslatableString t({
  required String pt,
  required String en,
  // Future:
  // String? es,
  // String? fr,
}) {
  return TranslatableString(
    pt: pt,
    en: en,
    // es: es,
    // fr: fr,
  );
}
