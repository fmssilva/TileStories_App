# Zoom Features Documentation

> **Last updated**: Iteration 7 — clean-architecture redesign
>
> The zoom system was rebuilt from scratch with a clean separation of concerns:
> **ZoomState** (value) → **ZoomController** (executioner) → **ZoomGestureDetector** (triggers) → **ZoomableView** (public API)

---

## 🏗️ Architecture Overview

```
┌─────────────────────────────────────────────────────────┐
│                     ZoomableView                        │
│  (public API widget — composites all layers below)      │
│                                                         │
│  ┌───────────────────────────────────────────────────┐  │
│  │             ZoomGestureDetector                   │  │
│  │  (intercepts gestures → calls ZoomController)    │  │
│  │                                                   │  │
│  │  ┌─────────────────────────────────────────────┐ │  │
│  │  │               PhotoView                     │ │  │
│  │  │   (rendering only — disableGestures: true)  │ │  │
│  │  └─────────────────────────────────────────────┘ │  │
│  └───────────────────────────────────────────────────┘  │
│                                                         │
│  ZoomController  ←  ZoomState (pure value object)       │
│  (ChangeNotifier — owns PhotoViewController)            │
└─────────────────────────────────────────────────────────┘
```

### Layer Responsibilities

| Layer                 | File                         | Responsibility                                                |
| --------------------- | ---------------------------- | ------------------------------------------------------------- |
| `ZoomState`           | `zoom_state.dart`            | Pure value object — scale, focal point, level index           |
| `ZoomController`      | `zoom_controller.dart`       | ChangeNotifier — zoom executioner, owns `PhotoViewController` |
| `ZoomGestureDetector` | `zoom_gesture_detector.dart` | Captures all 5 gesture triggers, calls controller             |
| `ZoomableView`        | `zoomable_view.dart`         | Primary public API widget                                     |
| `ZoomableImage`       | `zoomable_image.dart`        | Backwards-compat shim → delegates to `ZoomableView`           |

---

## 📦 ZoomState — Pure Value Object

`lib/design/zoom/zoom_state.dart`

ZoomState holds all zoom parameters as an immutable value object. No Flutter framework dependencies beyond `painting.dart`. Can be constructed, compared, and tested in pure Dart.

```dart
class ZoomState {
  final double scale;           // current zoom level (1.0 = fit-to-screen)
  final Offset focalPoint;      // local widget coordinates
  final double minScale;        // default: 0.8
  final double maxScale;        // default: 5.0
  final List<double> levels;    // named zoom levels, default: [1.0, 2.0, 4.0]
  final int currentLevelIndex;  // -1 = not at a named level
}
```

**Key methods:**

| Method                                       | What it does                                           |
| -------------------------------------------- | ------------------------------------------------------ |
| `applyDelta({delta, focalPoint})`            | Returns new state with scale changed by delta, clamped |
| `advanceLevel({focalPoint})`                 | Returns new state at next named level (wraps around)   |
| `resetToFit()`                               | Returns new state at level 0 (scale = levels[0] = 1.0) |
| `fitRectangle({contentRect, containerSize})` | Returns new state scaled to show given rect            |
| `clampScale(value)`                          | Clamps a scale value to [minScale, maxScale]           |
| `nextLevelIndex`                             | Index of the next level in the cycle                   |

---

## ⚙️ ZoomController — The Zoom Executioner

`lib/design/zoom/zoom_controller.dart`

`ZoomController` is a `ChangeNotifier`. It owns a `PhotoViewController` and a `ZoomState`. Callers tell it *what to do* (zoom by delta, cycle level, fit rectangle) — the controller decides *how* and applies it to both state and the `PhotoViewController`.

```dart
class ZoomController extends ChangeNotifier {
  ZoomState get state;
  double get scale;  // convenience getter

  void zoomByDelta({required double delta, required Offset focalPoint});
  void cycleLevel({required Offset focalPoint});
  void fitRectangle({required Rect contentRect, required Size containerSize});
  void zoomOutByFactor({required double factor, required Offset focalPoint});
  void reset();
}
```

**Lifecycle**: Owns and disposes `PhotoViewController`. `StreamSubscription` on `outputStateStream` is cancelled in `dispose()` to prevent post-dispose callbacks.

**External controller pattern** (used by `panorama_with_pois.dart`):

```dart
class _PanoramaState extends State<Panorama> {
  late final ZoomController _zoomController;

  @override
  void initState() {
    super.initState();
    _zoomController = ZoomController();
    _zoomController.addListener(_onZoomChanged);
  }

  @override
  void dispose() {
    _zoomController.dispose();
    super.dispose();
  }

  Widget build(BuildContext context) => ZoomableView(
    imageProvider: ...,
    controller: _zoomController,  // external — caller owns lifecycle
  );
}
```

