import 'dart:async';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../abstractions/image_frame_provider.dart';
import '../../models/image_frame.dart';

/// Mock [ImageFrameProvider] for testing without real AR or camera hardware.
///
/// Emits [ImageFrame] values on demand via [emitFrame].
/// Does NOT auto-emit on [start] -- tests drive all emissions explicitly,
/// giving full control over timing and content.
///
/// Usage in tests:
/// ```dart
/// final mock = MockImageFrameProvider();
/// await mock.start();
///
/// final emittedFrames = <ImageFrame>[];
/// mock.frames.listen(emittedFrames.add);
///
/// mock.emitFrame(frame); // trigger emission
/// expect(emittedFrames.length, 1);
/// ```
class MockImageFrameProvider implements ImageFrameProvider {
  final StreamController<ImageFrame> _controller =
      StreamController<ImageFrame>.broadcast();

  bool _isActive = false;

  @override
  Stream<ImageFrame> get frames => _controller.stream;

  @override
  bool get isActive => _isActive;

  @override
  Future<void> start() async {
    if (kDebugMode) debugPrint('[MockFrameProvider] start()');
    _isActive = true;
  }

  @override
  Future<void> stop() async {
    if (kDebugMode) debugPrint('[MockFrameProvider] stop()');
    _isActive = false;
  }

  @override
  void dispose() {
    if (kDebugMode) debugPrint('[MockFrameProvider] dispose()');
    _isActive = false;
    _controller.close();
  }

  @override
  Widget buildViewerWidget(BuildContext context, WidgetRef ref) {
    // Returns a plain coloured box -- sufficient for widget tests that only
    // need the provider to render without error.
    return const ColoredBox(
      color: Color(0xFF1A1A2E),
      child: Center(
        child: Icon(Icons.image_outlined, color: Colors.white54, size: 48),
      ),
    );
  }

  /// Emit a frame into the [frames] stream.
  ///
  /// Only emits if [isActive] is `true`. Throws [StateError] if the provider
  /// has already been disposed.
  void emitFrame(ImageFrame frame) {
    if (_controller.isClosed) {
      throw StateError('MockImageFrameProvider has been disposed.');
    }
    if (!_isActive) {
      if (kDebugMode) {
        debugPrint(
          '[MockFrameProvider] emitFrame ignored: provider not active',
        );
      }
      return;
    }
    _controller.add(frame);
  }

  /// Convenience helper: emit a frame with the given [visibleRegion].
  void emitFrameWithRegion(Rect visibleRegion) {
    emitFrame(
      ImageFrame(visibleRegion: visibleRegion, timestamp: DateTime.now()),
    );
  }
}
