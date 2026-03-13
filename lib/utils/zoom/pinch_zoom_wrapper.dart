import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import '../../design/tokens/animation_tokens.dart';

/// Pinch Zoom Wrapper - Transform-based zoom for full-page zoom
///
/// Provides two zoom mechanisms:
/// 1. Ctrl+Scroll: Scroll wheel zoom with Ctrl key
/// 2. Pinch gesture: Two-finger trackpad/touch pinch
///
/// Regular scroll (without Ctrl) is used for normal page scrolling.
///
/// Uses [AnimatedScale] so scale transitions feel smooth instead of instant.
///
/// **Integration note:** This widget is available to wrap full-page content
/// when app-level zoom is desired (e.g. wrapping the Scaffold body for a
/// "browser-style" zoom). It is currently not applied in `main_layout.dart`
/// because the panorama page has its own per-image zoom via [ZoomableImage].
/// Add it back if you want simultaneous page-level + image-level zoom.
///
/// Usage:
/// ```dart
/// PinchZoomWrapper(
///   child: Scaffold(...),
/// )
/// ```
class PinchZoomWrapper extends StatefulWidget {
  final Widget child;
  final double minScale;
  final double maxScale;
  final double snapThreshold;

  const PinchZoomWrapper({
    super.key,
    required this.child,
    this.minScale = 0.3,
    this.maxScale = 3.0,
    this.snapThreshold = 0.1, // 10% threshold for snapping
  });

  @override
  State<PinchZoomWrapper> createState() => _PinchZoomWrapperState();
}

class _PinchZoomWrapperState extends State<PinchZoomWrapper> {
  double _scale = 1.0;

  /// Snap to 1.0 only when moving TOWARDS it, never when moving AWAY
  double _applySnapToDefault(double newScale, double previousScale) {
    // Calculate direction: are we moving towards or away from 1.0?
    final distanceBefore = (previousScale - 1.0).abs();
    final distanceAfter = (newScale - 1.0).abs();
    final movingTowards1 = distanceAfter < distanceBefore;

    // If we're moving away from 1.0, never snap
    if (!movingTowards1) {
      return newScale;
    }

    // If we're moving towards 1.0 AND we're very close, snap to it
    if (distanceAfter < widget.snapThreshold) {
      return 1.0;
    }

    return newScale;
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    // PointerScaleEvent is the public Flutter API for Ctrl+Scroll / pinch-to-zoom
    // events on web (replaces the old private _TransformedPointerScaleEvent).
    if (event is PointerScaleEvent) {
      final scaleValue = event.scale;
      if (scaleValue != 1.0) {
        setState(() {
          // Calculate zoom change from scale factor
          final double delta = (scaleValue - 1.0) * 0.5;
          final double previousScale = _scale;
          final double newScale = (_scale + delta).clamp(
            widget.minScale,
            widget.maxScale,
          );
          _scale = _applySnapToDefault(newScale, previousScale);
        });
      }
      return;
    }

    // Note: Regular PointerScrollEvent is intentionally NOT handled here.
    // This allows normal page scrolling without Ctrl key.
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerSignal: _handlePointerSignal,
      child: AnimatedScale(
        scale: _scale,
        duration: AnimationTokens.medium,
        curve: AnimationTokens.easeOut,
        alignment: Alignment.center,
        child: widget.child,
      ),
    );
  }
}
