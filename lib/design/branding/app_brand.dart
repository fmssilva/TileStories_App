import 'package:flutter/material.dart';
import 'app_logo.dart';
import 'app_name.dart';

/// App Brand Widget
///
/// Displays the TileStories logo and name together.
/// Logo on the left, name on the right with proper spacing.
///
/// USAGE:
/// ```dart
/// // Default layout (logo + name horizontal)
/// const AppBrand()
///
/// // Custom sizes
/// AppBrand(
///   logoSize: 64,
///   spacing: 16,
/// )
///
/// // Vertical layout
/// AppBrand(
///   direction: Axis.vertical,
///   logoSize: 80,
/// )
///
/// // With tap handler (taps anywhere in the brand)
/// AppBrand(
///   onTap: () => context.go('/'),
/// )
/// ```
class AppBrand extends StatelessWidget {
  /// Logo size (width and height)
  final double logoSize;

  /// Spacing between logo and name
  final double spacing;

  /// Layout direction
  final Axis direction;

  /// Text style for the app name
  final TextStyle? nameStyle;

  /// Optional tap handler for the entire brand
  final VoidCallback? onTap;

  /// Main axis alignment
  final MainAxisAlignment mainAxisAlignment;

  /// Cross axis alignment
  final CrossAxisAlignment crossAxisAlignment;

  const AppBrand({
    super.key,
    this.logoSize = 48.0,
    this.spacing = 12.0,
    this.direction = Axis.horizontal,
    this.nameStyle,
    this.onTap,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  });

  @override
  Widget build(BuildContext context) {
    final children = [
      AppLogo(
        size: logoSize,
        semanticLabel: null, // Handled by parent
      ),
      SizedBox(
        width: direction == Axis.horizontal ? spacing : 0,
        height: direction == Axis.vertical ? spacing : 0,
      ),
      AppName(
        style: nameStyle,
        textAlign:
            direction == Axis.vertical ? TextAlign.center : TextAlign.start,
      ),
    ];

    final flexWidget = Flex(
      direction: direction,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: flexWidget,
      );
    }

    return flexWidget;
  }
}
