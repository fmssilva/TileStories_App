import 'package:flutter/material.dart';
import 'app_assets.dart';

/// App Logo Widget
///
/// Displays the TileStories logo from assets.
/// Supports different sizes and optional tap handling.
///
/// When [onTap] is provided the logo is wrapped with [Semantics] as a
/// button so screen readers announce it correctly. On hover, the logo
/// scales up slightly and gains a glowing shadow to signal interactivity.
///
/// USAGE:
/// ```dart
/// // Default size
/// const AppLogo()
///
/// // Custom size
/// AppLogo(size: 64)
///
/// // With tap handler (navigates to home)
/// AppLogo(
///   size: 48,
///   onTap: () {
///     ref.read(isNavigatingProvider.notifier).set(true);
///     context.go('/');
///   },
/// )
/// ```
class AppLogo extends StatefulWidget {
  /// Logo size (width and height)
  final double size;

  /// Optional tap handler
  final VoidCallback? onTap;

  /// Optional semantic label for accessibility.
  /// Pass `null` when a parent widget (e.g. [AppBrand]) provides the label.
  final String? semanticLabel;

  const AppLogo({
    super.key,
    this.size = 48.0,
    this.onTap,
    this.semanticLabel = 'TileStories Logo',
  });

  @override
  State<AppLogo> createState() => _AppLogoState();
}

class _AppLogoState extends State<AppLogo> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // cacheWidth / cacheHeight hint: scales the decoded image to the logical
    // pixel size × device pixel ratio, reducing GPU memory usage on web/desktop
    // where the source PNG is much larger than the rendered size.
    final cacheSize = (widget.size * MediaQuery.devicePixelRatioOf(context))
        .round()
        .clamp(1, 512);

    final logo = Image.asset(
      AppAssets.logo,
      width: widget.size,
      height: widget.size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      cacheWidth: cacheSize,
      cacheHeight: cacheSize,
      semanticLabel: widget.onTap == null ? widget.semanticLabel : null,
      // Semantics are provided by the Semantics widget below when tappable.
    );

    if (widget.onTap != null) {
      return Semantics(
        button: true,
        label: 'TileStories — go to home',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(8),
            child: AnimatedScale(
              scale: _hovered ? 1.10 : 1.0,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: _hovered
                      ? [
                          BoxShadow(
                            color: colorScheme.primary.withValues(alpha: 0.35),
                            blurRadius: 14,
                            spreadRadius: 2,
                          ),
                          BoxShadow(
                            color: colorScheme.tertiary.withValues(alpha: 0.20),
                            blurRadius: 20,
                            spreadRadius: 4,
                          ),
                        ]
                      : [],
                ),
                child: logo,
              ),
            ),
          ),
        ),
      );
    }

    return Semantics(image: true, label: widget.semanticLabel, child: logo);
  }
}
