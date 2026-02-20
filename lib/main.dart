import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'design/theme/app_theme.dart';
import 'design/theme/theme_provider.dart';
import 'navigation/navConfig/router_config.dart';
import 'testing/test_tasks_floating.dart';

/// App entry point - runs when app starts
void main() {
  debugPrint('[APP] starting');
  runApp(const ProviderScope(child: MyApp()));
}

/// Root app widget defining theme and routing
///
/// STUDENT NOTE: This widget sets up the core app infrastructure:
/// 1. Theme configuration (light/dark modes)
/// 2. Routing system (go_router for navigation)
/// 3. Navigation observers (for history tracking)
///
/// WHY ConsumerStatefulWidget?
/// - Gives access to ref for watching Riverpod providers
/// - Can reactively rebuild when theme changes
/// - Router is created ONCE in initState, not recreated on every rebuild
class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    // Create the router ONCE. Recreating it on every build causes go_router
    // to reset navigation state, which misclassifies browser back as a push.
    _router = createRouter(ref);
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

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

      // Router configuration (handles URL parsing and navigation).
      // Created once in initState — recreating on every build would cause
      // go_router to misclassify browser back as a new push navigation.
      routerConfig: _router,

      // =========================================================================
      // THEME CONFIGURATION
      // =========================================================================
      // STUDENT NOTE: Themes define colors, text styles, spacing, etc.
      // Light theme: Clean, white background inspired by TileStories logo
      theme: AppTheme.light(),

      // Dark theme: Deep blue tones inspired by Lisbon night sky
      darkTheme: AppTheme.dark(),

      // Theme mode from provider (light/dark/system)
      // User can switch switches themes using the theme toggle button
      themeMode: themeMode,

      // =========================================================================
      // DEBUG OVERLAY
      // =========================================================================
      // Wraps the router's child inside a Stack so the floating checklist
      // sits inside MaterialApp's Directionality/MediaQuery ancestors.
      // The builder is a no-op in release mode (TestTasksFloating returns
      // SizedBox.shrink when !kDebugMode).
      builder: kDebugMode
          ? (context, child) => Stack(
              children: [
                child ?? const SizedBox.shrink(),
                const Positioned(
                  bottom: 16,
                  right: 16,
                  child: TestTasksFloating(),
                ),
              ],
            )
          : null,
    );
  }
}
