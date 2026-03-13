import 'dart:async';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../abstractions/image_frame_provider.dart';
import '../../models/image_frame.dart';

/// Offline-mode [ImageFrameProvider] backed by a static image.
///
/// The user pans and zooms an [InteractiveViewer] to frame the region of the
/// panorama they want to identify.  [currentVisibleRegion] computes which
/// sub-rectangle of the full image is currently on screen (in normalized 0–1
/// coords) from the [TransformationController]'s matrix.
///
/// ## Coordinate system
/// The [TransformationController] matrix is a 4×4 homogeneous matrix that
/// maps **content** coordinates to **viewport** coordinates:
///   `viewport_pt = matrix * content_pt`
///
/// The inverse maps viewport corners back to content coords, from which we can
/// derive the visible region:
///   `content_pt = matrix_inverse * viewport_pt`
///
/// Normalizing by [imageSize] converts the content-pixel rect to the 0–1
/// range expected by [ImageFrame.visibleRegion].
///
/// ## Usage
/// ```dart
/// final transformController = TransformationController();
/// final provider = StaticImageFrameProvider(
///   assetPath: kPanoramaMosaicAssetPath,
///   imageSize: const Size(3840, 2160),
///   physicalWidth: 2.0,
///   transformationController: transformController,
///   viewportSize: MediaQuery.sizeOf(context),
/// );
/// ```
class StaticImageFrameProvider implements ImageFrameProvider {
  /// Asset path of the full panorama/reference image.
  final String assetPath;

  /// Natural pixel dimensions of the full image.
  ///
  /// Used to normalize screen coordinates to the 0–1 range.
  final Size imageSize;

  /// Physical width of the reference image in metres.
  ///
  /// Passed through to [ImageFrame.physicalSizeHint] for feature matching.
  final double physicalWidth;

  /// The controller that tracks the current pan/zoom state.
  ///
  /// Owned by the caller (typically the widget that wraps this provider).
  final TransformationController transformationController;

  /// The current viewport size in logical pixels.
  ///
  /// Updated by [updateViewportSize] whenever the container is resized
  /// (e.g. rotation, window resize).
  Size viewportSize;

  // ── Internal state ────────────────────────────────────────────────────────

  final StreamController<ImageFrame> _controller =
      StreamController<ImageFrame>.broadcast();

  bool _isActive = false;
  bool _initialFitApplied = false;

  /// Called whenever the transformation matrix changes.
  VoidCallback? _matrixListener;

  StaticImageFrameProvider({
    required this.assetPath,
    required this.imageSize,
    required this.physicalWidth,
    required this.transformationController,
    required this.viewportSize,
  });

  // ── ImageFrameProvider API ────────────────────────────────────────────────

  @override
  Stream<ImageFrame> get frames => _controller.stream;

  @override
  bool get isActive => _isActive;

  @override
  Future<void> start() async {
    if (_isActive) return;
    if (kDebugMode) debugPrint('[StaticFrameProvider] start()');
    _isActive = true;

    // Listen to transform changes and emit a frame on every change.
    _matrixListener = _onTransformChanged;
    transformationController.addListener(_matrixListener!);

    // Emit an initial frame immediately so consumers get the current viewport.
    _emitCurrentFrame();
  }

  @override
  Future<void> stop() async {
    if (!_isActive) return;
    if (kDebugMode) debugPrint('[StaticFrameProvider] stop()');
    _isActive = false;
    if (_matrixListener != null) {
      transformationController.removeListener(_matrixListener!);
      _matrixListener = null;
    }
  }

  @override
  void dispose() {
    if (kDebugMode) debugPrint('[StaticFrameProvider] dispose()');
    if (_matrixListener != null) {
      transformationController.removeListener(_matrixListener!);
      _matrixListener = null;
    }
    _isActive = false;
    _controller.close();
  }

