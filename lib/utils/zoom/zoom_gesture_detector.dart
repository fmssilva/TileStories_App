// ignore_for_file: avoid_web_libraries_in_flutter
import 'zoom_js_interop_stub.dart'
    if (dart.library.js_interop) 'zoom_js_interop_web.dart'
    as js_ctrl;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'zoom_controller.dart';

// =============================================================================
// ZoomGestureDetector — captures all zoom gestures → ZoomController
// =============================================================================
//
// Wraps [child] and intercepts zoom triggers:
//
//  1. Double-tap / double-click
//     Cycles through named zoom levels.
//     PhotoView is panned to keep the tap position visible.
//
//  2. Ctrl + mouse wheel  (desktop / Chrome web)
//     Scroll UP → zoom in; Scroll DOWN → zoom out.
//     Ctrl detection: reads window._flutterCtrlDown (set by index.html JS)
//     because HardwareKeyboard is NOT reliable for Chrome wheel events on web.
//
//  3. Native trackpad scroll  (PointerDeviceKind.trackpad)
//     Two-finger scroll arrives as kind=trackpad PointerScrollEvent.
//     Treated as zoom without requiring Ctrl.
//
//  4. Two-finger touch pinch  (GestureDetector onScaleStart/Update)
//     Dampened by 0.7.
//
//  5. Long-press-drag rectangle select (zoom into area)
//     Long-press activates selection mode.
//     Drag draws a yellow-border-only rectangle overlay.
//     On release: zooms to fit the rectangle AND pans to its center.
//
// Plain mouse scroll (no Ctrl, not trackpad) is ignored — page scrolls normally.
//
// =============================================================================

/// Scroll sensitivity: scale change per tick (Ctrl+scroll / trackpad).
const double _kScrollSensitivity = 0.08;

/// Minimum drag distance (px) to register a rectangle selection.
const double _kMinRectDragDistance = 10.0;

/// Wraps [child] and translates zoom gestures into [ZoomController] calls.
class ZoomGestureDetector extends StatefulWidget {
  const ZoomGestureDetector({
    super.key,
    required this.controller,
    required this.child,
    this.scrollSensitivity = _kScrollSensitivity,
    this.enableRectangleDrag = true,
  });

  final ZoomController controller;
  final Widget child;
  final double scrollSensitivity;
  final bool enableRectangleDrag;

  @override
  State<ZoomGestureDetector> createState() => _ZoomGestureDetectorState();
}

class _ZoomGestureDetectorState extends State<ZoomGestureDetector> {
  // ---------------------------------------------------------------------------
  // Pinch state
  // ---------------------------------------------------------------------------
  double _pinchStartScale = 1.0;

  // ---------------------------------------------------------------------------
  // Long-press rectangle drag state
  // ---------------------------------------------------------------------------
  bool _isSelecting = false;
  Offset? _dragStartLocal;
  Offset? _dragEndLocal;

  bool get _isDragging {
    final start = _dragStartLocal;
    final end = _dragEndLocal;
    if (start == null || end == null) return false;
    return (end - start).distance >= _kMinRectDragDistance;
  }

  // ---------------------------------------------------------------------------
  // Ctrl / Meta tracking — maintained by a HardwareKeyboard listener so that
  // the cached bool is always current when a scroll event arrives.
  //
  // Rationale: reading HardwareKeyboard.instance.logicalKeysPressed lazily
  // inside _handlePointerSignal is unreliable in widget tests because
  // tester.sendKeyDownEvent pumps asynchronously, and the key state may not be
  // visible to a synchronous getter at the moment the PointerScrollEvent fires.
  // By registering a persistent handler we update _ctrlPressed eagerly, which
  // is always accurate regardless of test vs production timing.
  // ---------------------------------------------------------------------------
  bool _ctrlPressed = false;

  static final Set<LogicalKeyboardKey> _ctrlKeys = {
    LogicalKeyboardKey.controlLeft,
    LogicalKeyboardKey.controlRight,
    LogicalKeyboardKey.meta,
    LogicalKeyboardKey.metaLeft,
    LogicalKeyboardKey.metaRight,
  };

  bool _handleHardwareKey(KeyEvent event) {
    final isCtrlKey = _ctrlKeys.contains(event.logicalKey);
    if (!isCtrlKey) return false; // not handled — let other handlers process it
    final pressed = event is KeyDownEvent || event is KeyRepeatEvent;
    if (_ctrlPressed != pressed) {
      _ctrlPressed = pressed;
      if (kDebugMode) {
        debugPrint('[ZOOM] ctrl state → $_ctrlPressed (${event.logicalKey})');
      }
    }
    return false; // always pass through so the key works elsewhere too
  }

  // ---------------------------------------------------------------------------
  // Global pointer route — fires BEFORE PointerSignalResolver so we always
  // receive PointerScrollEvent even when an outer widget (e.g. Material ink)
  // has also registered with the resolver.
  // ---------------------------------------------------------------------------
  void _globalPointerRoute(PointerEvent event) {
    if (event is! PointerScrollEvent) return;
    if (!mounted) return;

    // Check that the scroll position lands inside our render box.
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached) return;
    final Offset localPos = box.globalToLocal(event.position);
    if (!box.paintBounds.contains(localPos)) return;

    final bool isNativeTrackpad = event.kind == PointerDeviceKind.trackpad;
    final bool ctrlDown = _isCtrlOrMetaPressed;

    if (kDebugMode) {
      debugPrint(
        '[ZOOM] signal: kind=${event.kind} trackpad=$isNativeTrackpad ctrl=$ctrlDown scrollDelta=${event.scrollDelta}',
      );
    }

