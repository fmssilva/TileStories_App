import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

/// Pinch Zoom Wrapper - Transform-based zoom for full-page zoom
///
/// Provides two zoom mechanisms:
/// 1. Ctrl+Scroll: Scroll wheel zoom with Ctrl key
/// 2. Pinch gesture: Two-finger trackpad/touch pinch
///
/// Regular scroll (without Ctrl) is used for normal page scrolling.
///
/// Uses Transform.scale which preserves layout (doesn't reorganize like browser zoom)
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

  @override
  void initState() {
    super.initState();
  }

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
    // _TransformedPointerScaleEvent - Ctrl+Scroll or Pinch on Flutter Web
    // This is the only zoom mechanism we want to handle
    if (event.toString().contains('_TransformedPointerScaleEvent')) {
      try {
        // Attempt to access the scale property via dynamic
        final dynamic dynEvent = event;

        // Try different property names that might exist
        double? scaleValue;
        try {
          scaleValue = dynEvent.scale as double?;
        } catch (e) {
          // Try alternative property names
          try {
            scaleValue = dynEvent.scaleFactor as double?;
          } catch (e2) {
            // Scale property not accessible, silently continue
          }
        }

        if (scaleValue != null && scaleValue != 1.0) {
          setState(() {
            // Calculate zoom change from scale
            double delta = (scaleValue! - 1.0) * 0.5;
            double previousScale = _scale; // Store current scale before update
            double newScale =
                (_scale + delta).clamp(widget.minScale, widget.maxScale);
            _scale = _applySnapToDefault(newScale, previousScale);
          });
        }
      } catch (e) {
        // Silently handle errors accessing private event properties
      }
    }

    // Note: Regular PointerScrollEvent is intentionally NOT handled
    // This allows normal page scrolling without Ctrl key
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerSignal: _handlePointerSignal,
      child: Transform.scale(
        scale: _scale,
        alignment: Alignment.center,
        child: widget.child,
      ),
    );
  }
}
