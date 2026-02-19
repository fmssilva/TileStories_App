import 'package:flutter/material.dart';
import '../design_system.dart';

/// App Name Widget
///
/// Displays "TileStories" with "Tile" in brand blue and "Stories" in brand gold.
/// Supports different text styles and optional tap handling.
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
///   onTap: () => context.go('/'),
/// )
/// ```
class AppName extends StatelessWidget {
  /// Text style for the app name
  /// If null, uses Theme.of(context).textTheme.headlineMedium
  final TextStyle? style;

  /// Optional tap handler
  final VoidCallback? onTap;

  /// Text alignment
  final TextAlign textAlign;

  const AppName({
    super.key,
    this.style,
    this.onTap,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseStyle = style ?? theme.textTheme.headlineMedium;

    final richText = Text.rich(
      TextSpan(
        children: [
          // "Tile" in brand blue
          TextSpan(
            text: 'Tile',
            style: baseStyle?.copyWith(
              color: BrandColors.deepBlue600,
              fontWeight: FontWeight.bold,
            ),
          ),
          // "Stories" in brand gold
          TextSpan(
            text: 'Stories',
            style: baseStyle?.copyWith(
              color: BrandColors.gold600,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      textAlign: textAlign,
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: richText,
      );
    }

    return richText;
  }
}