    if (!ctrlDown) {
      if (kDebugMode) {
        debugPrint(
          '[ZOOM] scroll ignored: ctrl=$ctrlDown trackpad=$isNativeTrackpad',
        );
      }
      return;
    }

    final scrollDy = event.scrollDelta.dy;
    final delta = scrollDy > 0
        ? -widget.scrollSensitivity
        : widget.scrollSensitivity;

    if (kDebugMode) {
      debugPrint(
        '[ZOOM] scroll delta=$delta scale=${widget.controller.scale.toStringAsFixed(2)} trackpad=$isNativeTrackpad ctrl=$ctrlDown',
      );
    }
    widget.controller.zoomByDelta(delta: delta, focalPoint: localPos);
  }

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleHardwareKey);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_globalPointerRoute);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleHardwareKey);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(
      _globalPointerRoute,
    );
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Ctrl detection — JS flag (web) with _ctrlPressed fallback (desktop/tests)
  // ---------------------------------------------------------------------------
  bool get _isCtrlOrMetaPressed {
    // Primary: read the JS-managed flag (reliable on Chrome Web).
    // window._flutterCtrlDown is set/cleared by keydown/keyup in index.html.
    bool jsCtrl = false;
    try {
      jsCtrl = js_ctrl.flutterCtrlDown;
      if (kDebugMode && jsCtrl) {
        debugPrint('[ZOOM] JS ctrl detected: $jsCtrl');
      }
    } catch (e) {
      // Not on web — fall through to cached _ctrlPressed.
      if (kDebugMode) {
        debugPrint('[ZOOM] JS ctrl read error: $e');
      }
    }
    if (jsCtrl) return true;

    if (kDebugMode && _ctrlPressed) {
      debugPrint('[ZOOM] cached ctrl detected: $_ctrlPressed');
    }

    return _ctrlPressed;
  }

  // ---------------------------------------------------------------------------
  // Two-finger pinch
  // ---------------------------------------------------------------------------
  void _onScaleStart(ScaleStartDetails details) {
    _pinchStartScale = widget.controller.scale;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (details.pointerCount < 2) return;
    const double dampening = 0.7;
    final dampened = 1.0 + (details.scale - 1.0) * dampening;
    final newScale = (_pinchStartScale * dampened).clamp(
      widget.controller.state.minScale,
      widget.controller.state.maxScale,
    );
    widget.controller.zoomByDelta(
      delta: newScale - widget.controller.scale,
      focalPoint: details.localFocalPoint,
    );
  }

  // ---------------------------------------------------------------------------
  // Double-tap level cycling
  // ---------------------------------------------------------------------------
  Offset _lastTapPosition = Offset.zero;

  void _onDoubleTapDown(TapDownDetails details) {
    _lastTapPosition = details.localPosition;
  }

  void _onDoubleTap() {
    debugPrint(
      '[ZOOM] double-tap: scale=${widget.controller.scale.toStringAsFixed(2)} levelIndex=${widget.controller.state.currentLevelIndex}',
    );
    widget.controller.cycleLevelAtFocalPoint(
      focalPoint: _lastTapPosition,
      containerSize: context.size ?? Size.zero,
    );
  }

  // ---------------------------------------------------------------------------
  // Long-press → rectangle drag → zoom to selected area
  // ---------------------------------------------------------------------------
  void _onLongPressStart(LongPressStartDetails details) {
    if (!widget.enableRectangleDrag) return;
    debugPrint('[ZOOM] rect-select start at ${details.localPosition}');
    setState(() {
      _isSelecting = true;
      _dragStartLocal = details.localPosition;
      _dragEndLocal = details.localPosition;
    });
  }

  void _onLongPressMoveUpdate(LongPressMoveUpdateDetails details) {
    if (!_isSelecting) return;
    setState(() {
      _dragEndLocal = details.localPosition;
    });
  }

  void _onLongPressEnd(LongPressEndDetails details) {
    if (!_isSelecting) return;

    if (_isDragging) {
      final rect = Rect.fromPoints(_dragStartLocal!, _dragEndLocal!);
      final containerSize = context.size ?? Size.zero;
      debugPrint(
        '[ZOOM] rect-select fit rect=$rect containerSize=$containerSize',
      );
      widget.controller.fitRectangleAtCenter(
        contentRect: rect,
        containerSize: containerSize,
      );
    } else {
      debugPrint('[ZOOM] rect-select cancelled (too small)');
    }

    setState(() {
      _isSelecting = false;
      _dragStartLocal = null;
      _dragEndLocal = null;
    });
  }

  void _onLongPressCancel() {
    setState(() {
      _isSelecting = false;
      _dragStartLocal = null;
      _dragEndLocal = null;
    });
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTapDown: _onDoubleTapDown,
      onDoubleTap: _onDoubleTap,
      onScaleStart: _onScaleStart,
      onScaleUpdate: _onScaleUpdate,
      onLongPressStart: _onLongPressStart,
      onLongPressMoveUpdate: _onLongPressMoveUpdate,
      onLongPressEnd: _onLongPressEnd,
      onLongPressCancel: _onLongPressCancel,
      child: Stack(
        children: [
          widget.child,
          // Yellow border-only overlay during long-press drag selection.
          if (_isSelecting && _isDragging)
            Positioned.fill(
              child: CustomPaint(
                painter: _RectSelectionPainter(
                  rect: Rect.fromPoints(_dragStartLocal!, _dragEndLocal!),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// =============================================================================
// _RectSelectionPainter — yellow border only, transparent interior
// =============================================================================

class _RectSelectionPainter extends CustomPainter {
  const _RectSelectionPainter({required this.rect});
  final Rect rect;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      rect,
      Paint()
        ..color =
            const Color(0xFFFFD700) // Gold yellow
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  @override
  bool shouldRepaint(_RectSelectionPainter old) => old.rect != rect;
}
