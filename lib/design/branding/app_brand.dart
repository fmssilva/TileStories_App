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
    // Row.spacing / Column.spacing (Flutter 3.27+) replaces the manual
    // SizedBox gap, keeping the children list clean.
    final flexWidget = direction == Axis.horizontal
        ? Row(
            mainAxisAlignment: mainAxisAlignment,
            crossAxisAlignment: crossAxisAlignment,
            mainAxisSize: MainAxisSize.min,
            spacing: spacing,
            children: _buildChildren(),
          )
        : Column(
            mainAxisAlignment: mainAxisAlignment,
            crossAxisAlignment: crossAxisAlignment,
            mainAxisSize: MainAxisSize.min,
            spacing: spacing,
            children: _buildChildren(),
          );

    if (onTap != null) {
      return Semantics(
        button: true,
        label: 'TileStories — go to home',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: flexWidget,
          ),
        ),
      );
    }

    return flexWidget;
  }

  List<Widget> _buildChildren() {
    return [
      AppLogo(size: logoSize, semanticLabel: null), // label handled by parent
      AppName(
        style: nameStyle,
        textAlign: direction == Axis.vertical
            ? TextAlign.center
            : TextAlign.start,
      ),
    ];
  }
}
