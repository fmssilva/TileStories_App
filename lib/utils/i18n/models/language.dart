import 'package:freezed_annotation/freezed_annotation.dart';

/// @index-model i18n
/// @layer core
/// @description Enum dos idiomas suportados (PT/EN) com código ISO, nome e bandeira
/// @fields code, displayName, flag
/// @serialization json_annotation
/// @domain-usage Todos os domínios (panorama, buildings, ar_tracking)
///
/// Represents the supported languages in the application
///
/// Each language has a code (ISO 639-1), display name, and flag emoji.
/// This enum is used throughout the app to manage language selection
/// and translations.
enum Language {
  /// Portuguese language (default)
  @JsonValue('pt')
  portuguese('pt', 'Português', '🇵🇹'),

  /// English language
  @JsonValue('en')
  english('en', 'English', '🇬🇧'),

  /// Spanish language (optional — strings fall back to English if not provided)
  @JsonValue('es')
  spanish('es', 'Español', '🇪🇸');

  // To add more languages in the future, add enum values here.

  /// Constructor for Language enum
  ///
  /// [code]: ISO 639-1 language code (e.g., 'pt', 'en')
  /// [displayName]: Human-readable name in the language itself
  /// [flag]: Flag emoji representing the language's primary country
  const Language(this.code, this.displayName, this.flag);

  /// ISO 639-1 language code
  final String code;

  /// Display name in the language itself (e.g., "Português", "English")
  final String displayName;

  /// Flag emoji for UI display
  final String flag;

  /// Default language for the application (Portuguese)
  static const Language defaultLanguage = Language.portuguese;

  /// Get language from code string
  ///
  /// Returns the Language enum that matches the given code,
  /// or [defaultLanguage] if no match is found.
  ///
  /// Example:
  /// ```dart
  /// final lang = Language.fromCode('en'); // Returns Language.english
  /// final invalid = Language.fromCode('xyz'); // Returns Language.portuguese
  /// ```
  static Language fromCode(String code) {
    return Language.values.firstWhere(
      (lang) => lang.code == code,
      orElse: () => defaultLanguage,
    );
  }
}
