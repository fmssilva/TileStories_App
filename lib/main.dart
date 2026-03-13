import 'dart:async' show runZonedGuarded;
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'design/theme/app_theme.dart';
import 'design/theme/color_scheme_builder.dart';
import 'design/theme/theme_provider.dart';
import 'navigation/navConfig/router_config.dart';
import 'test_utils/test_tasks_floating.dart';
import 'utils/focus/safe_reading_order_policy.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Root ScaffoldMessenger key — module-level so any file can import and use it.
//
// WHY NEEDED:
//   Widgets inside a modal bottom sheet call ScaffoldMessenger.of(context).
//   That lookup walks UP the widget tree and finds the *sheet's* inner
//   ScaffoldMessenger, not the app-root one.  As a result, SnackBars render
//   BELOW the sheet modal.
//
//   By passing rootScaffoldMessengerKey to MaterialApp.router, Flutter
//   attaches the root-level messenger to that key.  Any code that calls
//   rootScaffoldMessengerKey.currentState!.showSnackBar(...) bypasses the
//   modal layer entirely and the SnackBar always appears on top.
// ─────────────────────────────────────────────────────────────────────────────
final rootScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

// _SafeReadingOrderPolicy is defined in lib/utils/focus/safe_reading_order_policy.dart
// It is imported above and used in MyApp.build() via FocusTraversalGroup.
// See that file for the full rationale and implementation details.

/// App entry point — pre-loads persisted theme before first frame
/// to avoid the startup flicker caused by async SharedPreferences reads.
void main() {
  // ─────────────────────────────────────────────────────────────────────────
  // ZONE-LEVEL ERROR GUARD — outermost layer of defence.
  //
  // WHY runZonedGuarded?
  //   On Flutter Web, the _RenderTheater "NEEDS-LAYOUT" assertion is thrown
  //   as a Dart AssertionError inside a microtask dispatched by the Flutter
  //   engine's focus machinery (_ViewState.didChangeViewFocus).  Because
  //   _ViewState hardcodes its own ReadingOrderTraversalPolicy instance,
  //   no FocusTraversalGroup policy override can intercept this path.
  //
  //   Chrome's JS runtime sees the thrown error *before* Dart's
  //   PlatformDispatcher.instance.onError runs and marks it "Uncaught" in
  //   DevTools.  runZonedGuarded wraps ALL code in an error zone that catches
  //   the error synchronously at the Dart level, before it escapes to the JS
  //   engine.  Chrome therefore never marks it "Uncaught".
  //
  // LAYERS OF DEFENCE (belt-and-suspenders):
  //   1. runZonedGuarded (here) — catches at zone level, suppresses before JS
  //   2. FlutterError.onError  — catches framework-routed errors (A)
  //   3. PlatformDispatcher.instance.onError — catches engine-level errors (B)
  //   4. SafeReadingOrderPolicy (FocusTraversalGroup wrappers) — prevents the
  //      error at the source for nodes in those groups
  //
  // SAFETY:
  //   The zone handler is narrow: only AssertionErrors whose message matches
  //   the exact RenderTheater layout predicate are swallowed.  All other
  //   errors are re-thrown so they are not silently lost.
  // ─────────────────────────────────────────────────────────────────────────
  runZonedGuarded(_appMain, (error, stack) {
    if (_isRenderTheaterError(error.toString())) {
      // Transient startup race — _RenderTheater not yet laid out when the
      // browser fires its first view-focus event.  Safe to ignore.
      return;
    }
    // Re-throw everything else so it surfaces normally.
    // ignore: only_throw_errors
    throw error;
  });
}

/// Returns true when [msg] describes the known transient
/// "_RenderTheater NEEDS-LAYOUT" startup race on Flutter Web.
bool _isRenderTheaterError(String msg) =>
    msg.contains('RenderBox was not laid out') &&
    (msg.contains('_RenderTheater') || msg.contains('RenderTheater'));

