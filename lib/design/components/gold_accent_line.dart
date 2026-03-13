import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';
import '../tokens/animation_tokens.dart';
import '../theme/theme_extensions.dart';

/// Gold Accent Line
///
/// A 2px horizontal decorative rule that animates its width from 0 → [targetWidth]
/// on mount. Used directly below page headings to add editorial structure.
///
/// USAGE:
/// ```dart
/// Column(children: [
///   Text('Recent Discoveries', style: context.titleLarge),
///   const SizedBox(height: 4),
///   const GoldAccentLine(),       // default 56px
///   GoldAccentLine(targetWidth: 80),
/// ])
/// ```
class GoldAccentLine extends StatefulWidget {
  /// Final width after animation (logical pixels)
  final double targetWidth;

  /// Delay before expansion starts
  final Duration delay;

  const GoldAccentLine({
    super.key,
    this.targetWidth = 56.0,
    this.delay = const Duration(milliseconds: 300),
  });

  @override
  State<GoldAccentLine> createState() => _GoldAccentLineState();
}

class _GoldAccentLineState extends State<GoldAccentLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();

    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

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
    final gold = context.gold;

    return AnimatedBuilder(
      animation: CurvedAnimation(
        parent: _ctrl,
        curve: AnimationTokens.luxurySpring,
      ),
      builder: (context, _) {
        final t = CurvedAnimation(
          parent: _ctrl,
          curve: AnimationTokens.luxurySpring,
        ).value;
        final width = lerpDouble(0.0, widget.targetWidth, t) ?? 0.0;

        return SizedBox(
          height: 2,
          width: width,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [gold, gold.withValues(alpha: 0.2)],
              ),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        );
      },
    );
  }
}
