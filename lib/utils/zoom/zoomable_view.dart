import 'package:flutter/material.dart';
import 'zoom_controller.dart';
import 'zoom_gesture_detector.dart';
import 'zoom_state.dart';

// =============================================================================
// ZoomableView — the primary public API widget
// =============================================================================
//
// Combines [ZoomGestureDetector] + [PhotoView] under one roof.
//
// The caller has two usage modes:
//
//  MODE 1 — "Give me a controller I manage myself"
//  ------------------------------------------------
//  Pass an external [ZoomController].  You own its lifecycle (call dispose).
//  Use this when you need to read [controller.scale] from outside the widget
//  (e.g. to position POI markers in [PanoramaWithPOIs]).
//
//  ```dart
//  final _zoomController = ZoomController();
//
//  @override
//  void dispose() {
//    _zoomController.dispose();
//    super.dispose();
//  }
//
//  @override
//  Widget build(BuildContext context) {
//    return ZoomableView(
//      controller: _zoomController,
//      imageProvider: AssetImage('assets/panorama.jpg'),
//    );
//  }
//  ```
//
//  MODE 2 — "Create and own the controller for me"
//  ------------------------------------------------
//  Omit [controller].  [ZoomableView] creates and disposes its own internal
//  [ZoomController].  Use this for standalone image viewers.
//
//  ```dart
//  ZoomableView(imageProvider: AssetImage('assets/photo.jpg'))
//  ```
//
// Customisation
// -------------
//  • [levels]          : double-click/tap scale stops (default: 1.0, 2.0, 4.0)
//  • [minScale]        : minimum scale floor  (default: 0.8)
//  • [maxScale]        : maximum scale ceiling (default: 5.0)
//  • [backgroundColor] : behind the image (default: Colors.black)
//  • [loadingBuilder]  : shown while the image loads
//  • [errorBuilder]    : shown if the image fails to load
//  • [onScaleChanged]  : callback fired on every scale change
//  • [enableRectangleDrag] : enable rectangle-drag to zoom (default: true)
//
// =============================================================================

class ZoomableView extends StatefulWidget {
  // ---------------------------------------------------------------------------
  // Constructor
  // ---------------------------------------------------------------------------

  const ZoomableView({
    super.key,
    required this.imageProvider,
    this.controller,
    this.levels = const [1.0, 2.0, 4.0],
    this.minScale = 0.8,
    this.maxScale = 5.0,
    this.backgroundColor = Colors.black,
    this.loadingBuilder,
    this.errorBuilder,
    this.onScaleChanged,
    this.enableRectangleDrag = true,
  });

  // ---------------------------------------------------------------------------
  // Properties
  // ---------------------------------------------------------------------------

  /// The image to display.
  final ImageProvider imageProvider;

  /// Optional external [ZoomController].  When provided, the caller owns the
  /// lifecycle.  When omitted, [ZoomableView] creates its own.
  final ZoomController? controller;

  /// Discrete scale stops for the double-click level cycle.
  final List<double> levels;

  /// Minimum zoom scale (relative to "contained" fit).
  final double minScale;

  /// Maximum zoom scale (relative to "contained" fit).
  final double maxScale;

  /// Background color shown around the image.
  final Color backgroundColor;

  /// Custom loading widget.
  final ImageLoadingBuilder? loadingBuilder;

  /// Custom error widget.
  final Widget Function(BuildContext, Object, StackTrace?)? errorBuilder;

  /// Called whenever the scale changes (useful for positioning overlays).
  final void Function(double scale)? onScaleChanged;

  /// Whether to enable the rectangle-drag gesture.
  final bool enableRectangleDrag;

  @override
  State<ZoomableView> createState() => _ZoomableViewState();
}

class _ZoomableViewState extends State<ZoomableView> {
  // ---------------------------------------------------------------------------
  // Controller lifecycle
  // ---------------------------------------------------------------------------

  /// The controller used by this view.  May be external (widget.controller)
  /// or internal (_ownedController).
  late ZoomController _activeController;

  /// Non-null only when we created the controller ourselves.
  ZoomController? _ownedController;

  @override
  void initState() {
    super.initState();
    _resolveController();
    _activeController.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(ZoomableView old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      _activeController.removeListener(_onControllerChanged);
      _ownedController?.dispose();
      _ownedController = null;
      _resolveController();
      _activeController.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    _activeController.removeListener(_onControllerChanged);
    _ownedController?.dispose();
    super.dispose();
  }

  void _resolveController() {
    if (widget.controller != null) {
      _activeController = widget.controller!;
    } else {
      _ownedController = ZoomController(
        levels: widget.levels,
        minScale: widget.minScale,
        maxScale: widget.maxScale,
      );
      _activeController = _ownedController!;
    }
  }

  void _onControllerChanged() {
    widget.onScaleChanged?.call(_activeController.scale);
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return ZoomGestureDetector(
      controller: _activeController,
      enableRectangleDrag: widget.enableRectangleDrag,
      child: _buildPhotoView(),
    );
  }

  Widget _buildPhotoView() {
    return ListenableBuilder(
      listenable: _activeController,
      builder: (context, _) {
        final ZoomState state = _activeController.state;
        // Use a ClipRect so the image does not bleed outside the widget bounds
        // at large zoom levels.  Transform.scale drives the zoom; the image
        // itself uses BoxFit.contain so it always fills the widget at 1.0×.
        return ClipRect(
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.diagonal3Values(state.scale, state.scale, 1.0),
            child: Container(
              color: widget.backgroundColor,
              child: Image(
                image: widget.imageProvider,
                fit: BoxFit.contain,
                gaplessPlayback: true,
                width: double.infinity,
                height: double.infinity,
                loadingBuilder: widget.loadingBuilder,
                errorBuilder: widget.errorBuilder,
              ),
            ),
          ),
        );
      },
    );
  }
}
