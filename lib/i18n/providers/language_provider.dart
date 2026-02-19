import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/language.dart';
import '../utils/language_storage.dart';

/// @index-provider i18n-language
/// @layer core/i18n
/// @description Riverpod StateNotifierProvider for managing app language state with persistence
/// @state Language (enum: PT or EN)
/// @methods setLanguage(), toggleLanguage(), _loadStoredLanguage()
/// @persistence Uses LanguageStorage for SharedPreferences persistence
/// @depends-on core/i18n/models/language, core/i18n/utils/language_storage
/// @domain-usage Global - watched by all widgets needing language context
///
/// Provider for the current selected language
///
/// This is the main state provider for language management.
/// It handles:
/// - Loading saved language on app start
/// - Changing language
/// - Persisting language selection
///
/// Usage:
/// ```dart
/// // Get current language
/// final currentLang = ref.watch(languageProvider);
///
/// // Change language
/// ref.read(languageProvider.notifier).setLanguage(Language.english);
/// ```
final languageProvider = NotifierProvider<LanguageNotifier, Language>(
  LanguageNotifier.new,
);

/// Manages the language state and persistence
///
/// This notifier:
/// 1. Starts with default language (Portuguese)
/// 2. Immediately loads saved language from storage
/// 3. Provides methods to change and persist language
class LanguageNotifier extends Notifier<Language> {
  /// Creates the notifier with default language
  ///
  /// Automatically triggers loading of saved language preference
  @override
  Language build() {
    // Load saved language asynchronously
    _loadStoredLanguage();
    return Language.defaultLanguage;
  }

  /// Load language from persistent storage
  ///
  /// Called automatically when the notifier is created.
  /// If a language was previously saved, it will be restored.
  Future<void> _loadStoredLanguage() async {
    final stored = await LanguageStorage.getLanguage();

    // Only update if a language was saved
    if (stored != null) {
      state = stored;
    }
    // Otherwise, keep using the default language
  }

  /// Change the current language and save the preference
  ///
  /// This updates the app's language immediately and saves
  /// the choice for future app launches.
  ///
  /// Example:
  /// ```dart
  /// await ref.read(languageProvider.notifier).setLanguage(Language.english);
  /// ```
  Future<void> setLanguage(Language language) async {
    // Update state (this triggers rebuilds of watching widgets)
    state = language;

    // Save to storage for next app launch
    await LanguageStorage.saveLanguage(language);
  }

  /// Toggle between Portuguese and English
  ///
  /// Convenient method for quickly switching between the two
  /// main languages. Useful for a toggle button.
  ///
  /// Example:
  /// ```dart
  /// // User taps toggle button
  /// await ref.read(languageProvider.notifier).toggleLanguage();
  /// ```
  Future<void> toggleLanguage() async {
    // Determine new language (opposite of current)
    final newLang =
        state == Language.portuguese ? Language.english : Language.portuguese;

    // Set the new language
    await setLanguage(newLang);
  }
}
