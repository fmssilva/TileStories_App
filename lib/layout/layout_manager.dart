import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'layout_slots.dart';
import 'platform_info.dart';
import 'widgets/back_to_top_button.dart';
import '../navigation/histConfig/history_provider.dart';
import 'scrollController/scroll_registry.dart';
import 'scrollController/scroll_registry_provider.dart';

/// Main layout orchestrator that renders a page based on [LayoutSlots] configuration.
///
/// RESPONSIBILITY:
/// 1. Set system UI mode and orientation
/// 2. Build the body with optional scroll, safe area, and loading overlay
/// 3. Handle FAB positioning (corner vs. side in landscape app mode)
/// 4. Wrap everything in a Scaffold with the configured header/footer
/// 5. Manage the [ScrollRegistry] lifecycle for scroll position restoration
///
/// BODY PIPELINE ORDER (innermost → outermost):
///   body → SingleChildScrollView (if scrollable) → SafeArea (if safeArea)
///        → loading Stack (if isLoading) → FAB Stack (if landscape app)
///        → back-to-top Stack (if showBackToTop) → ScrollRegistryProvider → Scaffold
///
/// SCROLL RESTORATION:
/// - [initState]: creates [ScrollRegistry] with saved positions from history
/// - Widgets below use [ScrollRegistryProvider.of(context).controller(id)]
/// - [dispose]: saves all cached positions back to history, then disposes registry
///
class LayoutManager extends ConsumerStatefulWidget {
  final LayoutSlots slots;

  // Constructor
  const LayoutManager({super.key, required this.slots});

  @override
  ConsumerState<LayoutManager> createState() => _LayoutManagerState();
}

class _LayoutManagerState extends ConsumerState<LayoutManager> {
  // ─────────────────────────────────────────────────────────────────────────
  // Scroll registry — created in initState once ref is available
  // ─────────────────────────────────────────────────────────────────────────
  late final ScrollRegistry _registry;

  // Captured in initState so dispose() can use them without ref.
  // ref is unsafe after the widget is unmounted / the ProviderContainer is disposed.
  late final NavHistoryNotifier _historyNotifier;

  // The history index at which THIS page was loaded.
  // By the time dispose() runs, currentIndex has already moved to the next page.
  // We must save scroll positions to THIS index (the page being left), not to currentIndex.
  // Starts at -1 and is set in the first postFrameCallback after redirect fires.
  int _myHistoryIndex = -1;

  /// ID used by LayoutManager's own main-page scroll controller
  static const String _pageScrollId = 'page';

