# Zoom Features Documentation

We implement a **hybrid zoom strategy** that provides three distinct zoom mechanisms, each optimized for its specific use case. 


## 📱 Three Zoom Types

### Why Three Zoom Types?

**Browser Zoom (Ctrl+/-):**
- ✅ Universal expectation - users know Ctrl+/- works everywhere
- ✅ Accessibility requirement - WCAG compliance
- ✅ Zero code needed - browser handles it
- ✅ Works offline - no JavaScript required

**Transform Zoom (Ctrl+Scroll):**
- ✅ Quick inspection - fast zoom without reorganizing layout
- ✅ Familiar pattern - like Google Maps, PDF viewers
- ✅ Professional feel - smooth, controlled
- ✅ Complementary - doesn't replace browser zoom

**PhotoView Zoom:**
- ✅ Content-focused - only what needs zooming
- ✅ Best performance - single image, not entire DOM
- ✅ Rich gestures - pan, pinch, double-tap (configurable)
- ✅ Mobile-optimized - touch-first design









### 1. Browser-Native Zoom (Global UI Zoom)

**What it does:**  
Zooms the entire page, reorganizing layout based on zoom level.

**Mechanism:**
- HTML viewport meta tag configuration
- Browser handles all zoom logic
- No custom Flutter code required

**User Actions:**
- **Desktop**: `Ctrl + +` / `Ctrl + -` / `Ctrl + Mouse Wheel`
- **Mobile**: Pinch gestures (two fingers)
- **Desktop (alternative)**: Browser menu → Zoom

**Configuration:**
```html
<!-- web/index.html -->
<meta name="viewport" 
  content="width=device-width, 
           initial-scale=1.0, 
           minimum-scale=0.3,   <!-- 30% zoom out -->
           maximum-scale=3.0,    <!-- 300% zoom in -->
           user-scalable=yes">
```

**What Happens:**
- Layout **reorganizes** (responsive breakpoints trigger)
- At 50% zoom: Desktop layout might switch to tablet layout
- At 150% zoom: Tablet layout might switch to mobile layout
- ScrollController, navigation, all widgets adapt automatically









### 2. Transform Zoom (Page Zoom without Reorganization)

**What it does:**  
Zooms the entire page using `Transform.scale`, preserving layout structure.

**Mechanism:**
- Custom `PinchZoomWrapper` widget wraps the app layout
- Uses Flutter's `Listener` to detect pointer events
- Applies `Transform.scale` to the entire Scaffold
- **Directional snap** to default zoom (1.0)

**User Actions:**
- **Desktop**: `Ctrl + Scroll` (mouse wheel with Ctrl key)
- **Mobile/Trackpad**: Pinch gestures (two-finger zoom)

**Implementation:**
```dart
// lib/layout/widgets/main_layout.dart
PinchZoomWrapper(
  child: Scaffold(
    // ... entire app layout
  ),
)
```

**Component:**
```dart
// lib/design/zoom/pinch_zoom_wrapper.dart
class PinchZoomWrapper extends StatefulWidget {
  final Widget child;
  final double minScale;        // Default: 0.3 (30%)
  final double maxScale;        // Default: 3.0 (300%)
  final double snapThreshold;   // Default: 0.1 (10%)
}
```

**Zoom Range:**
- **Minimum**: 0.3 (30%)
- **Default**: 1.0 (100%)
- **Maximum**: 3.0 (300%)

**Smart Snap to Default:**
- **Snap threshold**: 10% (0.9 - 1.1 range)
- **Directional logic**: Only snaps when **moving towards** 1.0
- **Never snaps when moving away**: Prevents "magnetic trap" feeling
- **How it works**:
  ```dart
  // If zooming from 1.05 → 1.03 (towards 1.0): Snaps to 1.0
  // If zooming from 0.99 → 0.97 (away from 1.0): No snap, smooth zoom
  ```

**What Happens:**
- Layout **does NOT reorganize** (no breakpoint changes)
- Everything scales proportionally
- Scrollbars, navigation, content - all scaled together
- Like zooming an image or PDF

**Event Detection:**
```dart
// Detects _TransformedPointerScaleEvent (Flutter Web's Ctrl+Scroll)
if (event.toString().contains('_TransformedPointerScaleEvent')) {
  // Apply zoom transformation
}
```

**Files Involved:**
- `lib/design/zoom/pinch_zoom_wrapper.dart` - Component implementation
- `lib/layout/widgets/main_layout.dart` - Integration (wraps Scaffold)
- `lib/design/design_system.dart` - Export for convenient access

