import 'package:flutter/material.dart';
import 'max_width_box.dart';
import 'centered_content.dart';
import 'responsive_padding.dart';
import '../tokens/breakpoints.dart';
import '../tokens/layout_tokens.dart';

/// Responsive Container - Convenience Wrapper
///
/// Composes atomic layout components (MaxWidthBox, CenteredContent, ResponsivePadding)
/// for common responsive layout pattern.
///
/// Usage:
/// ```dart
/// ResponsiveContainer(child: MyContent())  // Standard 1200px
/// ResponsiveContainer(contentType: ContentType.reading, child: Text())  // 720px
/// ResponsiveContainer(maxWidth: 800, child: Form())  // Custom width
/// ```
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double? maxWidth;
  final ContentType? contentType;
  final EdgeInsets? padding;
  final bool fullWidthOnMobile;
  final bool centerContent;
  final Alignment alignment;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth,
    this.contentType,
    this.padding,
    this.fullWidthOnMobile = false,
    this.centerContent = true,
    this.alignment = Alignment.topCenter,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final effectiveMaxWidth = _getEffectiveMaxWidth(screenWidth);

    // Compose: ResponsivePadding > CenteredContent/Align > MaxWidthBox > child
    Widget content = MaxWidthBox(
      maxWidth: effectiveMaxWidth,
      child: child,
    );

    content = centerContent
        ? CenteredContent(child: content)
        : Align(alignment: alignment, child: content);

    return ResponsivePadding(
      padding: padding,
      child: content,
    );
  }

  double _getEffectiveMaxWidth(double screenWidth) {
    if (fullWidthOnMobile && screenWidth < Breakpoints.mobile) {
      return double.infinity;
    }
    if (maxWidth != null) return maxWidth!;
    if (contentType != null) return getMaxWidth(contentType!);
    return LayoutTokens.maxContentWidth;
  }
}
