import 'package:flutter/material.dart';
import '../tokens/animation_tokens.dart';
import '../theme/theme_extensions.dart';

/// Gold Progress Bar
///
/// Animated progress bar that fills from 0 to [value] on mount.
/// Uses a gold gradient fill on a subtle neutral track.
///
/// USAGE:
/// ```dart
/// GoldProgressBar(value: 0.73) // 73% progress
/// GoldProgressBar(value: 0.5, delay: AnimationTokens.r2)
/// ```
class GoldProgressBar extends StatefulWidget {
  /// Target fill amount (0.0–1.0)
  final double value;

  /// Delay before the fill animation starts
  final Duration delay;

  const GoldProgressBar({
    super.key,
    required this.value,
    this.delay = const Duration(milliseconds: 600),
  });

  @override
  State<GoldProgressBar> createState() => _GoldProgressBarState();
}

class _GoldProgressBarState extends State<GoldProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fill;

  @override
  void initState() {
    super.initState();

    _ctrl = AnimationController(vsync: this, duration: AnimationTokens.bar);
    _fill = CurvedAnimation(parent: _ctrl, curve: AnimationTokens.luxurySpring);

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
    final isDark = context.isDarkMode;
    final gold = context.gold;
    final targetValue = widget.value.clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;

        return Stack(
          children: [
            // Track
            Container(
              height: 3,
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.black.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Animated fill
            AnimatedBuilder(
              animation: _fill,
              builder: (context, _) {
                final fillWidth = totalWidth * _fill.value * targetValue;
                return Container(
                  height: 3,
                  width: fillWidth.clamp(0.0, totalWidth),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [gold, gold.withValues(alpha: 0.4)],
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
