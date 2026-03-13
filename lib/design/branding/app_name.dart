import 'package:flutter/material.dart';

/// App Name Widget
///
/// Displays "TileStories" with "Tile" in the theme tertiary color (deep blue)
/// and "Stories" in the theme primary color (gold — the new primary brand identity).
///
/// Color role after Stone & Gold redesign:
///   "Tile"    → colorScheme.tertiary (deep blue — demoted role, historical authority)
///   "Stories" → colorScheme.primary  (gold — primary luxury identity)
///
/// Colors are resolved from the active Material 3 ColorScheme so that
/// AppName automatically adapts to light / dark mode without any extra
/// work at the call site.
///
/// When [onTap] is provided, hovering over the name scales it up slightly
/// and adds a colored glow shadow matching the brand colors, signaling
/// interactivity just like the navigation tabs.
///
/// USAGE:
/// ```dart
/// // Default style (headline medium)
/// const AppName()
///
/// // Custom style
/// AppName(
///   style: theme.textTheme.headlineLarge,
/// )
///
/// // With tap handler
/// AppName(
///   onTap: () {
///     ref.read(isNavigatingProvider.notifier).set(true);
///     context.go('/');
///   },
/// )
/// ```
class AppName extends StatefulWidget {
  /// Text style for the app name.
  /// If null, uses Theme.of(context).textTheme.headlineMedium.
  final TextStyle? style;

  /// Optional tap handler.
  final VoidCallback? onTap;

  /// Text alignment.
  final TextAlign textAlign;

  const AppName({
    super.key,
    this.style,
    this.onTap,
    this.textAlign = TextAlign.start,
  });

  @override
  State<AppName> createState() => _AppNameState();
}

class _AppNameState extends State<AppName> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    // Use a non-null base: fall back to headlineMedium, then const TextStyle.
    // This prevents baseStyle?.copyWith() from silently producing null and
    // dropping fontWeight / color when no style is passed by the caller.
    final baseStyle =
        widget.style ?? theme.textTheme.headlineMedium ?? const TextStyle();

    final richText = Text.rich(
      TextSpan(
        children: [
          // "Tile" in tertiary color (deep blue — historical authority)
          TextSpan(
            text: 'Tile',
            style: baseStyle.copyWith(
              color: colorScheme.tertiary,
              fontWeight: FontWeight.bold,
            ),
          ),
          // "Stories" in primary color (gold — luxury brand identity)
          TextSpan(
            text: 'Stories',
            style: baseStyle.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      textAlign: widget.textAlign,
    );

    if (widget.onTap != null) {
      return Semantics(
        button: true,
        label: 'TileStories — go to home',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(6),
            child: AnimatedScale(
              scale: _hovered ? 1.05 : 1.0,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                // No padding — keeps layout size stable; glow is visual only.
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  color: _hovered
                      ? colorScheme.primary.withValues(alpha: 0.07)
                      : Colors.transparent,
                  boxShadow: _hovered
                      ? [
                          BoxShadow(
                            color: colorScheme.primary.withValues(alpha: 0.22),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                          BoxShadow(
                            color: colorScheme.tertiary.withValues(alpha: 0.14),
                            blurRadius: 16,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : [],
                ),
                child: richText,
              ),
            ),
          ),
        ),
      );
    }

    return richText;
  }
}