**Internal controller pattern** (auto-created, no external access needed):

```dart
ZoomableView(
  imageProvider: AssetImage('assets/images/map.jpg'),
  // No controller — ZoomableView creates and manages it internally
)
```

### @visibleForTesting Statics (pure math, no side effects)

| Static                                                                 | Purpose                        |
| ---------------------------------------------------------------------- | ------------------------------ |
| `computeScrollScale({currentScale, delta, sensitivity, min, max})`     | Ctrl+scroll new scale          |
| `computePinchScale({currentScale, gestureScale, dampening})`           | Pinch new scale (70% dampened) |
| `computeNextLevelIndex({currentIndex, levels})`                        | Next index in level cycle      |
| `computeFitRectangleScale({contentRect, containerSize, currentScale})` | Scale to show a rect           |

---

## 🖱️ ZoomGestureDetector — All 5 Gesture Triggers

`lib/design/zoom/zoom_gesture_detector.dart`

Wraps a child widget. Intercepts all zoom-relevant gestures and translates them to `ZoomController` calls. The child widget sees no gesture events.

### Gesture Table

| Trigger                          | Detection                                                            | Action                                                    |
| -------------------------------- | -------------------------------------------------------------------- | --------------------------------------------------------- |
| **Ctrl + Mouse Scroll**          | `Listener.onPointerSignal` with `HardwareKeyboard` Ctrl check        | `controller.zoomByDelta()` at scroll focal point          |
| **Trackpad pinch**               | `Listener.onPointerSignal` with `kind == PointerDeviceKind.trackpad` | `controller.zoomByDelta()` from trackpad scale event      |
| **2-finger touch pinch**         | `GestureDetector.onScaleUpdate` with `pointerCount >= 2`             | `controller.zoomByDelta()` with 70% dampening             |
| **Double-tap**                   | `GestureDetector.onDoubleTapDown` + `onDoubleTap`                    | `controller.cycleLevel()` — advances through named levels |
| **Rectangle drag (right-click)** | `Listener.onPointerDown/Move/Up` with right button                   | `controller.fitRectangle()` to fit selected area          |
| **Left-drag**                    | `Listener.onPointerDown/Move/Up` with left button + drag threshold   | `controller.zoomOutByFactor(factor: 0.7)` — zoom out 30%  |

### Plain Scroll (NOT zooming)

A plain mouse scroll wheel (no Ctrl) does **not** zoom. The `Listener.onPointerSignal` handler checks `!_isCtrlOrMetaPressed && !isNativeTrackpad` and returns early. This lets scroll events fall through to the page scrollbar or parent scrollable.

### Constants

```dart
const double _kScrollSensitivity = 0.08;  // Ctrl+scroll zoom speed
const double _kPinchDampening = 0.7;      // Pinch gesture dampening (70%)
```

### Rectangle Selection Overlay

During a right-click drag, a `_RectSelectionPainter` overlay renders:
- **Dimmed background** (50% black) outside the selection
- **Clear rectangle** showing the selected area
- **White border** with 2px stroke

---

## 🖼️ ZoomableView — Primary Public API

`lib/design/zoom/zoomable_view.dart`

```dart
ZoomableView(
  imageProvider: AssetImage('assets/images/panorama.jpg'),
  // --- optional ---
  controller: _myController,       // external controller (caller owns lifecycle)
  levels: const [1.0, 2.0, 4.0],  // named zoom levels for double-tap cycling
  minScale: 0.8,
  maxScale: 5.0,
  backgroundColor: Colors.black,
  onScaleChanged: (scale) { },     // callback on every scale change
  enableRectangleDrag: true,       // enable right-click rectangle selection
  loadingBuilder: (ctx, event) => CircularProgressIndicator(),
  errorBuilder: (ctx, err, stack) => Icon(Icons.error),
)
```

**How it works internally:**
1. If `controller == null`, creates an internal `ZoomController` in `initState` and disposes it in `dispose`
2. Wraps `PhotoView` in `ZoomGestureDetector`, passing the controller
3. Uses `ListenableBuilder` on the controller so only `PhotoView` rebuilds on scale changes
4. `PhotoView` runs with `disableGestures: true` — all gesture handling is in `ZoomGestureDetector`

---

## 🔄 ZoomableImage — Backwards-Compatible Shim

`lib/design/zoom/zoomable_image.dart`

The original `ZoomableImage` API is preserved as a thin shim delegating to `ZoomableView` + `ZoomController`. All callers and tests continue to work without changes.

```dart
// Original API still works:
ZoomableImage(
  imageProvider: AssetImage('assets/images/panorama.jpg'),
  minScale: 0.8,
  maxScale: 5.0,
  backgroundColor: Colors.black,
  scrollSensitivity: 0.05,
  onScaleChanged: (scale) { },
  loadingBuilder: ...,
  errorBuilder: ...,
)
```