**Why Transform Instead of InteractiveViewer:**
- InteractiveViewer causes `BoxConstraints(unconstrained)` errors with MaterialApp
- Transform.scale is simpler and more reliable
- No infinite layout constraint issues

---









### 3. Image/Content-Specific Zoom (ZoomableImage)

**What it does:**  
Provides pinch-to-zoom for specific images (panoramas, galleries, charts) with desktop Ctrl+Scroll support.

**Mechanism:**
- Reusable `ZoomableImage` wrapper component
- Uses `PhotoView` package internally
- Adds Ctrl+Scroll support for desktop
- Tracks zoom/pan transformations

**User Actions:**
- **All platforms**: Pinch gestures (two fingers)
- **Desktop**: `Ctrl + Scroll` (when hovering over image)
- **Trackpad**: Two-finger pinch
- **Touch**: Drag to pan when zoomed

**Simple Usage:**
```dart
ZoomableImage(
  imageProvider: AssetImage('assets/images/panorama_full.jpg'),
)
```

**Advanced Usage:**
```dart
ZoomableImage(
  imageProvider: NetworkImage('https://example.com/image.jpg'),
  minScale: 0.8,
  maxScale: 5.0,
  backgroundColor: Colors.grey.shade900,
  scrollSensitivity: 0.1,  // More sensitive zoom
  onScaleChanged: (scale) => print('Zoom: ${scale}x'),
)
```

**Configuration:**
- `minScale` - Minimum zoom (default: 0.8)
- `maxScale` - Maximum zoom (default: 5.0)
- `backgroundColor` - Background color (default: black)
- `scrollSensitivity` - Zoom speed (default: 0.05 = 5% per scroll)
- `onScaleChanged` - Callback when zoom changes
- `loadingBuilder` - Custom loading widget
- `errorBuilder` - Custom error widget

**What Happens:**
- Only the **image** zooms (page stays static)
- Smooth scroll/pinch zoom interaction
- Pan gestures enabled when zoomed in
- Loading indicator while image loads
- Error handling if image fails

**Files Involved:**
- `lib/design/zoom/zoomable_image.dart` - Reusable component
- `lib/design/design_system.dart` - Export
- Dependencies: `package:photo_view`

**Why Reusable Component?**

✅ **Advantages:**
1. **DRY** - No code duplication
2. **Consistency** - Same zoom behavior everywhere
3. **Maintainable** - Fix bugs in one place
4. **Configurable** - Easy per-use-case customization

❌ **Alternative (not recommended):**
- Inline `PhotoView` + `Listener` everywhere
- Repeating Ctrl+Scroll logic
- Hard to update globally

**When to use:**
- ✅ Panorama viewer (current use)
- ✅ Image galleries
- ✅ Charts/diagrams
- ✅ Maps
- ⚠️ Use raw PhotoView only for highly custom zoom logic

---













## 🐛 Common Issues & Solutions

### Issue: Ctrl+Scroll Doesn't Work

**Symptoms:**
- Ctrl+Scroll zooms browser instead of app
- Or Ctrl+Scroll does nothing

**Cause:**
- Browser intercepts Ctrl+Scroll before Flutter receives it
- Event priority: Browser > OS > Flutter

**Solution:**
- This is **expected behavior** for Browser Zoom (Type 1)
- Transform Zoom (Type 2) intentionally uses a different event
- On Flutter Web, listen for `_TransformedPointerScaleEvent`

**Code:**
```dart
if (event.toString().contains('_TransformedPointerScaleEvent')) {
  // This is the Ctrl+Scroll event on Flutter Web
}
```

### Issue: Pinch Gesture Conflicts

**Symptoms:**
- Pinch zooms both page AND image
- Nested zoom components interfere

**Solution:**
- Use `GestureDetector` with `behavior: HitTestBehavior.opaque`
- Stop event propagation in child component
- Or disable parent zoom when child is active

**Example:**
```dart
GestureDetector(
  behavior: HitTestBehavior.opaque,
  onScaleStart: (details) {
    // Stop propagation to parent PinchZoomWrapper
  },
  child: PhotoView(...),
)
```

### Issue: Zoom Stuck at 1.0

**Symptoms:**
- Can't zoom past 1.0, snaps back immediately
- Feels "trapped" at default zoom

**Cause:**
- Old snap logic checked threshold without direction
- Any zoom within threshold snapped back

