import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/widgets/panorama_ar_view.dart';
import 'package:grande_panorama_ar/domains/panorama/providers/panorama_providers.dart';

/// AR panorama experience page.
///
/// Thin shell around [PanoramaARView] that wires the Android / iOS back-gesture
/// to close any open POI overlay before navigating away.
///
/// ## Why PopScope here and not inside PanoramaARView?
/// [PopScope] must live at the page/route level — the framework resolves pop
/// from the route, not from a nested widget. [PanoramaARView] is a view widget
/// that may be embedded in other contexts; keeping pop logic at the page level
/// preserves separation of concerns.
///
/// ## Back-gesture priority stack
/// 1. [POIDetailSheet] open → close sheet (set displayMode = none)
/// 2. [POISummaryCard] open → close card  (set displayMode = none)
/// 3. Neither open → allow navigation back to home
///
/// A single `poiDisplayModeProvider != none` check covers both cases because
/// [PoiDisplayModeNotifier.close()] always sets state to [POIDisplayMode.none].
class PanoramaARPage extends ConsumerWidget {
  const PanoramaARPage({super.key});

  /// Route path for GoRouter.
  static const routeName = '/panorama';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasOverlayOpen =
        ref.watch(poiDisplayModeProvider) != POIDisplayMode.none;

    return PopScope(
      // Allow native back only when no POI overlay is open.
      canPop: !hasOverlayOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          // Back was intercepted — dismiss the overlay instead.
          ref.read(poiDisplayModeProvider.notifier).close();
        }
      },
      child: const PanoramaARView(),
    );
  }
}