Future<void> _appMain() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ─────────────────────────────────────────────────────────────────────────
  // FRAMEWORK & ENGINE ERROR FILTERS — layers (A) and (B).
  //
  // These complement the runZonedGuarded layer above and also suppress the
  // error for the framework-routed path (A) and the engine-level path (B).
  //
  // WHY THREE LAYERS?
  //   runZonedGuarded catches errors that propagate out of the zone body
  //   synchronously, before the JS engine sees them.  FlutterError.onError
  //   and PlatformDispatcher.instance.onError handle the async/engine paths.
  //   All three together give complete coverage across Flutter's error
  //   reporting pipeline on both VM and Web targets.
  // ─────────────────────────────────────────────────────────────────────────

  // (A) Flutter framework handler
  final originalOnError = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    if (_isRenderTheaterError(details.exception.toString())) return;
    if (originalOnError != null) {
      originalOnError(details);
    } else {
      FlutterError.presentError(details);
    }
  };

  // (B) Raw Dart / engine-level handler — catches assertion failures that
  //     bypass the Flutter framework error pipeline entirely.
  final originalPlatformError = PlatformDispatcher.instance.onError;
  PlatformDispatcher.instance.onError = (error, stack) {
    if (_isRenderTheaterError(error.toString())) return true; // suppress
    if (originalPlatformError != null) {
      return originalPlatformError(error, stack);
    }
    return false; // let the default handler log it
  };

  // Read the saved theme mode synchronously before the first frame so the
  // ProviderScope override eliminates any light→dark flicker on startup.
  final prefs = SharedPreferencesAsync();
  final savedTheme = await prefs.getString(ThemeModeNotifier.prefsKey);
  final initialThemeMode = ThemeMode.values.firstWhere(
    (m) => m.name == savedTheme,
    orElse: () => ThemeMode.system,
  );

  // In debug mode: validate WCAG contrast ratios for both color schemes.
  // This catches any brand color changes that break accessibility.
  if (kDebugMode) {
    assert(
      ColorSchemeBuilder.validateContrast(
        ColorSchemeBuilder.buildLightColorScheme(),
      ),
      'Light color scheme fails WCAG AA contrast check — review brand colors.',
    );
    assert(
      ColorSchemeBuilder.validateContrast(
        ColorSchemeBuilder.buildDarkColorScheme(),
      ),
      'Dark color scheme fails WCAG AA contrast check — review brand colors.',
    );
  }

  runApp(
    ProviderScope(
      overrides: [
        themeModeProvider.overrideWith(
          () => ThemeModeNotifier(initialMode: initialThemeMode),
        ),
      ],
      child: const MyApp(),
    ),
  );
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

    return FocusTraversalGroup(
      // Use a safe policy that silently skips render objects that have not yet
      // been laid out.  This prevents the _RenderTheater "not laid out" assert
      // that Flutter Web fires during the very first focus-traversal pass.
      policy: SafeReadingOrderPolicy(),
      child: MaterialApp.router(
        // =========================================================================
        // APP METADATA
        // =========================================================================
        title: 'TileStories - Grande Panorama de Lisboa',
        debugShowCheckedModeBanner: false,

        // Root ScaffoldMessenger key — allows showing SnackBars above modal sheets.
        // See rootScaffoldMessengerKey declaration at the top of this file.
        scaffoldMessengerKey: rootScaffoldMessengerKey,

        // =========================================================================
        // ROUTING CONFIGURATION
        // =========================================================================
        routerConfig: _router,

        // =========================================================================
        // THEME CONFIGURATION
        // =========================================================================
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: themeMode,

        // =========================================================================
        // DEBUG TEST OVERLAY (above ALL layers including modal sheets)
        // =========================================================================
        // builder wraps the entire router widget tree. The Stack places
        // TestTasksFloating on top of EVERYTHING — including modal bottom sheets,
        // dialogs, and snackbars — because it is painted after the child.
        //
        // NOTE: The builder's `child` has a Navigator+Overlay inside it.
        // TestTasksFloating manages its own Overlay and Positioned internally
        // for draggable functionality and TextField text selection support.
        //
        // WHY a nested Navigator wrapping TestTasksFloating?
        //   The builder sits ABOVE the router's Navigator in the widget tree.
        //   Flutter's TextField / EditableText requires an Overlay ancestor for
        //   text-selection handles and cursor overlays.  When the notes field
        //   inside TestTasksFloating gets focus, _handleFocusChanged() calls
        //   _createSelectionOverlay() which walks up the tree looking for
        //   Overlay.of(context) — and fails because the builder is above the
        //   Router's Overlay.
        //
        //   Wrapping TestTasksFloating in its own Overlay widget gives it the
        //   Overlay ancestor the EditableText requires, while keeping the widget
        //   completely independent of the app's router.
        builder: kDebugMode
            ? (context, child) => Stack(
                children: [
                  child ?? const SizedBox.shrink(),
                  // Overlay provides the Overlay ancestor required by
                  // TextField's text-selection cursor/handle machinery.
                  Overlay(
                    initialEntries: [
                      OverlayEntry(builder: (_) => const TestTasksFloating()),
                    ],
                  ),
                ],
              )
            : null,
      ),
    );
  }
}
