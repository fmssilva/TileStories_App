import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import '../models/language.dart';
import '../providers/language_provider.dart';

/// @index-widget i18n-switcher
/// @layer core/i18n
/// @description PopupMenuButton widget for language selection with flag emoji and checkmark
/// @ui-type ConsumerWidget (dropdown menu)
/// @state Watches languageProvider, rebuilds on language change
/// @actions onSelected -> calls languageProvider.notifier.setLanguage()
/// @depends-on core/i18n/models/language, core/i18n/providers/language_provider
/// @domain-usage Typically placed in AppBar actions for global language switching
///
/// A dropdown button widget for switching between languages
///
/// Displays the current language flag and code, and provides
/// a popup menu to select from available languages.
///
/// Usage:
/// ```dart
/// AppBar(
///   actions: [
///     const LanguageSwitcher(),
///   ],
/// )
/// ```
class LanguageSwitcher extends ConsumerWidget {
  const LanguageSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the current language - rebuilds when it changes
    final currentLanguage = ref.watch(languageProvider);

    return Tooltip(
      message: 'Select language',
      child: Semantics(
        label: 'Language selector, current: ${currentLanguage.displayName}',
        button: true,
        child: PopupMenuButton<Language>(
          // Icon showing current language
          icon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Flag emoji
              Text(currentLanguage.flag, style: context.titleLarge),
              const SizedBox(width: 4),
              // Language code (e.g., "PT", "EN")
              Text(
                currentLanguage.code.toUpperCase(),
                style: context.labelMedium.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          // When user selects a language
          onSelected: (Language language) {
            // Update the language provider (triggers app-wide rebuild)
            ref.read(languageProvider.notifier).setLanguage(language);
          },
          // Build menu items for each available language
          itemBuilder: (BuildContext context) {
            return Language.values.map((Language language) {
              // Each language gets a menu item
              return PopupMenuItem<Language>(
                value: language,
                child: Row(
                  children: [
                    // Flag emoji
                    Text(language.flag, style: context.titleLarge),
                    const SizedBox(width: 12),
                    // Language name (in that language)
                    Text(language.displayName),
                    // Check mark if this is the current language
                    if (language == currentLanguage)
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Icon(
                          Icons.check,
                          size: 16,
                          color: context.success,
                        ),
                      ),
                  ],
                ),
              );
            }).toList();
          },
        ),
      ),
    );
  }
}