  @override
  Widget buildViewerWidget(BuildContext context, WidgetRef ref) {
    return buildViewerWithOverlay(context, ref, overlayChildren: const []);
  }

  /// Builds the [InteractiveViewer] with [overlayChildren] placed inside the
  /// image coordinate space.
  ///
  /// [overlayChildren] are added to a [Stack] INSIDE the [InteractiveViewer],
  /// so they pan and zoom with the image.  Each child should already be
  /// wrapped in a [Positioned] with pixel coordinates relative to the full
  /// image dimensions ([imageSize]).
  Widget buildViewerWithOverlay(
    BuildContext context,
    WidgetRef ref, {
    required List<Widget> overlayChildren,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Ensure the InteractiveViewer always has a finite (bounded) outer
        // size.  This prevents the focus-traversal system from trying to
        // measure an unlaid-out _RenderTheater child (RenderBox NEEDS-LAYOUT).
        final viewerW = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : viewportSize.width;
        final viewerH = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : viewportSize.height;

        final currentSize = Size(viewerW, viewerH);

        // Apply the initial fit transform as soon as we have real constraints.
        // This is the ONLY place _initialFitApplied is set — avoids the race
        // between updateViewportSize and the build method.
        if (!_initialFitApplied &&
            currentSize.width > 0 &&
            currentSize.height > 0) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!_initialFitApplied) {
              _applyFitTransform(currentSize);
              _initialFitApplied = true;
              viewportSize = currentSize;
            }
          });
        }

        // Always keep minScale in sync with current container size.
        final computedFitScale = _computeFitScale(currentSize);

        return SizedBox(
          width: viewerW,
          height: viewerH,
          child: ExcludeFocusTraversal(
            child: InteractiveViewer(
              transformationController: transformationController,
              minScale: computedFitScale * 0.99,
              maxScale: 5.0,
              constrained: false,
              // Do NOT set alignment here — letting InteractiveViewer use its
              // default allows pinch and scroll-wheel zoom to correctly pivot
              // around the pointer/finger position rather than the center.
              child: SizedBox(
                width: imageSize.width,
                height: imageSize.height,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // ── Image fills the exact natural pixel dimensions ───────
                    Positioned.fill(
                      child: Image.asset(
                        assetPath,
                        fit: BoxFit.fill,
                        errorBuilder: (context, error, _) =>
                            const _ImageErrorPlaceholder(),
                      ),
                    ),
                    // ── Overlays (markers, etc.) in image-pixel coordinates ──
                    ...overlayChildren,
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ── Viewport size ─────────────────────────────────────────────────────────

  /// Update the viewport size when the container is resized.
  ///
  /// Must be called from a [LayoutBuilder] or [OrientationBuilder] whenever
  /// the available size changes.
  ///
  /// On the first call (before any user interaction), also applies an initial
  /// fit-to-screen transform so the panorama fills the visible area.
  void updateViewportSize(Size newSize) {
    if (newSize == viewportSize) return;
    viewportSize = newSize;
    if (!_initialFitApplied && newSize.width > 0 && newSize.height > 0) {
      _applyFitTransform(newSize);
      _initialFitApplied = true;
    }
    if (_isActive) _emitCurrentFrame();
  }

  /// Compute and apply a scale+translate transform so the image is scaled to
  /// fit entirely within [viewport] (BoxFit.contain behaviour).
  ///
  /// The image is centred in the viewport at the fit scale.
  void _applyFitTransform(Size viewport) {
    final scale = _computeFitScale(viewport);

    // Centre the scaled image in the viewport.
    final scaledW = imageSize.width * scale;
    final scaledH = imageSize.height * scale;
    final dx = (viewport.width - scaledW) / 2.0;
    final dy = (viewport.height - scaledH) / 2.0;

    final matrix = Matrix4.identity()
      ..translateByDouble(dx, dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
    transformationController.value = matrix;
  }

  /// Returns the BoxFit.contain scale for [viewport] and [imageSize].
  double _computeFitScale(Size viewport) {
    if (viewport.width <= 0 || viewport.height <= 0) return 0.1;
    final scaleX = viewport.width / imageSize.width;
    final scaleY = viewport.height / imageSize.height;
    return scaleX < scaleY ? scaleX : scaleY;
  }

  // ── Visible-region computation ────────────────────────────────────────────

  /// Returns the normalized (0–1) rectangle of the full image that is
  /// currently visible in the [InteractiveViewer] viewport.
  ///
  /// Returns `Rect.fromLTWH(0, 0, 1, 1)` (full image) when the matrix is the
  /// identity (no zoom / pan yet).
  ///
  /// The result is clamped to [0, 1] so callers never see out-of-range values
  /// from over-panning.
  Rect get currentVisibleRegion {
    final matrix = transformationController.value;

    // The InteractiveViewer matrix maps content → viewport.
    // Invert it to map viewport corner pixels → content pixels.
    final Matrix4 inverse = Matrix4.inverted(matrix);

    // Map viewport corners to content-space coordinates.
    final topLeft = _transformPoint(inverse, Offset.zero);
    final bottomRight = _transformPoint(
      inverse,
      Offset(viewportSize.width, viewportSize.height),
    );

    // Normalize by image size to get 0–1 range.
    final left = (topLeft.dx / imageSize.width).clamp(0.0, 1.0);
    final top = (topLeft.dy / imageSize.height).clamp(0.0, 1.0);
    final right = (bottomRight.dx / imageSize.width).clamp(0.0, 1.0);
    final bottom = (bottomRight.dy / imageSize.height).clamp(0.0, 1.0);

    return Rect.fromLTRB(left, top, right, bottom);
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  void _onTransformChanged() {
    if (!_isActive || _controller.isClosed) return;
    _emitCurrentFrame();
  }

  void _emitCurrentFrame() {
    if (_controller.isClosed) return;

    final region = currentVisibleRegion;
    // Only log when the region changes by a meaningful amount (avoid spam).
    if (kDebugMode) {
      final prev = _lastLoggedRegion;
      if (prev == null ||
          (region.left - prev.left).abs() > 0.05 ||
          (region.top - prev.top).abs() > 0.05 ||
          (region.right - prev.right).abs() > 0.05 ||
          (region.bottom - prev.bottom).abs() > 0.05) {
        debugPrint('[StaticFrameProvider] visibleRegion: $region');
        _lastLoggedRegion = region;
      }
    }

    _controller.add(
      ImageFrame(
        visibleRegion: region,
        timestamp: DateTime.now(),
        physicalSizeHint: Size(
          physicalWidth,
          physicalWidth / _imageAspectRatio,
        ),
      ),
    );
  }

  Rect? _lastLoggedRegion;

  double get _imageAspectRatio => imageSize.width / imageSize.height;

  /// Applies a [Matrix4] transform to an [Offset].
  ///
  /// Uses only the X/Y components (Z=0, W=1 for 2D homogeneous transform).
  static Offset _transformPoint(Matrix4 m, Offset point) {
    final storage = m.storage;
    // Column-major: [col0..col3], each 4 elements.
    // result.x = m[0]*x + m[4]*y + m[12]  (W component dropped for 2D)
    // result.y = m[1]*x + m[5]*y + m[13]
    return Offset(
      storage[0] * point.dx + storage[4] * point.dy + storage[12],
      storage[1] * point.dx + storage[5] * point.dy + storage[13],
    );
  }
}

// ── Private widgets ───────────────────────────────────────────────────────────

/// Fallback widget shown when the asset image fails to load.
class _ImageErrorPlaceholder extends StatelessWidget {
  const _ImageErrorPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFF1A1A2E),
      child: Center(
        child: Icon(
          Icons.broken_image_outlined,
          color: Colors.white38,
          size: 64,
        ),
      ),
    );
  }
}
