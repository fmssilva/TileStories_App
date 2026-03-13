import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';
import '../tokens/primitives/brand_colors.dart';
import '../theme/theme_extensions.dart';

/// Gold Shimmer Text
///
/// Wraps a child widget (typically a Text or RichText with Fraunces italic)
/// in a ShaderMask that creates a continuously animated gold shimmer effect.
///
/// The shimmer sweeps across the text left-to-right over 3 seconds.
///
/// ⚠️  USAGE CONSTRAINT: Use sparingly — only for the one emotionally charged
/// italic word in a hero heading (e.g. "History", "Galleon"). Never on body text.
///
/// USAGE:
/// ```dart
/// GoldShimmerText(
///   child: Text(
///     'History',
///     style: context.frauncesItalic.copyWith(fontSize: 28),
///   ),
/// )
/// ```
class GoldShimmerText extends StatefulWidget {
  /// The widget to apply the shimmer to (typically a Text)
  final Widget child;

  const GoldShimmerText({super.key, required this.child});

  @override
  State<GoldShimmerText> createState() => _GoldShimmerTextState();
}

class _GoldShimmerTextState extends State<GoldShimmerText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    if (WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations) {
      _ctrl.value = 0.0;
    } else {
      _ctrl.repeat();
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
      // Static gold color when animations are disabled
      return DefaultTextStyle.merge(
        style: TextStyle(color: context.gold),
        child: widget.child,
      );
    }

    final isDark = context.isDarkMode;
    final gold = context.gold;

    // Dark palette: vivid amber shimmer
    // Light palette: warm amber-to-deep-amber shimmer
    final List<Color> colors = isDark
        ? [gold, const Color(0xFFFCD34D), gold, gold] // amber-300 highlight
        : [
            GoldColors.gold700, // #B45309
            gold,
            GoldColors.gold700, // #B45309
            GoldColors.gold600, // #D97706
          ];

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final t = _ctrl.value;
        final shader = LinearGradient(
          begin: Alignment(lerpDouble(-2.0, 2.0, t) ?? 0.0, 0),
          end: Alignment(lerpDouble(-1.0, 3.0, t) ?? 1.0, 0),
          colors: colors,
          stops: const [0.0, 0.4, 0.6, 1.0],
        ).createShader(const Rect.fromLTWH(0, 0, 200, 50));

        return ShaderMask(
          shaderCallback: (_) => shader,
          blendMode: BlendMode.srcIn,
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
