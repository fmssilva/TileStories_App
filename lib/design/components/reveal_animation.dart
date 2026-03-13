import 'package:flutter/material.dart';
import '../tokens/animation_tokens.dart';

/// Reveal Animation
///
/// Entrance animation for content sections. Combines a fade-in with a
/// subtle upward slide, using the LuxurySpring curve for a silky, organic feel.
///
/// Use staggered delays (`AnimationTokens.r1`–`r5`) to create choreographed
/// content reveals across a page.
///
/// USAGE:
/// ```dart
/// RevealAnimation(
///   delay: AnimationTokens.r1,
///   child: HeaderRow(),
/// )
/// RevealAnimation(
///   delay: AnimationTokens.r2,
///   child: HeroCard(),
/// )
/// ```
///
/// ACCESSIBILITY: Respects `MediaQuery.disableAnimations`. When enabled,
/// the child is rendered immediately without animation.
class RevealAnimation extends StatefulWidget {
  /// The widget to animate
  final Widget child;

  /// Delay before the animation starts
  final Duration delay;

  /// Total duration of the reveal animation
  final Duration duration;

  const RevealAnimation({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = AnimationTokens.reveal,
  });

  @override
  State<RevealAnimation> createState() => _RevealAnimationState();
}

class _RevealAnimationState extends State<RevealAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<double> _slideY;

  @override
  void initState() {
    super.initState();

    _ctrl = AnimationController(vsync: this, duration: widget.duration);

    final curved = CurvedAnimation(
      parent: _ctrl,
      curve: AnimationTokens.luxurySpring,
    );

    _fade = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
    // Slide expressed in logical pixels via Transform.translate — avoids
    // the !semantics.parentDataDirty assertion that SlideTransition triggers
    // when the child contains scrollable / sliver widgets.
    _slideY = Tween<double>(begin: 18.0, end: 0.0).animate(curved);

    // Skip animation if system accessibility setting requests it
    if (WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations) {
      _ctrl.value = 1.0;
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _ctrl.forward();
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Also check MediaQuery at build time (covers test overrides)
    if (MediaQuery.of(context).disableAnimations) {
      return widget.child;
    }

    // FadeTransition (RenderAnimatedOpacity) is semantics-safe — it only calls
    // markNeedsPaint, not markNeedsLayout, so it never dirties parent data.
    // The slide uses Transform.translate (pixel-based) which is also layout-safe.
    return FadeTransition(
      opacity: _fade,
      child: AnimatedBuilder(
        animation: _slideY,
        builder: (context, child) =>
            Transform.translate(offset: Offset(0, _slideY.value), child: child),
        child: widget.child,
      ),
    );
  }
}
