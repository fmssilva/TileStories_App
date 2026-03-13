import 'package:flutter/material.dart';
import 'package:grande_panorama_ar/design/design_system.dart';

/// A small colored pill badge for displaying categorical or status labels.
///
/// Non-interactive — no tap handler, no [Semantics(button: true)].
/// The caller is responsible for adding [Semantics] context when needed
/// (e.g. wrapping in a `Semantics(label: 'Category: Power')` on the parent
/// row that groups the badge with the POI name).
///
/// ## Color is never the sole indicator
/// Always pair [color] with a supporting element (text or icon) per WCAG 1.4.1.
/// The caller provides the text via [label]; for status badges, pair with an
/// icon from [POIStatusBadge] (defined alongside [InfoBadge]).
///
/// ## Usage
/// ```dart
/// // Category badge (caller translates label)
/// InfoBadge(label: 'Poder', color: context.primary)
///
/// // Survival badge with icon (caller builds the row)
/// InfoBadge(label: 'Intacto', color: context.success)
/// ```
class InfoBadge extends StatelessWidget {
  const InfoBadge({
    required this.label,
    required this.color,
    this.textColor,
    this.leadingIcon,
    super.key,
  });

  /// The badge text. Already translated by the caller.
  final String label;

  /// Background color — must come from `context.*` tokens, never raw `Colors.*`.
  final Color color;

  /// Optional override for the badge text color.
  ///
  /// Defaults to `Colors.white` with a 0.92 opacity for legibility on
  /// saturated backgrounds. Override when [color] is light (e.g. for a
  /// light-themed success container).
  final Color? textColor;

  /// Optional leading icon rendered before the label text.
  ///
  /// Size: 14px — matches the `labelSmall` text height.
  ///
  /// Example: `Icons.check_circle_outline` for 'intact' survival status.
  final IconData? leadingIcon;

  @override
  Widget build(BuildContext context) {
    // Resolve text color: default to white-ish for contrast on saturated bg.
    final resolvedTextColor =
        textColor ?? const Color(0xFFFFFFFF).withValues(alpha: 0.92);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.sm,
        vertical: Spacing.xs / 2,
      ),
      constraints: const BoxConstraints(minHeight: 24.0),
      decoration: BoxDecoration(
        color: color,
        borderRadius: RadiusTokens.radiusSm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leadingIcon != null) ...[
            Icon(leadingIcon, size: 14.0, color: resolvedTextColor),
            const SizedBox(width: 4.0),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: resolvedTextColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
