import 'package:flutter/material.dart';
import '../tokens/layout_tokens.dart';

/// Max Width Box - Atomic Layout Component
///
/// Constrains child width to maximum value. Does NOT center or add padding.
/// Compose with CenteredContent and ResponsivePadding for full layout control.
///
/// The default [maxWidth] is [LayoutTokens.maxContentWidth] (1200 px), which
/// suits most content pages. Override for forms, reading views, or hero areas.
///
/// Example:
/// ```dart
/// MaxWidthBox(
///   child: MyContent(), // capped at 1200 px by default
/// )
///
/// MaxWidthBox(
///   maxWidth: LayoutTokens.readingWidth,
///   child: ArticleBody(),
/// )
/// ```
class MaxWidthBox extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const MaxWidthBox({
    super.key,
    required this.child,
    this.maxWidth = LayoutTokens.maxContentWidth,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    );
  }
}
