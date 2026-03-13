import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../tokens/radius_tokens.dart';
import '../theme/theme_extensions.dart';

/// Pill Button
///
/// Frosted-glass style action button used in full-screen overlays
/// (e.g. AR camera view back button, save action).
///
/// Uses BackdropFilter blur ONLY because this is a **static overlay** —
/// not an animated widget or route transition. Blur here is acceptable.
///
/// USAGE:
/// ```dart
/// PillButton(label: '← Back', onTap: () => context.pop())
/// PillButton(label: '🔖', onTap: () { /* save */ })
/// ```
class PillButton extends StatelessWidget {
  /// Display label or icon text
  final String label;

  /// Tap handler
  final VoidCallback? onTap;

  const PillButton({super.key, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final parchment = context.parchment;

    return ClipRRect(
      borderRadius: RadiusTokens.pillButtonRadius,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0x990E0C08) // rgba(14,12,8,0.6)
                  : const Color(0x26FDFAF4), // ivory@0.15
              border: Border.all(
                color: parchment.withValues(alpha: isDark ? 0.10 : 0.20),
              ),
              borderRadius: RadiusTokens.pillButtonRadius,
            ),
            child: Text(
              label,
              style: context.bodySmall.copyWith(
                color: parchment.withValues(alpha: 0.7),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
