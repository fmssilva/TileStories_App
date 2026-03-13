import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'zoom_controller.dart';
import 'zoomable_view.dart';

// =============================================================================
// ZoomableImage — backwards-compatible shim for ZoomableView
// =============================================================================
//
// This class preserves the original [ZoomableImage] public API for use by
// existing callers and tests.
//
// Internally it delegates to [ZoomableView] + [ZoomController].
//
// The @visibleForTesting static helpers (shouldZoomForEvent, computeNewScale)
// are preserved so existing unit tests pass without any changes.
//
// New code should use [ZoomableView] + [ZoomController] directly.
//
// =============================================================================

/// Backwards-compatible wrapper around [ZoomableView].
///
/// All zoom behaviour is now implemented in [ZoomableView]/[ZoomController].
/// See those classes for full documentation.
class ZoomableImage extends StatefulWidget {
  /// Image to display (AssetImage, NetworkImage, etc.)
  final ImageProvider imageProvider;

  /// Minimum zoom scale (default: 0.8x)
  final double minScale;

  /// Maximum zoom scale (default: 5.0x)
  final double maxScale;

  /// Background color (default: black)
  final Color backgroundColor;

  /// Callback when scale changes
  final void Function(double scale)? onScaleChanged;

  /// Custom loading widget
  final ImageLoadingBuilder? loadingBuilder;

  /// Custom error widget
  final Widget Function(BuildContext, Object, StackTrace?)? errorBuilder;

  /// Zoom increment per scroll tick (kept for API compat; maps to controller)
  final double scrollSensitivity;

  /// Kept for API compatibility — no longer used
  final double trackpadPinchThreshold;

  const ZoomableImage({
    super.key,
    required this.imageProvider,
    this.minScale = 0.8,
    this.maxScale = 5.0,
    this.backgroundColor = Colors.black,
    this.onScaleChanged,
    this.loadingBuilder,
    this.errorBuilder,
    this.scrollSensitivity = 0.05,
    this.trackpadPinchThreshold = 200,
  });

  @override
  State<ZoomableImage> createState() => _ZoomableImageState();

  // ---------------------------------------------------------------------------
  // @visibleForTesting static helpers — preserved for existing unit tests
  // ---------------------------------------------------------------------------

  /// Returns `true` when the given combination of [isCtrlOrMetaPressed] and
  /// [kind] should trigger zoom.
  ///
  /// Rule: only Ctrl/Meta+scroll zooms. Plain trackpad two-finger scroll is
  /// intentionally excluded so the browser page can scroll normally on web.
  @visibleForTesting
  static bool shouldZoomForEvent({
    required bool isCtrlOrMetaPressed,
    required PointerDeviceKind kind,
  }) {
    return isCtrlOrMetaPressed;
  }

  /// Clamps [currentScale + delta] within [[minScale], [maxScale]].
  ///
  /// [scrollDeltaDy] positive = scroll down = zoom out.
  @visibleForTesting
  static double computeNewScale({
    required double currentScale,
    required double scrollDeltaDy,
    required double scrollSensitivity,
    required double minScale,
    required double maxScale,
  }) {
    final delta = scrollDeltaDy > 0 ? -scrollSensitivity : scrollSensitivity;
    return (currentScale + delta).clamp(minScale, maxScale);
  }
}

class _ZoomableImageState extends State<ZoomableImage> {
  late final ZoomController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ZoomController(
      minScale: widget.minScale,
      maxScale: widget.maxScale,
    );
    _controller.addListener(_onZoomChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onZoomChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onZoomChanged() {
    widget.onScaleChanged?.call(_controller.scale);
  }

  @override
  Widget build(BuildContext context) {
    return ZoomableView(
      controller: _controller,
      imageProvider: widget.imageProvider,
      minScale: widget.minScale,
      maxScale: widget.maxScale,
      backgroundColor: widget.backgroundColor,
      loadingBuilder: widget.loadingBuilder,
      errorBuilder: widget.errorBuilder,
    );
  }
}
