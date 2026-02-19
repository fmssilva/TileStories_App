import 'package:flutter/material.dart';

/// Responsive Padding - Atomic Layout Component
///
/// Adds padding that adapts to screen size. Does NOT constrain width or center.
/// Compose with MaxWidthBox and CenteredContent for full layout control.
///
/// Padding values by breakpoint:
/// - Mobile (< 600px): 16px
/// - Tablet (600-840px): 24px
/// - Desktop (840-1600px): 32px
/// - Ultra-wide (> 1600px): 48px
///
/// Example:
/// ```dart
/// ResponsivePadding(
///   child: MyContent(),
/// )
///
/// // Or with custom padding
/// ResponsivePadding(
///   padding: EdgeInsets.all(24),
///   child: MyContent(),
/// )
/// ```
class ResponsivePadding extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;

  const ResponsivePadding({
    super.key,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final effectivePadding = padding ??
        EdgeInsets.all(
          LayoutConfig.getPaddingForWidth(MediaQuery.of(context).size.width),
        );

    return Padding(
      padding: effectivePadding,
      child: child,
    );
  }
}

/// Centralized padding constants for responsive layout.
/// Adapts based on breakpoints for optimal spacing.
///
/// Padding by breakpoint:
/// - Mobile (< 600px): 16px
/// - Tablet (600-840px): 24px
/// - Desktop (840-1600px): 32px
/// - Ultra-wide (> 1600px): 48px
class LayoutConfig {
  LayoutConfig._();

  /// Mobile padding (< 600px): 16px
  static const double mobilePadding = 16.0;

  /// Tablet padding (600-840px): 24px
  static const double tabletPadding = 24.0;

  /// Desktop padding (840-1600px): 32px
  static const double desktopPadding = 32.0;

  /// Ultra-wide padding (> 1600px): 48px
  static const double ultraWidePadding = 48.0;

  /// Get responsive padding based on screen width
  ///
  /// Usage:
  /// ```dart
  /// Padding(
  ///   padding: EdgeInsets.all(LayoutConfig.getPaddingForWidth(width)),
  ///   child: content,
  /// )
  /// ```
  static double getPaddingForWidth(double width) {
    if (width < 600) return mobilePadding;
    if (width < 840) return tabletPadding;
    if (width < 1600) return desktopPadding;
    return ultraWidePadding;
  }
}
