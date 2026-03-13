import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../abstractions/image_frame_provider.dart';
import '../../models/image_frame.dart';

/// Live-mode [ImageFrameProvider] backed by the device camera.
///
/// Streams frames from the device's rear (or first available) camera.
/// [ImageFrame.visibleRegion] is always `Rect.fromLTWH(0, 0, 1, 1)` because
/// the full camera frame is the visible region in live AR mode.
///
/// [ImageFrame.bytes] carries the raw BGRA/JPEG plane bytes on each emission
/// (ready for the feature-matching pipeline in later phases).
///
/// ## Web platform note
/// [startImageStream] is not supported on Flutter Web (assertion in the
/// camera package).  On web, [start] initialises the controller and enables
/// [CameraPreview], but skips the image-stream subscription.  Frame delivery
/// via [frames] is therefore not available on web, but the preview widget
/// works correctly.
///
/// ## Camera selection
/// [CameraFrameProvider] calls [availableCameras] on the first [start] and
/// picks the rear-facing camera (or the first available if none is rear-facing).
/// The resolved [CameraDescription] is cached for subsequent [start] calls.
///
/// ## Lifecycle
/// ```dart
/// final provider = CameraFrameProvider();
/// await provider.start();          // resolves camera + initializes controller
/// provider.frames;                 // subscribe to frames (native only)
/// await provider.stop();           // pause capture, keep controller
/// provider.dispose();              // release CameraController
/// ```
class CameraFrameProvider implements ImageFrameProvider {
  /// Resolution preset for the camera stream.
  ///
  /// Defaults to [ResolutionPreset.medium] — a good balance between quality
  /// and feature-matching performance.
  final ResolutionPreset resolutionPreset;

  // ── Internal state ────────────────────────────────────────────────────────

  CameraController? _controller;

  /// Notifies [buildViewerWidget] when [_controller] is assigned for the first
  /// time (null → CameraController).  The outer [ValueListenableBuilder] in
  /// [buildViewerWidget] subscribes to this, so the widget rebuilds when the
  /// controller becomes available.  The inner [ValueListenableBuilder] then
  /// subscribes to the controller itself to catch the [isInitialized] flip.
  final ValueNotifier<CameraController?> _controllerNotifier =
      ValueNotifier<CameraController?>(null);

  final StreamController<ImageFrame> _streamController =
      StreamController<ImageFrame>.broadcast();

  bool _isActive = false;
  bool _disposed = false;
  bool _imageStreamRunning = false;

  CameraFrameProvider({this.resolutionPreset = ResolutionPreset.medium});

  // ── ImageFrameProvider API ────────────────────────────────────────────────

  @override
  Stream<ImageFrame> get frames => _streamController.stream;

  @override
  bool get isActive => _isActive;

  /// Resolves the camera, initializes the [CameraController], and starts the
  /// image stream (native only; skipped on web).
  ///
  /// Idempotent — calling [start] again while already active is a no-op.
  ///
  /// Handles `CameraPermissionsRequestOngoing` gracefully: if another
  /// concurrent permission request is in flight (e.g. from [CameraPermissionGate]
  /// checking status at the same time), waits 2 seconds and retries up to 5
  /// times before giving up.
  @override
  Future<void> start() async {
    if (_isActive || _disposed) return;
    if (kDebugMode) debugPrint('[CameraFrameProvider] start()');

    // Resolve rear camera (or first available) the first time.
    if (_controller == null) {
      List<CameraDescription> cameras = [];
      for (var attempt = 0; attempt < 5; attempt++) {
        try {
          cameras = await availableCameras();
          break; // success
        } on CameraException catch (e) {
          if (e.code == 'CameraPermissionsRequestOngoing' && attempt < 4) {
            if (kDebugMode) {
              debugPrint(
                '[CameraFrameProvider] availableCameras(): permission request ongoing, retrying in 2s (attempt ${attempt + 1})…',
              );
            }
            await Future<void>.delayed(const Duration(seconds: 2));
            if (_disposed) return;
            continue;
          }
          rethrow;
        }
      }
      if (cameras.isEmpty) {
        if (kDebugMode) debugPrint('[CameraFrameProvider] no cameras found');
        return;
      }
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      _controller = CameraController(
        camera,
        resolutionPreset,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.bgra8888,
      );
      // Notify buildViewerWidget so it can subscribe to the controller.
      _controllerNotifier.value = _controller;
    }

    // Only initialize the controller if it hasn't been initialized yet.
    // On a stop→start cycle the controller is reused without re-initializing.
    if (!_controller!.value.isInitialized) {
      // CameraController.initialize() itself may trigger a permission request.
      // If another concurrent request is already in flight (e.g. from
      // CameraPermissionGate), catch and retry up to 5 times.
      for (var attempt = 0; attempt < 5; attempt++) {
        try {
          await _controller!.initialize();
          break; // success
        } on CameraException catch (e) {
          if (e.code == 'CameraPermissionsRequestOngoing' && attempt < 4) {
            if (kDebugMode) {
              debugPrint(
                '[CameraFrameProvider] initialize(): permission request ongoing, retrying in 2s (attempt ${attempt + 1})…',
              );
            }
            await Future<void>.delayed(const Duration(seconds: 2));
            if (_disposed) return;
            continue;
          }
          rethrow;
        }
      }
    }
    _isActive = true;

    // startImageStream is not supported on Flutter Web.
    if (!kIsWeb && _controller!.value.isStreamingImages == false) {
      _imageStreamRunning = true;
      await _controller!.startImageStream(_onCameraImage);
      if (kDebugMode) debugPrint('[CameraFrameProvider] image stream started');
    } else {
      if (kDebugMode) {
        debugPrint('[CameraFrameProvider] web platform - image stream skipped');
      }
    }
  }

