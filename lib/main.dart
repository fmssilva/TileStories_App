import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'design/theme/app_theme.dart';
import 'design/theme/theme_provider.dart';
import 'navigation/navConfig/router_config.dart';

/// App entry point - runs when app starts
void main() {
  debugPrint('🚀 App starting');
  runApp(const ProviderScope(child: MyApp()));
}

/// Root app widget defining theme and routing
///
/// STUDENT NOTE: This widget sets up the core app infrastructure:
/// 1. Theme configuration (light/dark modes)
/// 2. Routing system (go_router for navigation)
/// 3. Navigation observers (for history tracking)
///
/// WHY ConsumerWidget?
/// - Gives access to ref for watching Riverpod providers
/// - Can reactively rebuild when theme changes
/// - Type-safe alternative to Consumer wrapper
class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final router = createRouter(ref);

    // =========================================================================
    // ZOOM STRATEGY
    // =========================================================================
    // STUDENT NOTE: This app supports browser-native zoom via viewport meta tag
    //
    // Browser Zoom (Ctrl+/-, Pinch gestures on mobile):
    //    - Enabled via viewport meta tag in web/index.html
    //    - Supports zoom out to 30% (see whole site small)
    //    - Supports zoom in to 300%
    //    - Automatically handles both:
    //      a) Responsive reorganization (Ctrl+/- changes layout breakpoints)
    //      b) Transform zoom (pinch gestures preserve layout)
    //    - Native browser behavior, no custom widgets needed
    //
    // WHY browser-native instead of InteractiveViewer?
    // - InteractiveViewer causes infinite layout constraints with MaterialApp
    // - Browser zoom works identically on mobile (pinch) and desktop (Ctrl+/-)
    // - Users expect native zoom behavior
    // - Simpler, more maintainable, no custom code needed

    return MaterialApp.router(
      // =========================================================================
      // APP METADATA
      // =========================================================================
      title: 'TileStories - Grande Panorama de Lisboa',
      debugShowCheckedModeBanner: false,

      // =========================================================================
      // ROUTING CONFIGURATION
      // =========================================================================
      // STUDENT NOTE: MaterialApp.router() is the modern way to use go_router
      // It replaces the old MaterialApp(routes: {...}) pattern

      // Router configuration (handles URL parsing and navigation)
      routerConfig: router,

      // =========================================================================
      // THEME CONFIGURATION
      // =========================================================================
      // STUDENT NOTE: Themes define colors, text styles, spacing, etc.
      // Light theme: Clean, white background inspired by TileStories logo
      theme: AppTheme.light(),

      // Dark theme: Deep blue tones inspired by Lisbon night sky
      darkTheme: AppTheme.dark(),

      // Theme mode from provider (light/dark/system)
      // User can switch themes using the theme toggle button
      themeMode: themeMode,
    );
  }
}
