import 'package:flutter/material.dart';

/// Max Width Box - Atomic Layout Component
///
/// Constrains child width to maximum value. Does NOT center or add padding.
/// Compose with CenteredContent and ResponsivePadding for full layout control.
///
/// Example:
/// ```dart
/// MaxWidthBox(
///   maxWidth: 1200,
///   child: MyContent(),
/// )
/// ```
class MaxWidthBox extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const MaxWidthBox({
    super.key,
    required this.child,
    required this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    );
  }
}
