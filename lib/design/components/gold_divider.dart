import 'package:flutter/material.dart';
import '../theme/theme_extensions.dart';

/// Gold Divider
///
/// A 1px horizontal rule with a gold gradient (transparent → gold@30% → transparent).
/// Replaces standard `Divider()` in luxury screens for an editorial feel.
///
/// USAGE:
/// ```dart
/// GoldDivider()
/// GoldDivider(height: 24) // include vertical spacing
/// ```
class GoldDivider extends StatelessWidget {
  /// Total height including surrounding vertical space
  final double height;

  const GoldDivider({super.key, this.height = 16.0});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Center(
        child: Container(
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                context.gold.withValues(alpha: 0.30),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