  @override
  void initState() {
    super.initState();
    _historyNotifier = ref.read(navHistoryProvider.notifier);

    // Create the registry with no saved positions initially.
    // We cannot read history here: the redirect's push/undoRedo is deferred to
    // addPostFrameCallback, so history is not yet updated when initState runs.
    _registry = ScrollRegistry(savedPositions: const {});

    // After the first frame: the redirect's postFrameCallback has fired,
    // history is updated. Now capture our index and restore scroll positions.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _myHistoryIndex = ref.read(navHistoryProvider).currentIndex;
      final savedPositions = _historyNotifier.getScrollPositions() ?? {};
      debugPrint(
        '📜 LayoutManager init: index=$_myHistoryIndex savedPositions=$savedPositions',
      );
      if (savedPositions.isNotEmpty) {
        _registry.restorePositions(savedPositions);
      }
    });
  }

  @override
  void dispose() {
    // Save cached scroll positions to THIS page's history entry (not currentIndex,
    // which has already moved to the new page by the time dispose() runs).
    //
    // We call saveScrollPositionsAt directly (no addPostFrameCallback) because
    // using addPostFrameCallback would defer the save to the next handleDrawFrame.
    // In widget tests, that fires during the next test's pumpWidget warmup frame,
    // creating a Riverpod ProviderScheduler fake timer that outlives the test.
    //
    // In production, dispose() fires during finalizeTree which runs OUTSIDE of
    // buildScope, so Riverpod's _debugCanModifyProviders does not trigger.
    //
    // In tests with page transitions, the Riverpod ref may be simultaneously
    // disposed (UnmountedRefException). We guard with try-catch and silently skip
    // saving: the scroll data is lost for this specific edge case only.
    final positions = _registry.cachedPositions;
    final indexToSave = _myHistoryIndex;
    debugPrint(
      '📜 LayoutManager dispose: saving scroll to index=$indexToSave positions=$positions',
    );
    try {
      _historyNotifier.saveScrollPositionsAt(indexToSave, positions);
    } catch (_) {
      // Ref was disposed before we could save. This only happens during test
      // widget-tree teardown when the container is disposed simultaneously.
      // In production this path is not taken.
    }

    // Dispose all ScrollControllers in the registry (safe to do immediately)
    _registry.dispose();

    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Back-to-top helper
  // ─────────────────────────────────────────────────────────────────────────

  void _scrollToTop() {
    _registry
        .controller(_pageScrollId)
        .animateTo(
          0,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
        );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Build
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final slots = widget.slots;

    // STEP 1: Configure system UI mode (normal, immersive, etc.)
    if (slots.systemUiMode != null) {
      SystemChrome.setEnabledSystemUIMode(slots.systemUiMode!);
    }

    // STEP 2: Lock screen orientation if requested
    if (slots.lockedOrientation != null) {
      SystemChrome.setPreferredOrientations([slots.lockedOrientation!]);
    } else {
      SystemChrome.setPreferredOrientations([]);
    }

    // STEP 3: Build the body with progressive wrapping
    Widget bodyWidget = slots.body;

    //Add the controller of the LayoutManager to the main-page
    if (slots.scrollable) {
      bodyWidget = SingleChildScrollView(
        controller: _registry.controller(_pageScrollId),
        child: bodyWidget,
      );
    }

    // Respect device safe areas (notch, system bars)
    if (slots.safeArea) {
      bodyWidget = SafeArea(child: bodyWidget);
    }

    // Show loading overlay on top of content
    if (slots.isLoading) {
      bodyWidget = Stack(
        children: [
          bodyWidget,
          const Positioned.fill(
            child: ColoredBox(
              color: Color(0x88000000),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
        ],
      );
    }

    // STEP 4: Handle FAB — in landscape app mode move it to the side
    // (corner FABs get hidden behind content in landscape native apps)
    Widget? scaffoldFab = slots.fab;
    final bool isLandscapeApp =
        PlatformInfo.isLandscape(context) && PlatformInfo.isApp(context);

    if (isLandscapeApp && slots.fab != null) {
      bodyWidget = Stack(
        children: [
          Positioned.fill(child: bodyWidget),
          Positioned(
            right: 16,
            top: 0,
            bottom: 0,
            child: Center(child: slots.fab!),
          ),
        ],
      );
      scaffoldFab = null; // FAB is now inside the body Stack
    }

    // STEP 5: Add back-to-top button overlay
    if (slots.showBackToTop && slots.scrollable) {
      bodyWidget = Stack(
        children: [
          Positioned.fill(child: bodyWidget),
          Positioned(
            bottom: 80,
            right: 16,
            child: BackToTopButton(onPressed: _scrollToTop),
          ),
        ],
      );
    }

    // STEP 6: Provide the ScrollRegistry to all descendant widgets
    bodyWidget = ScrollRegistryProvider(registry: _registry, child: bodyWidget);

    // STEP 7: Assemble the Scaffold
    return Scaffold(
      appBar: slots.header,
      body: bodyWidget,
      floatingActionButton: scaffoldFab,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      backgroundColor: slots.backgroundColor,
      resizeToAvoidBottomInset: slots.resizeForKeyboard,
      bottomNavigationBar: slots.footer,
    );
  }
}
