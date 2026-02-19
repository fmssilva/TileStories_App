import 'package:shared_preferences/shared_preferences.dart';
import '../models/language.dart';

/// @index-util i18n-persistence
/// @layer core/i18n
/// @description SharedPreferencesAsync persistence layer for language selection
/// @methods getLanguage(), saveLanguage()
/// @storage-key "app_language"
/// @storage-backend SharedPreferencesAsync (platform-specific: iOS NSUserDefaults, Android DataStore/SharedPreferences, Windows Registry)
/// @depends-on core/i18n/models/language, package:shared_preferences
/// @domain-usage Used by LanguageNotifier to persist/restore language across app restarts
///
/// Handles persistence of language selection using SharedPreferencesAsync
///
/// This utility saves and loads the user's language preference
/// so it persists across app restarts.
class LanguageStorage {
  /// Key used to store language in SharedPreferencesAsync
  static const String _key = 'app_language';

  /// SharedPreferencesAsync instance (singleton pattern)
  static final SharedPreferencesAsync _asyncPrefs = SharedPreferencesAsync();

  /// Get the stored language preference
  ///
  /// Returns the previously saved Language, or null if none was saved.
  /// If an error occurs during retrieval, returns null and logs the error.
  ///
  /// Example:
  /// ```dart
  /// final savedLang = await LanguageStorage.getLanguage();
  /// if (savedLang != null) {
  ///   // Use saved language
  /// } else {
  ///   // Use default language
  /// }
  /// ```
  static Future<Language?> getLanguage() async {
    try {
      // Get the saved language code (e.g., 'pt', 'en')
      final code = await _asyncPrefs.getString(_key);

      // Convert code to Language enum
      if (code != null) {
        return Language.fromCode(code);
      }
    } catch (e) {
      // Log error but don't crash - return null to use default
      // ignore: avoid_print
      print('Error loading language: $e');
    }

    // No saved language found
    return null;
  }

  /// Save the language preference
  ///
  /// Persists the language selection so it's remembered
  /// even after the app is closed and reopened.
  ///
  /// Example:
  /// ```dart
  /// await LanguageStorage.saveLanguage(Language.english);
  /// ```
  static Future<void> saveLanguage(Language language) async {
    try {
      // Save the language code (e.g., 'pt', 'en')
      await _asyncPrefs.setString(_key, language.code);
    } catch (e) {
      // Log error but don't crash - next time will use default
      // ignore: avoid_print
      print('Error saving language: $e');
    }
  }
}
