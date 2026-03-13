import 'package:flutter/material.dart';
import '../tokens/radius_tokens.dart';
import '../theme/theme_extensions.dart';

/// Filter Pill
///
/// Compact rounded toggle pill for category / filter selection.
/// Adapts to dark and light themes with gold active state.
///
/// DARK inactive:   transparent bg, gold border @12%, muted label
/// DARK active:     gold@12% bg, gold border @30%, gold label
/// LIGHT inactive:  white bg, ink border @10%, muted label
/// LIGHT active:    gold500 bg (#F59E0B), gold border, white label weight 700
///
/// USAGE:
/// ```dart
/// FilterPill(label: 'Azulejos', isActive: _selectedFilter == 0, onTap: () { ... })
/// ```
class FilterPill extends StatelessWidget {
  /// Display label for the pill
  final String label;

  /// Whether this pill is currently selected
  final bool isActive;

  /// Tap callback
  final VoidCallback? onTap;

  const FilterPill({
    super.key,
    required this.label,
    required this.isActive,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final gold = context.gold;

    // ── Colors per state ─────────────────────────────────────────────────
    final Color bgColor;
    final Color borderColor;
    final Color labelColor;
    final FontWeight labelWeight;

    if (isDark) {
      bgColor = isActive ? gold.withValues(alpha: 0.12) : Colors.transparent;
      borderColor = isActive
          ? gold.withValues(alpha: 0.30)
          : gold.withValues(alpha: 0.12);
      labelColor = isActive ? gold : context.muted;
      labelWeight = isActive ? FontWeight.w600 : FontWeight.w500;
    } else {
      bgColor = isActive ? gold : Colors.white;
      borderColor = isActive ? gold : context.parchment.withValues(alpha: 0.10);
      labelColor = isActive ? Colors.white : context.muted;
      labelWeight = isActive ? FontWeight.w700 : FontWeight.w500;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.ease,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: RadiusTokens.radiusFull,
        border: Border.all(color: borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: RadiusTokens.radiusFull,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          child: Text(
            label,
            style: context.labelMedium.copyWith(
              fontSize: 12,
              color: labelColor,
              fontWeight: labelWeight,
            ),
          ),
        ),
      ),
    );
  }
}
