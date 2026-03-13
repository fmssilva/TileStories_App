import 'package:flutter/material.dart';
import '../tokens/breakpoints.dart';
import '../tokens/spacing_tokens.dart';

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

  const ResponsivePadding({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    final effectivePadding =
        padding ??
        EdgeInsets.all(
          LayoutConfig.getPaddingForWidth(MediaQuery.of(context).size.width),
        );

    return Padding(padding: effectivePadding, child: child);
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

  /// Mobile padding (< 600px): 16px — maps to Spacing.lg
  static const double mobilePadding = Spacing.lg;

  /// Tablet padding (600-840px): 24px — maps to Spacing.xl2
  static const double tabletPadding = Spacing.xl2;

  /// Desktop padding (840-1600px): 32px — maps to Spacing.xl3
  static const double desktopPadding = Spacing.xl3;

  /// Ultra-wide padding (> 1600px): 48px — maps to Spacing.xl5
  static const double ultraWidePadding = Spacing.xl5;

  /// Get responsive padding based on screen width.
  ///
  /// Breakpoint thresholds use [Breakpoints] constants so there is a single
  /// source of truth — changing a breakpoint value propagates here
  /// automatically.
  ///
  /// Usage:
  /// ```dart
  /// Padding(
  ///   padding: EdgeInsets.all(LayoutConfig.getPaddingForWidth(width)),
  ///   child: content,
  /// )
  /// ```
  static double getPaddingForWidth(double width) {
    if (width < Breakpoints.mobile) return mobilePadding;
    if (width < Breakpoints.desktop) return tabletPadding;
    if (width < Breakpoints.wide) return desktopPadding;
    return ultraWidePadding;
  }
}
