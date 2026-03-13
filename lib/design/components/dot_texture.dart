import 'package:flutter/material.dart';

/// Dot Texture Overlay
///
/// Renders a subtle grid of tiny circles as a background texture.
/// Adds tactile depth without visual noise — inspired by Portuguese tile
/// grid patterns and high-end print design.
///
/// USAGE:
/// ```dart
/// Stack([
///   // ... other content
///   DotTexture(color: context.dotTextureTint),
/// ])
/// ```
///
/// PERFORMANCE: Uses CustomPainter with shouldRepaint = false.
/// The texture is purely decorative — IgnorePointer ensures it never
/// interferes with gestures.
class DotTexture extends StatelessWidget {
  /// Dot color. Typically use `context.dotTextureTint` which is already
  /// pre-calculated at the correct opacity for the current theme.
  final Color color;

  const DotTexture({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _DotTexturePainter(color: color),
        // Fill the entire parent area
        child: const SizedBox.expand(),
      ),
    );
  }
}

/// CustomPainter that draws the dot grid texture.
class _DotTexturePainter extends CustomPainter {
  final Color color;

  const _DotTexturePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 18.0;
    const dotRadius = 0.8;

    final paint = Paint()..color = color;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), dotRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotTexturePainter oldDelegate) {
    // Static texture — repaint only if color changes
    return oldDelegate.color != color;
  }
}
