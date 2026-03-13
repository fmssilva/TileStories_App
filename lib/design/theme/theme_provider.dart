import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Theme mode state provider
///
/// Manages app theme mode (light/dark/system) with persistence.
///
/// The initial value is supplied by [main] (pre-loaded before runApp) to
/// prevent the startup flicker that would occur if we read from
/// SharedPreferences asynchronously inside [build].
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  /// SharedPreferences key — public so [main] can read the same value
  /// during pre-loading to avoid a startup flicker.
  static const String prefsKey = 'theme_mode';

  static final SharedPreferencesAsync _asyncPrefs = SharedPreferencesAsync();
  // NOTE: `_asyncPrefs` is `static final` for simplicity — one instance shared
  // across all notifier instances (there is only ever one in production).
  // If you need to test persistence in isolation, supply a mock via
  // `ProviderScope(overrides: [themeModeProvider.overrideWith(...)])` instead
  // of injecting the SharedPreferences instance directly.

  /// Optional initial mode injected at construction time (set by [main]
  /// via `overrideWith` so the first frame shows the correct theme).
  final ThemeMode? initialMode;

  ThemeModeNotifier({this.initialMode});

  @override
  ThemeMode build() {
    // Use the pre-loaded value when provided; otherwise fall back to system.
    // No async call here means no flicker — the initial value is already known.
    return initialMode ?? ThemeMode.system;
  }

  /// Set theme mode and persist to storage
  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;

    try {
      await _asyncPrefs.setString(prefsKey, mode.name);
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