**Solution:**
- Implemented **directional snap** (see above)
- Only snaps when approaching 1.0, not leaving

**Verify fix:**
```dart
// Check PinchZoomWrapper._applySnapToDefault
// Should have "movingTowards1" logic
```

### Issue: Layout Breaks at High Zoom

**Symptoms:**
- Text overflows at 200%+ zoom
- Fixed-height containers cut off content

**Cause:**
- Hard-coded dimensions don't account for text scaling
- Fixed heights: `SizedBox(height: 48)`

**Solution:**
✅ Use flexible layouts:
```dart
Column(
  children: [
    Text('Hello'),  // Expands naturally
    Expanded(child: content),
  ],
)
```

❌ Don't use:
```dart
SizedBox(
  height: 48,  // Breaks with text scaling
  child: Text('Hello'),
)
```

### Issue: PhotoView Performance

**Symptoms:**
- Laggy zoom/pan on large images
- High memory usage

**Cause:**
- Loading full-resolution images without optimization
- No image caching

**Solution:**
- Use `CachedNetworkImage` for remote images
- Implement progressive loading (low-res → high-res)
- Limit `maxScale` to reasonable values (3.0-5.0)

```dart
PhotoView(
  maxScale: PhotoViewComputedScale.covered * 3.0, // Not * 10.0
  enableRotation: false,  // Disable if not needed
  gaplessPlayback: true,  // Smooth transitions
)
```



















---

## 📋 Testing Checklist

### Browser Zoom Testing

- [ ] **Desktop - Chrome**
  - [ ] Ctrl + `+` zooms in
  - [ ] Ctrl + `-` zooms out
  - [ ] Ctrl + `0` resets to 100%
  - [ ] Layout reorganizes at 50%, 150%, 200%
  - [ ] All breakpoints work correctly

- [ ] **Desktop - Firefox**
  - [ ] Same as Chrome

- [ ] **Desktop - Safari**
  - [ ] Cmd + `+` / Cmd + `-` works

- [ ] **Mobile - Safari**
  - [ ] Pinch to zoom works
  - [ ] Double-tap zoom disabled (use pinch only)
  - [ ] Viewport meta tag respected

- [ ] **Mobile - Chrome**
  - [ ] Same as mobile Safari

### Transform Zoom Testing

- [ ] **Desktop - Mouse Wheel**
  - [ ] Ctrl + Scroll zooms in/out
  - [ ] Regular scroll (no Ctrl) scrolls page
  - [ ] Smooth zoom without jank
  - [ ] Snap to 1.0 works when approaching

- [ ] **Desktop - Trackpad**
  - [ ] Pinch gesture zooms
  - [ ] Two-finger scroll without Ctrl scrolls page
  - [ ] Ctrl + two-finger scroll zooms

- [ ] **Snap Behavior**
  - [ ] Zooming from 1.0 → 0.9: No snap (smooth)
  - [ ] Zooming from 0.9 → 1.05: Snaps to 1.0
  - [ ] Zooming from 1.1 → 0.95: Snaps to 1.0
  - [ ] Zooming from 1.15 → 1.2: No snap (moving away)


### Accessibility Testing

- [ ] **Text Scaling**
  - [ ] 1.0x: Normal text
  - [ ] 1.3x: Text scales, layout adapts
  - [ ] 1.5x: No text overflow
  - [ ] 2.0x: All content readable

- [ ] **Zoom Accessibility**
  - [ ] Can zoom to 200% minimum (browser zoom)
  - [ ] Can zoom to 300% maximum
  - [ ] All interactive elements remain clickable
  - [ ] No content hidden at high zoom

- [ ] **Keyboard Navigation**
  - [ ] Tab through interactive elements
  - [ ] Focus indicators visible at all zoom levels

### Cross-Platform Testing

- [ ] **Flutter Web**
  - [ ] All zoom types work
  - [ ] No console errors
  - [ ] Viewport meta tag applied

- [ ] **Flutter Desktop (Windows)**
  - [ ] Transform zoom works
  - [ ] PhotoView works
  - [ ] (Browser zoom N/A)

- [ ] **Flutter Desktop (macOS)**
  - [ ] Same as Windows

- [ ] **Flutter Desktop (Linux)**
  - [ ] Same as Windows

- [ ] **Flutter Mobile (iOS)**
  - [ ] Browser zoom works (Safari)
  - [ ] PhotoView works
  - [ ] Transform zoom via pinch

- [ ] **Flutter Mobile (Android)**
  - [ ] Same as iOS

---

