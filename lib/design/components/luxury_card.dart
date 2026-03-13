import 'package:flutter/material.dart';
import '../tokens/animation_tokens.dart';
import '../tokens/radius_tokens.dart';
import '../theme/theme_extensions.dart';

/// Luxury Card
///
/// Base card widget for the Stone & Gold design language.
/// Adapts automatically to light and dark themes.
///
/// Dark mode:  translucent white surface with gold border.
///             Hover: background brightens, border strengthens.
/// Light mode: pure white surface with shadow and gold border.
///             Hover: shadow deepens, slight lift (-2px translateY), border strengthens.
///
/// On press: scales down to 0.98 to communicate physical press feedback.
///
/// USAGE:
/// ```dart
/// LuxuryCard(
///   child: Padding(
///     padding: Spacing.insetsCard,
///     child: ContentRow(),
///   ),
/// )
/// ```
///
/// For non-interactive cards (display only), set [onTap] to null.
class LuxuryCard extends StatefulWidget {
  /// Card content
  final Widget child;

  /// Optional tap handler. If null, press feedback is disabled.
  final VoidCallback? onTap;

  /// Optional border radius override (defaults to RadiusTokens.cardRadius)
  final BorderRadius? borderRadius;

  const LuxuryCard({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius,
  });

  @override
  State<LuxuryCard> createState() => _LuxuryCardState();
}

class _LuxuryCardState extends State<LuxuryCard>
    with SingleTickerProviderStateMixin {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final gold = context.gold;
    final radius = widget.borderRadius ?? RadiusTokens.cardRadius;

    // ── Build decoration based on state ──────────────────────────────────
    BoxDecoration buildDecoration({
      required bool hovered,
      required bool pressed,
    }) {
      if (isDark) {
        return BoxDecoration(
          borderRadius: radius,
          color: Colors.white.withValues(alpha: hovered ? 0.05 : 0.025),
          border: Border.all(
            color: gold.withValues(alpha: hovered ? 0.20 : 0.10),
          ),
        );
      } else {
        return BoxDecoration(
          borderRadius: radius,
          color: Colors.white,
          border: Border.all(
            color: gold.withValues(alpha: hovered ? 0.22 : 0.12),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(
                0xFF1C1409,
              ).withValues(alpha: hovered ? 0.10 : 0.06),
              blurRadius: hovered ? 14 : 8,
              offset: const Offset(0, 2),
            ),
            BoxShadow(
              color: const Color(
                0xFF1C1409,
              ).withValues(alpha: hovered ? 0.05 : 0.03),
              blurRadius: hovered ? 4 : 2,
              offset: const Offset(0, 1),
            ),
          ],
        );
      }
    }

    Widget card = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: AnimationTokens.easeOut,
      decoration: buildDecoration(hovered: _hovered, pressed: _pressed),
      transform: !isDark && _hovered
          ? Matrix4.translationValues(0, -2, 0)
          : Matrix4.identity(),
      child: ClipRRect(borderRadius: radius, child: widget.child),
    );

    if (widget.onTap != null) {
      card = AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: AnimationTokens.easeOut,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() {
            _hovered = false;
            _pressed = false;
          }),
          child: GestureDetector(
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            onTap: widget.onTap,
            child: card,
          ),
        ),
      );
    }

    return card;
  }
}
