import 'package:flutter/material.dart';

/// App Logo Widget
///
/// Displays the TileStories logo from assets.
/// Supports different sizes and optional tap handling.
///
/// USAGE:
/// ```dart
/// // Default size
/// const AppLogo()
///
/// // Custom size
/// AppLogo(size: 64)
///
/// // With tap handler
/// AppLogo(
///   size: 48,
///   onTap: () => context.go('/'),
/// )
/// ```
class AppLogo extends StatelessWidget {
  /// Logo size (width and height)
  final double size;

  /// Optional tap handler
  final VoidCallback? onTap;

  /// Optional semantic label for accessibility
  final String? semanticLabel;

  const AppLogo({
    super.key,
    this.size = 48.0,
    this.onTap,
    this.semanticLabel = 'TileStories Logo',
  });

  @override
  Widget build(BuildContext context) {
    final logo = Image.asset(
      'assets/branding/Logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      semanticLabel: semanticLabel,
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: logo,
      );
    }

    return logo;
  }
}
