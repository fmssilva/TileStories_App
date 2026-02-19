import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme_provider.dart';
import '../../../i18n/extensions/context_extensions.dart';
import '../../../i18n/models/translatable_string.dart';

/// A button to toggle between light and dark themes
///
/// Shows sun icon for light mode, moon icon for dark mode
/// Default is system preference, user can override by toggling
///
/// Usage:
/// ```dart
/// AppBar(actions: [ThemeSwitcher()])
/// ```
class ThemeSwitcher extends ConsumerWidget {
  const ThemeSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    // Get the actual brightness being displayed
    final brightness = _getEffectiveBrightness(context, themeMode);
    final isLight = brightness == Brightness.light;

    return IconButton(
      icon: Icon(isLight ? Icons.light_mode : Icons.dark_mode),
      tooltip: ref.tr(
        isLight
            ? t(
                pt: 'Tema Claro (mudar para escuro)',
                en: 'Light Theme (switch to dark)',
              )
            : t(
                pt: 'Tema Escuro (mudar para claro)',
                en: 'Dark Theme (switch to light)',
              ),
      ),
      onPressed: () {
        ref.read(themeModeProvider.notifier).toggle();
      },
    );
  }

  /// Get the effective brightness considering system mode
  Brightness _getEffectiveBrightness(BuildContext context, ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return Brightness.light;
      case ThemeMode.dark:
        return Brightness.dark;
      case ThemeMode.system:
        return MediaQuery.of(context).platformBrightness;
    }
  }
}

/// Theme switcher with menu to select specific modes
///
/// Shows popup menu with all theme options
///
/// Usage:
/// ```dart
/// AppBar(actions: [ThemeSwitcherMenu()])
/// ```
class ThemeSwitcherMenu extends ConsumerWidget {
  const ThemeSwitcherMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return PopupMenuButton<ThemeMode>(
      icon: Icon(_getIconForThemeMode(themeMode)),
      tooltip: ref.tr(t(pt: 'Escolher tema', en: 'Choose theme')),
      onSelected: (ThemeMode mode) {
        ref.read(themeModeProvider.notifier).setThemeMode(mode);
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<ThemeMode>>[
        PopupMenuItem<ThemeMode>(
          value: ThemeMode.light,
          child: Row(
            children: [
              const Icon(Icons.light_mode),
              const SizedBox(width: 12),
              Text(ref.tr(t(pt: 'Tema Claro', en: 'Light Theme'))),
              if (themeMode == ThemeMode.light)
                const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(Icons.check, size: 16),
                ),
            ],
          ),
        ),
        PopupMenuItem<ThemeMode>(
          value: ThemeMode.dark,
          child: Row(
            children: [
              const Icon(Icons.dark_mode),
              const SizedBox(width: 12),
              Text(ref.tr(t(pt: 'Tema Escuro', en: 'Dark Theme'))),
              if (themeMode == ThemeMode.dark)
                const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(Icons.check, size: 16),
                ),
            ],
          ),
        ),
        PopupMenuItem<ThemeMode>(
          value: ThemeMode.system,
          child: Row(
            children: [
              const Icon(Icons.brightness_auto),
              const SizedBox(width: 12),
              Text(ref.tr(t(pt: 'Automático', en: 'Automatic'))),
              if (themeMode == ThemeMode.system)
                const Padding(
                  padding: EdgeInsets.only(left: 8),
                  child: Icon(Icons.check, size: 16),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Get the appropriate icon for the current theme mode
  IconData _getIconForThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return Icons.light_mode;
      case ThemeMode.dark:
        return Icons.dark_mode;
      case ThemeMode.system:
        return Icons.brightness_auto;
    }
  }
}
