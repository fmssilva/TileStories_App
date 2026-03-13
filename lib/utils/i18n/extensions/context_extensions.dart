import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/language.dart';
import '../models/translatable_string.dart';
import '../providers/language_provider.dart';

/// @index-extension WidgetRef
/// @layer core/i18n
/// @description Convenience extension on WidgetRef for accessing language state and translation in widgets
/// @methods language (getter), tr(TranslatableString)
/// @usage Works only in ConsumerWidget or widgets with WidgetRef access
/// @depends-on core/i18n/models/language, core/i18n/models/translatable_string, core/i18n/providers/language_provider
/// @domain-usage Used throughout all widgets needing translation (ref.tr(), ref.language)
///
/// Extensions on WidgetRef for easy translation access
///
/// This provides convenient methods to get the current language
/// and translate strings within widgets.
///
/// Important: These only work in ConsumerWidget or widgets with WidgetRef.
extension I18nWidgetRef on WidgetRef {
  /// Get the current selected language
  ///
  /// This watches the language provider, so the widget will rebuild
  /// when the language changes.
  ///
  /// Example:
  /// ```dart
  /// class MyWidget extends ConsumerWidget {
  ///   @override
  ///   Widget build(BuildContext context, WidgetRef ref) {
  ///     final lang = ref.language; // Gets current language
  ///     // Widget automatically rebuilds when language changes
  ///   }
  /// }
  /// ```
  Language get language => watch(languageProvider);

  /// Translate a TranslatableString to the current language
  ///
  /// This is the main translation method used throughout the app.
  /// It automatically uses the current language and rebuilds
  /// when the language changes.
  ///
  /// Usage examples:
  /// ```dart
  /// // Inline translation
  /// Text(ref.tr(t(pt: 'Olá', en: 'Hello')))
  ///
  /// // From model data
  /// Text(ref.tr(poi.name))
  ///
  /// // From domain strings
  /// Text(ref.tr(PanoramaStrings.search))
  /// ```
  String tr(TranslatableString text) {
    return text.translate(language);
  }
}
