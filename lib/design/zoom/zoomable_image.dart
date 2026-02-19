import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:photo_view/photo_view.dart';

/// Zoomable Image Wrapper - PhotoView with Ctrl+Scroll support
///
/// Wraps PhotoView with enhanced desktop zoom controls:
/// - Ctrl+Scroll: Zoom with mouse wheel
/// - Trackpad pinch: Two-finger zoom gesture
/// - Touch pinch: Mobile pinch-to-zoom
///
/// This component provides a consistent zoom experience across all zoomable
/// images in the app (panoramas, galleries, maps, charts).
///
/// Usage:
/// ```dart
/// ZoomableImage(
///   imageProvider: AssetImage('assets/images/panorama.jpg'),
///   minScale: 0.8,
///   maxScale: 5.0,
///   onScaleChanged: (scale) => print('Zoom: $scale'),
/// )
/// ```
class ZoomableImage extends StatefulWidget {
  /// Image to display (AssetImage, NetworkImage, etc.)
  final ImageProvider imageProvider;

  /// Minimum zoom scale (default: 0.8x)
  final double minScale;

  /// Maximum zoom scale (default: 5.0x)
  final double maxScale;

  /// Initial zoom scale (default: fit to screen)
  final PhotoViewComputedScale? initialScale;

  /// Background color (default: black)
  final Color backgroundColor;

  /// Enable/disable rotation gesture (default: false)
  final bool enableRotation;

  /// Callback when scale changes
  final void Function(double scale)? onScaleChanged;

  /// Custom loading widget
  final Widget Function(BuildContext, ImageChunkEvent?)? loadingBuilder;

  /// Custom error widget
  final Widget Function(BuildContext, Object, StackTrace?)? errorBuilder;

  /// Zoom increment per scroll tick (default: 0.05)
  final double scrollSensitivity;

  /// Trackpad scroll delta threshold for pinch detection (default: 200)
  /// Lower values = more sensitive pinch detection
  final double trackpadPinchThreshold;

  const ZoomableImage({
    super.key,
    required this.imageProvider,
    this.minScale = 0.8,
    this.maxScale = 5.0,
    this.initialScale,
    this.backgroundColor = Colors.black,
    this.enableRotation = false,
    this.onScaleChanged,
    this.loadingBuilder,
    this.errorBuilder,
    this.scrollSensitivity = 0.05,
    this.trackpadPinchThreshold = 200,
  });

  @override
  State<ZoomableImage> createState() => _ZoomableImageState();
}

class _ZoomableImageState extends State<ZoomableImage> {
  late final PhotoViewController _controller;
  double _currentScale = 1.0;

  @override
  void initState() {
    super.initState();
    _controller = PhotoViewController();

    // Listen to scale changes
    _controller.outputStateStream.listen((PhotoViewControllerValue value) {
      final newScale = value.scale ?? 1.0;
      if (newScale != _currentScale) {
        setState(() {
          _currentScale = newScale;
        });
        widget.onScaleChanged?.call(newScale);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Handle Ctrl+Scroll and trackpad pinch zoom
  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;

    // Detect zoom gestures:
    // 1. Ctrl+Scroll (desktop with mouse wheel)
    // 2. Trackpad pinch (two-finger zoom)
    // 3. Ctrl+trackpad scroll (Ctrl + two-finger scroll)

    final bool isCtrlPressed = HardwareKeyboard.instance.isControlPressed;
    final bool isTrackpad = event.kind == PointerDeviceKind.trackpad;

    // Enable zoom for:
    // - Ctrl key pressed (mouse wheel or trackpad)
    // - Trackpad with small scroll delta (indicates pinch gesture)
    final bool shouldZoom = isCtrlPressed ||
        (isTrackpad &&
            event.scrollDelta.dy.abs() < widget.trackpadPinchThreshold);

    if (!shouldZoom) return;

    final delta = event.scrollDelta.dy;
    final currentScale = _controller.scale ?? _currentScale;

    // Zoom in/out: negative delta = zoom in, positive = zoom out
    final scaleChange =
        delta > 0 ? -widget.scrollSensitivity : widget.scrollSensitivity;
    final newScale =
        (currentScale + scaleChange).clamp(widget.minScale, widget.maxScale);

    // Apply new scale
    _controller.scale = newScale;

    debugPrint(
      'ZoomableImage: ${delta > 0 ? "zoom out" : "zoom in"} → ${newScale.toStringAsFixed(2)}x '
      '(ctrl: $isCtrlPressed, trackpad: $isTrackpad)',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerSignal: _handlePointerSignal,
      child: PhotoView(
        imageProvider: widget.imageProvider,
        controller: _controller,
        minScale: PhotoViewComputedScale.contained * widget.minScale,
        maxScale: PhotoViewComputedScale.covered * widget.maxScale,
        initialScale: widget.initialScale ?? PhotoViewComputedScale.contained,
        backgroundDecoration: BoxDecoration(color: widget.backgroundColor),
        enablePanAlways: true,
        enableRotation: widget.enableRotation,
        gaplessPlayback: true,
        disableGestures: false,
        loadingBuilder: widget.loadingBuilder ??
            (context, event) => const Center(
                  child: CircularProgressIndicator(),
                ),
        errorBuilder: widget.errorBuilder,
      ),
    );
  }
}
