import 'package:flutter/material.dart';
import 'package:grande_panorama_ar/design/design_system.dart';

/// An interactive card with a press-to-scale animation.
///
/// Wraps [child] in a [Material] + [InkWell] stack and plays a subtle
/// 1.0 → 0.97 scale-down on pointer-down, reversing on pointer-up / cancel.
///
/// ## Design decisions
/// - Scale target: **0.97** — perceptible but not jarring
/// - Duration: [AnimationTokens.fast] (100ms) for snappy feel
/// - Elevation: defaults to [ElevationTokens.card] (1dp)
/// - Shape: [RadiusTokens.cardRadius] (12px, matches design system cards)
/// - [Semantics]: wraps with `button: true` when [onTap] is non-null
///
/// ## Usage
/// ```dart
/// TappableCard(
///   onTap: () => context.push('/details'),
///   semanticLabel: 'Open POI details',
///   child: Padding(
///     padding: const EdgeInsets.all(Spacing.lg),
///     child: Text('Sé de Lisboa'),
///   ),
/// )
/// ```
class TappableCard extends StatefulWidget {
  const TappableCard({
    required this.child,
    this.onTap,
    this.elevation,
    this.semanticLabel,
    super.key,
  });

  /// Content rendered inside the card.
  final Widget child;

  /// Called when the card is tapped. Pass `null` to disable interaction.
  final VoidCallback? onTap;

  /// Resting elevation; defaults to [ElevationTokens.card] (1dp).
  final double? elevation;

  /// Accessibility label read by screen readers.
  /// If omitted, screen readers fall back to the text content of [child].
  final String? semanticLabel;

  @override
  State<TappableCard> createState() => _TappableCardState();
}

class _TappableCardState extends State<TappableCard>
    with SingleTickerProviderStateMixin {
  static const double _pressedScale = 0.97;
  static const double _restingScale = 1.0;

  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AnimationTokens.fast,
    );
    _scale = Tween<double>(
      begin: _restingScale,
      end: _pressedScale,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    if (widget.onTap != null) _controller.forward();
  }

  void _onTapUp(TapUpDetails _) {
    if (widget.onTap != null) _controller.reverse();
  }

  void _onTapCancel() {
    if (widget.onTap != null) _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveElevation = widget.elevation ?? ElevationTokens.card;

    return ScaleTransition(
      scale: _scale,
      child: Semantics(
        button: widget.onTap != null,
        label: widget.semanticLabel,
        child: Material(
          elevation: effectiveElevation,
          borderRadius: RadiusTokens.cardRadius,
          clipBehavior: Clip.antiAlias,
          color: context.surface,
          child: InkWell(
            onTap: widget.onTap,
            onTapDown: _onTapDown,
            onTapUp: _onTapUp,
            onTapCancel: _onTapCancel,
            borderRadius: RadiusTokens.cardRadius,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