**@visibleForTesting statics** (preserved for existing 24 tests):

```dart
ZoomableImage.shouldZoomForEvent({
  required bool isCtrlOrMetaPressed,
  required PointerDeviceKind kind,
}) → bool

ZoomableImage.computeNewScale({
  required double currentScale,
  required double scrollDeltaDy,
  double scrollSensitivity = 0.05,
  double minScale = 0.8,
  double maxScale = 5.0,
}) → double
```

---

## 🎯 Named Zoom Levels (Double-Tap Cycle)

The default `levels` list drives the double-tap cycle:

| Step         | Scale | Description             |
| ------------ | ----- | ----------------------- |
| 0            | `1.0` | Fit to screen (default) |
| 1            | `2.0` | 2× zoom                 |
| 2            | `4.0` | 4× zoom                 |
| → wraps to 0 | `1.0` | Back to fit             |

Double-tapping always advances to the **next** level. The tap focal point is used as the zoom center so the tapped area stays visible.

---

## 🔌 Design System Exports

`lib/design/design_system.dart`

```dart
export '../../design/zoom/zoom/zoom_state.dart';
export '../../design/zoom/zoom/zoom_controller.dart';
export '../../design/zoom/zoom/zoom_gesture_detector.dart';
export '../../design/zoom/zoom/zoomable_view.dart';
export '../../design/zoom/zoom/zoomable_image.dart'; // legacy shim
```

---

## ✅ Test Coverage

| Test File                   | Tests   | Coverage                                                                                                                                                                          |
| --------------------------- | ------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `zoom_state_test.dart`      | 36      | ZoomState: defaults, copyWith, clampScale, applyDelta, advanceLevel, resetToFit, fitRectangle, nextLevelIndex, equality, hashCode                                                 |
| `zoom_controller_test.dart` | 54      | Statics: computeScrollScale, computePinchScale, computeNextLevelIndex, computeFitRectangleScale. Instance: zoomByDelta, cycleLevel, fitRectangle, zoomOutByFactor, reset, dispose |
| `zoomable_view_test.dart`   | 34      | Smoke, plain scroll (no zoom), Ctrl+scroll, trackpad, external controller, pinch, onScaleChanged callback                                                                         |
| `zoom_widget_test.dart`     | 24      | ZoomableImage shim — shouldZoomForEvent, computeNewScale, scroll behavior                                                                                                         |
| **Total**                   | **148** |                                                                                                                                                                                   |

Run all zoom tests:
```
flutter test lib/design/zoom/test/ --reporter compact
```

---

## 🧪 Manual Test Checklist (Iteration 7)

See `lib/testing/test_tasks_floating.dart` for the in-app floating panel.

- [ ] **Step 6** — Plain scroll does NOT zoom (page scrolls or nothing)
- [ ] **Steps 7–9** — Ctrl+scroll zooms in/out at the mouse focal point
- [ ] **Steps 10–11** — Trackpad two-finger pinch zooms
- [ ] **Steps 12–14** — Double-tap cycles: fit → 2× → 4× → fit
- [ ] **Steps 15–16** — Right-click drag selects rectangle → zoom to fit selection
- [ ] **Step 17** — Left-drag → zoom out 30%
- [ ] **Steps 18–19** — Theme toggle still works

---

## ⚠️ Key Implementation Notes

### Why `disableGestures: true` on PhotoView

Without this flag, `PhotoView` handles all pointer events — including plain mouse scroll — and applies its own zoom/pan logic. This conflicts with `ZoomGestureDetector`. The flag ensures `PhotoView` is rendering-only and `ZoomGestureDetector` is the single source of gesture truth.

### Why Ctrl+Scroll Works on Chrome

`web/index.html` registers a JavaScript `wheel` event listener with `{ passive: false }` and calls `event.preventDefault()` when `ctrlKey` is true. This prevents Chrome from triggering its native page zoom. Flutter then receives the event as a `PointerScrollEvent`.

### Pinch Dampening

Raw pinch `gestureScale` values cause overly sensitive zoom. The dampening formula is:

```
dampened = 1.0 + (gestureScale - 1.0) * 0.7
```

This makes the scale change 70% of what the raw gesture would produce, giving a smoother feel.

### StreamSubscription Lifecycle

`ZoomController` subscribes to `PhotoViewController.outputStateStream` to keep `ZoomState.scale` in sync with changes made directly to `PhotoViewController`. The subscription is stored as a field and `cancel()`-ed in `dispose()` before `_photoViewController.dispose()`. This prevents the async callback from firing after the controller is disposed.