  /// Stops the image stream.
  ///
  /// The [CameraController] is kept alive so the preview can still be
  /// rendered; only frame delivery pauses. Call [start] to resume.
  @override
  Future<void> stop() async {
    if (!_isActive || _disposed) return;
    if (kDebugMode) debugPrint('[CameraFrameProvider] stop()');
    _isActive = false;

    if (_imageStreamRunning) {
      _imageStreamRunning = false;
      await _controller?.stopImageStream();
    }
  }

  /// Releases the [CameraController] and closes the frames stream.
  ///
  /// After [dispose], this provider must not be used again.
  @override
  void dispose() {
    if (_disposed) return;
    if (kDebugMode) debugPrint('[CameraFrameProvider] dispose()');
    _disposed = true;
    _isActive = false;

    if (_imageStreamRunning) {
      _imageStreamRunning = false;
      _controller?.stopImageStream().ignore();
    }

    _controller?.dispose();
    _controllerNotifier.dispose();
    _streamController.close();
  }

  /// Returns a widget for the live camera feed.
  ///
  /// On web: shows a dark placeholder with a camera icon and message because
  /// CameraPreview requires native platform support for full rendering.
  /// On native: shows [CameraPreview] wrapped in [SizedBox.expand].
  ///
  /// Uses two nested [ValueListenableBuilder]s to stay reactive:
  ///  1. Outer builder — listens to [_controllerNotifier] so the widget tree
  ///     rebuilds when [_controller] is first assigned (null → controller).
  ///  2. Inner builder — listens to the [CameraController] itself so the
  ///     widget tree rebuilds when [CameraController.value.isInitialized]
  ///     flips from `false` to `true`.
  ///
  /// This guarantees that "Camera initialising…" is replaced by
  /// [CameraPreview] during a normal [pump] cycle, with no external
  /// setState() call needed.
  @override
  Widget buildViewerWidget(BuildContext context, WidgetRef ref) {
    return ValueListenableBuilder<CameraController?>(
      valueListenable: _controllerNotifier,
      builder: (context, ctrl, _) {
        if (ctrl == null) {
          return _buildInitialisingSpinner();
        }
        return ValueListenableBuilder<CameraValue>(
          valueListenable: ctrl,
          builder: (context, value, _) {
            if (!value.isInitialized) {
              return _buildInitialisingSpinner();
            }
            if (kIsWeb) {
              // On web, CameraPreview can show a black box or fail to render
              // correctly.  Show the camera preview wrapped to fill available
              // space.
              return SizedBox.expand(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: value.previewSize?.width ?? 640,
                    height: value.previewSize?.height ?? 480,
                    child: CameraPreview(ctrl),
                  ),
                ),
              );
            }
            return SizedBox.expand(child: CameraPreview(ctrl));
          },
        );
      },
    );
  }

  /// Loading spinner shown while the [CameraController] is being initialised.
  static Widget _buildInitialisingSpinner() {
    return const ColoredBox(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 12),
            Text(
              'Camera initialising…',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  void _onCameraImage(CameraImage image) {
    if (!_isActive || _streamController.isClosed) return;

    // Flatten the first plane into a Uint8List for the pipeline.
    // BGRA8888 → planes[0] is the interleaved BGRA buffer.
    // YUV420  → planes[0] is the Y (luma) plane; downstream decides usage.
    final bytes = image.planes.first.bytes;

    _streamController.add(
      ImageFrame(
        bytes: bytes,
        visibleRegion: const Rect.fromLTWH(0, 0, 1, 1),
        timestamp: DateTime.now(),
      ),
    );
  }
}
