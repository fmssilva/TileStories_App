import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';
import '../tokens/animation_tokens.dart';

/// Slow Float Animation
///
/// Gently bobs a child widget up and down with a 4-second looping cycle.
/// Used for hero icon elements on detail/story screens to add organic life.
///
/// The float is a pure Transform (no layout change) — safe to use inside
/// any flex or scroll layout.
///
/// USAGE:
/// ```dart
/// SlowFloat(child: Icon(Icons.camera_alt, size: 64))
/// ```
///
/// ACCESSIBILITY: Respects `MediaQuery.disableAnimations`. When enabled,
/// the child renders at rest position without any movement.
class SlowFloat extends StatefulWidget {
  /// The widget to float
  final Widget child;

  /// Maximum vertical translation in logical pixels (default 8px)
  final double amplitude;

  /// Whether to apply a slight rotation (±2°) in addition to translation
  final bool withRotation;

  const SlowFloat({
    super.key,
    required this.child,
    this.amplitude = 8.0,
    this.withRotation = false,
  });

  @override
  State<SlowFloat> createState() => _SlowFloatState();
}

class _SlowFloatState extends State<SlowFloat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: AnimationTokens.float);

    if (WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations) {
      _ctrl.value = 0.0;
    } else {
      _ctrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return widget.child;
    }

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_ctrl.value);
        final dy = lerpDouble(0.0, -widget.amplitude, t) ?? 0.0;

        Widget result = Transform.translate(
          offset: Offset(0, dy),
          child: child,
        );

        if (widget.withRotation) {
          // Maximum ±2° (0.035 radians)
          final angle = lerpDouble(-0.035, 0.035, t) ?? 0.0;
          result = Transform.rotate(angle: angle, child: result);
        }

        return result;
      },
      child: widget.child,
    );
  }
}
