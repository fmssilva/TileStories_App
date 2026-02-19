import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Theme mode state provider
///
/// Manages app theme mode (light/dark/system) with persistence
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const String _key = 'theme_mode';
  static final SharedPreferencesAsync _asyncPrefs = SharedPreferencesAsync();

  @override
  ThemeMode build() {
    // Load theme mode asynchronously
    _loadThemeMode();
    return ThemeMode.system;
  }

  /// Load theme mode from SharedPreferencesAsync
  Future<void> _loadThemeMode() async {
    try {
      final themeModeString = await _asyncPrefs.getString(_key);

      if (themeModeString != null) {
        state = ThemeMode.values.firstWhere(
          (mode) => mode.name == themeModeString,
          orElse: () => ThemeMode.system,
        );
      }
    } catch (e) {
      // Error loading theme mode - keep default
    }
  }

  /// Set theme mode and persist to storage
  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;

    try {
      await _asyncPrefs.setString(_key, mode.name);
    } catch (e) {
      // Error saving theme mode
    }
  }

  /// Toggle between light and dark modes
  Future<void> toggle() async {
    final newMode = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    await setThemeMode(newMode);
  }

  /// Cycle through all modes: light → dark → system → light
  Future<void> cycle() async {
    ThemeMode newMode;
    switch (state) {
      case ThemeMode.light:
        newMode = ThemeMode.dark;
        break;
      case ThemeMode.dark:
        newMode = ThemeMode.system;
        break;
      case ThemeMode.system:
        newMode = ThemeMode.light;
        break;
    }
    await setThemeMode(newMode);
  }
}
