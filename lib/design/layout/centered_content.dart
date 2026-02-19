import 'package:flutter/material.dart';

/// Centered Content - Atomic Layout Component
///
/// Centers child horizontally. Does NOT constrain width or add padding.
/// Compose with MaxWidthBox and ResponsivePadding for full layout control.
///
/// Example:
/// ```dart
/// CenteredContent(
///   child: MyContent(),
/// )
///
/// // Or with custom alignment
/// CenteredContent(
///   alignment: Alignment.topLeft,
///   child: MyContent(),
/// )
/// ```
class CenteredContent extends StatelessWidget {
  final Widget child;
  final Alignment alignment;

  const CenteredContent({
    super.key,
    required this.child,
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: child,
    );
  }
}
