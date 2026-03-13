import 'package:flutter/material.dart';

/// Gold Aura Decoration
///
/// Renders a radial glow circle at a given alignment within its parent.
/// Used in the LuxuryScaffold background stack to add atmospheric depth.
///
/// Implementation: DecoratedBox with RadialGradient (gold → transparent).
/// Does NOT use BackdropFilter — the aura is purely additive light,
/// not a blur. This avoids the GPU performance regression on iOS Impeller.
///
/// USAGE (via LuxuryScaffold — prefer that over direct use):
/// ```dart
/// GoldAura(size: 320, alignment: const Alignment(0.8, -0.8))
/// GoldAura(size: 200, alignment: const Alignment(-0.8, 0.6), opacity: 0.7)
/// ```
class GoldAura extends StatelessWidget {
  /// Diameter of the aura circle in logical pixels
  final double size;

  /// Alignment within the parent Stack
  final Alignment alignment;

  /// Overall opacity multiplier (0.0–1.0)
  final double opacity;

  /// Gold glow color. Typically pass `context.goldGlow`.
  final Color color;

  const GoldAura({
    super.key,
    required this.size,
    required this.color,
    this.alignment = Alignment.center,
    this.opacity = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Align(
        alignment: alignment,
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: SizedBox.square(
            dimension: size,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [color, Colors.transparent]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
