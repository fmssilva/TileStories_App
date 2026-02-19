# 🏗️ Layout & Navigation System - Consolidation & Reorganization Plan

**Created**: February 16, 2026  
**Project**: TileStories App  
**Purpose**: Clean up duplicated code, establish clear architecture, and implement best practices for responsive design

---

## 📁 Current Structure Analysis

### **lib/layout/** (10 files)

```
lib/layout/
├── layout.dart                          # Barrel file (public API)
└── widgets/
    ├── adaptive_navigation.dart         # 🔴 DUPLICATE - Adaptive nav tabs logic
    ├── app_footer.dart                  # Footer component
    ├── app_header.dart                  # 🔴 DUPLICATE - Header with nav, logo, icons
    ├── back_to_top_button.dart          # Floating back-to-top button
    ├── breadcrumbs.dart                 # Breadcrumb trail widget
    ├── icons_group.dart                 # Header icons (language, theme, hamburger)
    ├── main_layout.dart                 # 🔴 CONFLICT - Page wrapper with header/footer
    ├── mobile_menu.dart                 # 🔴 DUPLICATE - Mobile hamburger menu
    ├── mobile_menu_button.dart          # Hamburger icon button
    └── navigation_manager.dart          # 🔴 DUPLICATE - Navigation rendering logic
```

### **lib/navigation/** (30+ files)

```
lib/navigation/
├── adaptive_shell.dart                  # 🔴 NEW - Main shell with responsive nav
├── navigation.dart                      # Barrel file (public API)
├── README.md                            # Documentation
├── NAV_TODO.md                          # Implementation checklist
├── components/
│   ├── adaptive_app_bar.dart           # 🔴 NEW - Responsive app bar
│   ├── app_drawer.dart                 # 🔴 NEW - Mobile drawer
│   ├── bottom_nav_bar.dart             # 🔴 NEW - Mobile bottom nav
│   ├── desktop_sidebar.dart            # 🔴 NEW - Desktop sidebar
│   └── tablet_navigation_rail.dart     # 🔴 NEW - Tablet nav rail
├── config/
│   ├── navigation_config.dart          # ✅ KEEP - Centralized route config
│   └── router_config.dart              # ✅ KEEP - go_router setup
├── demo/
│   ├── demo_nav1_page.dart             # Demo pages for testing
│   ├── demo_nav1_child_a_page.dart
│   ├── demo_nav1_child_b_page.dart
│   ├── demo_nav1_child_c_page.dart
│   ├── demo_nav2_page.dart
│   ├── demo_nav3_page.dart
│   ├── demo_nav4_page.dart
│   └── demo_nav1_page.dart.backup      # 🗑️ DELETE - Backup file
├── extensions/
│   └── navigation_extensions.dart      # ✅ KEEP - Context extensions
├── models/
│   ├── nav_item.dart                   # ✅ KEEP - Navigation item model
│   ├── nav_item.freezed.dart           # Generated
│   ├── navigation_state.dart           # ✅ KEEP - History entry model
│   └── navigation_state.freezed.dart   # Generated
├── observers/
│   └── navigation_observer.dart        # ✅ KEEP - Route observer
├── providers/
│   └── navigation_providers.dart       # ✅ KEEP - Riverpod state
└── utils/
    └── navigation_helpers.dart         # ✅ KEEP - Helper functions
```

### **lib/design/branding/** (4 files)

```
lib/design/branding/
├── branding.dart                        # Barrel file
├── app_brand.dart                       # ✅ KEEP - Logo + Name component
├── app_logo.dart                        # ✅ KEEP - Logo widget
└── app_name.dart                        # ✅ KEEP - App name widget
```

---

## 🔍 Duplication & Conflict Analysis

### **Critical Issues**

| Issue                        | Files Involved                                                          | Problem                                                      | Impact                                              |
| ---------------------------- | ----------------------------------------------------------------------- | ------------------------------------------------------------ | --------------------------------------------------- |
| **Dual Navigation Systems**  | `adaptive_shell.dart` vs `app_header.dart` + `adaptive_navigation.dart` | Two complete navigation implementations fighting for control | 🔴 **HIGH** - Routing conflicts, inconsistent UX     |
| **Duplicate Nav Logic**      | `adaptive_navigation.dart` vs `navigation_manager.dart`                 | Same tab rendering logic in two places                       | 🟡 **MEDIUM** - Code duplication, maintenance burden |
| **Layout vs Shell Conflict** | `main_layout.dart` vs `adaptive_shell.dart`                             | Both trying to wrap pages with header/footer/nav             | 🔴 **HIGH** - Structural conflict in router          |
| **Mobile Menu Duplication**  | `mobile_menu.dart` vs `app_drawer.dart`                                 | Two different mobile menu implementations                    | 🟡 **MEDIUM** - Inconsistent mobile UX               |
| **App Bar Duplication**      | `app_header.dart` vs `adaptive_app_bar.dart`                            | Two header implementations                                   | 🔴 **HIGH** - Visual inconsistency                   |

### **Architecture Problems**

1. **No Clear Separation of Concerns**
   - Layout widgets handling navigation logic
   - Navigation widgets handling layout logic
   - Unclear responsibility boundaries

2. **Two Routing Paradigms**
   - Old: `MainLayout` wrapping each route individually
   - New: `AdaptiveShell` via ShellRoute wrapping all routes
   - **Cannot coexist** - router can only have one wrapper

3. **Inconsistent Responsive Strategy**
   - Old: `adaptive_navigation.dart` calculates tab/hamburger mode
   - New: `adaptive_shell.dart` uses breakpoint-based if/else
   - Different approaches, different breakpoints

4. **Scattered Navigation Components**
   - Navigation tabs in `lib/layout/widgets/`
   - Navigation shell in `lib/navigation/`
   - No clear module boundaries

---

## 🎯 Strategic Decision: Best Practices Research

### **Industry Standards (2026)**

#### **Material Design 3 Guidance**
- **Mobile (<600dp)**: Bottom navigation bar (3-5 destinations) + Navigation drawer
- **Tablet (600-840dp)**: Navigation rail or Responsive drawer
- **Desktop (>840dp)**: Navigation drawer (persistent) or Navigation rail
- **Recommendation**: Adaptive components that switch based on window size class

#### **Flutter Best Practices**
- **ShellRoute Pattern**: ✅ **RECOMMENDED** for persistent navigation
- **Responsive Design**: Use `MediaQuery` + breakpoints, not device detection
- **State Management**: Centralized navigation state (Riverpod/Provider)
- **Component Composition**: Small, single-purpose widgets
- **Separation of Concerns**: Layout ≠ Navigation ≠ Business Logic

#### **Cross-Platform Considerations**

**For Universal Apps (Web + Mobile + Desktop):**
- ✅ **DO**: Build responsive system that adapts to ANY screen size
- ✅ **DO**: Design mobile-first, enhance for larger screens
- ✅ **DO**: Use platform-agnostic Material Design components
- ✅ **DO**: Test across breakpoints, not devices
- ❌ **DON'T**: Build separate codebases for web vs mobile
- ❌ **DON'T**: Use `Platform.isAndroid` - use screen size instead

**When to Consider Platform-Specific:**
- Native platform conventions (iOS back swipe, Android back button)
- Platform-specific features (Face ID, NFC)
- Platform-specific performance optimizations
- **NOT for layout** - layout should be responsive, not platform-specific

#### **Screen Orientation Best Practices**

**Portrait vs Landscape:**
- **Mobile Portrait**: Bottom nav + drawer (primary pattern)
- **Mobile Landscape**: Navigation rail (more horizontal space)
- **Tablet Portrait**: Navigation rail or bottom nav (user preference)
- **Tablet Landscape**: Navigation rail or sidebar (persistent)
- **Desktop**: Always sidebar or top nav (orientation less relevant)

**Implementation Strategy:**
- Use `MediaQuery.of(context).orientation` sparingly
- Focus on **screen width**, not orientation
- A landscape phone (667x375) ≠ portrait tablet (768x1024)
- **Width-based breakpoints > Orientation detection**

#### **Page-Specific Layout Variations**

**When Different Pages Need Different Layouts:**

1. **Full-Screen Experiences** (Maps, AR, Media Players)
   - Hide all navigation chrome
   - Provide floating action buttons or gestures
   - Example: Google Maps, YouTube player

2. **Immersive Experiences** (Image galleries, Stories)
   - Minimal UI, auto-hide navigation
   - Swipe-based navigation
   - Example: Instagram Stories

3. **Standard Pages** (Lists, Details, Forms)
   - Full navigation visible
   - Persistent header/sidebar/bottom nav
   - Example: Most app pages

**Implementation Approaches:**

**Option A: Route-Level Configuration** ✅ **RECOMMENDED**
```dart
// In navigation_config.dart
NavItem(
  path: '/ar-viewer',
  metadata: NavMetadata(
    layoutMode: LayoutMode.fullscreen, // No nav chrome
  ),
)

NavItem(
  path: '/explore',
  metadata: NavMetadata(
    layoutMode: LayoutMode.standard, // Full navigation
  ),
)
```

**Option B: Page-Level Control**
```dart
// Pages can request layout modes
class ARViewerPage extends StatelessWidget {
  static const layoutMode = LayoutMode.fullscreen;
}
```

**Option C: Global Layout State** ⚠️ **USE SPARINGLY**
```dart
// Provider for dynamic layout changes
final layoutModeProvider = StateProvider<LayoutMode>(...);

// Pages can change layout at runtime
ref.read(layoutModeProvider.notifier).state = LayoutMode.immersive;
```

---

## 🎨 Proposed Architecture

### **Core Principle: Separation of Concerns**

```
┌─────────────────────────────────────────────────────────────┐
│                     APP ARCHITECTURE                         │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  NAVIGATION LAYER (lib/navigation/)                 │   │
│  │  Responsibility: Routing, navigation state, routes   │   │
│  ├─────────────────────────────────────────────────────┤   │
│  │  - config/                                           │   │
│  │    - navigation_config.dart  (routes definition)    │   │
│  │    - router_config.dart      (go_router setup)      │   │
│  │  - models/                                           │   │
│  │    - nav_item.dart           (route models)         │   │
│  │  - providers/                                        │   │
│  │    - navigation_providers.dart (nav state)          │   │
│  │  - observers/                                        │   │
│  │    - navigation_observer.dart (route tracking)      │   │
│  │  - utils/                                            │   │
│  │    - navigation_helpers.dart (utilities)            │   │
│  └─────────────────────────────────────────────────────┘   │
│                             ↓                                │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  LAYOUT LAYER (lib/layout/)                         │   │
│  │  Responsibility: Page structure, adaptive UI        │   │
│  ├─────────────────────────────────────────────────────┤   │
│  │  - shells/                    (NEW)                 │   │
│  │    - adaptive_shell.dart     (main layout shell)    │   │
│  │    - fullscreen_shell.dart   (no nav shell)         │   │
│  │  - components/                (RENAMED from widgets)│   │
│  │    - headers/                                        │   │
│  │      - adaptive_app_bar.dart                        │   │
│  │      - header_icons_group.dart                      │   │
│  │    - navigation/              (NEW)                 │   │
│  │      - bottom_nav_bar.dart                          │   │
│  │      - navigation_rail.dart                         │   │
│  │      - sidebar.dart                                 │   │
│  │      - drawer.dart                                  │   │
│  │    - chrome/                  (NEW)                 │   │
│  │      - breadcrumbs.dart                             │   │
│  │      - back_to_top_button.dart                      │   │
│  │      - footer.dart                                  │   │
│  │  - models/                    (NEW)                 │   │
│  │    - layout_mode.dart         (layout config)       │   │
│  │  - providers/                 (NEW)                 │   │
│  │    - layout_providers.dart    (layout state)        │   │
│  └─────────────────────────────────────────────────────┘   │
│                             ↓                                │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  PAGE LAYER (lib/domains/)                          │   │
│  │  Responsibility: Business logic, page content       │   │
│  ├─────────────────────────────────────────────────────┤   │
│  │  - home/pages/home_page.dart                        │   │
│  │  - panorama/pages/panorama_page.dart                │   │
│  │  - auth/pages/login_page.dart                       │   │
│  │  Each page focuses ONLY on its content              │   │
│  │  No layout/navigation logic in pages                │   │
│  └─────────────────────────────────────────────────────┘   │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

### **Clear Responsibilities**

| Layer          | Responsible For                                                                            | NOT Responsible For                                      |
| -------------- | ------------------------------------------------------------------------------------------ | -------------------------------------------------------- |
| **Navigation** | Route definitions, navigation state, URL routing, route guards                             | How nav looks, where nav appears, layout structure       |
| **Layout**     | Page structure (header/body/footer), responsive navigation UI placement, screen adaptation | Business logic, page content, routing decisions          |
| **Pages**      | Content, domain logic, user interactions                                                   | Navigation structure, layout decisions, responsive logic |

---

## 🏗️ Proposed Structure

### **New Folder Organization**

```
lib/
├── navigation/                          # 🎯 NAVIGATION LOGIC
│   ├── config/                          # Route definitions
│   │   ├── navigation_config.dart       # ✅ KEEP - Single source of truth
│   │   └── router_config.dart           # ✅ KEEP - go_router setup
│   ├── models/                          # Navigation data structures
│   │   ├── nav_item.dart                # ✅ KEEP
│   │   └── navigation_state.dart        # ✅ KEEP
│   ├── providers/                       # Navigation state
│   │   └── navigation_providers.dart    # ✅ KEEP
│   ├── observers/                       # Route tracking
│   │   └── navigation_observer.dart     # ✅ KEEP
│   ├── utils/                           # Helper functions
│   │   └── navigation_helpers.dart      # ✅ KEEP
│   ├── extensions/                      # Context extensions
│   │   └── navigation_extensions.dart   # ✅ KEEP
│   └── navigation.dart                  # ✅ KEEP - Barrel file
│
├── layout/                              # 🎨 LAYOUT & UI STRUCTURE
│   ├── shells/                          # 🆕 Layout shells
│   │   ├── adaptive_shell.dart          # Main responsive shell
│   │   ├── fullscreen_shell.dart        # Full-screen (no nav)
│   │   └── minimal_shell.dart           # Minimal chrome (floating button)
│   ├── components/                      # 🆕 RENAMED from widgets/
│   │   ├── headers/                     # 🆕 Header components
│   │   │   ├── adaptive_app_bar.dart    # Responsive app bar
│   │   │   └── header_icons_group.dart  # Language, theme, etc.
│   │   ├── navigation/                  # 🆕 Navigation UI components
│   │   │   ├── bottom_nav_bar.dart      # Mobile bottom nav
│   │   │   ├── navigation_rail.dart     # Tablet nav rail
│   │   │   ├── sidebar.dart             # Desktop sidebar
│   │   │   └── drawer.dart              # Mobile drawer
│   │   └── chrome/                      # 🆕 Page chrome elements
│   │       ├── breadcrumbs.dart         # Breadcrumb trail
│   │       ├── back_to_top_button.dart  # Floating button
│   │       └── footer.dart              # Page footer
│   ├── models/                          # 🆕 Layout configuration
│   │   └── layout_mode.dart             # Layout mode enum & config
│   ├── providers/                       # 🆕 Layout state
│   │   └── layout_providers.dart        # Current layout mode, etc.
│   └── layout.dart                      # ✅ KEEP - Barrel file
│
└── design/                              # 🎨 DESIGN SYSTEM (unchanged)
    └── branding/
        ├── app_brand.dart               # ✅ KEEP - Logo + Name
        ├── app_logo.dart                # ✅ KEEP
        └── app_name.dart                # ✅ KEEP
```

---

## 📋 Consolidation Plan

### **Phase 1: Create New Structure** 🟢 *Safe - No Breaking Changes*

#### **Step 1.1: Create Layout Models**

**File**: `lib/layout/models/layout_mode.dart`

```dart
/// Layout modes for different page types
enum LayoutMode {
  /// Standard layout with full navigation chrome
  /// - Header/AppBar visible
  /// - Bottom nav/Rail/Sidebar visible
  /// - Footer visible
  /// - Breadcrumbs visible
  standard,
  
  /// Minimal layout with reduced chrome
  /// - Header/AppBar visible
  /// - Navigation hidden
  /// - Footer hidden
  /// - Breadcrumbs hidden
  /// Use: Reading pages, focused content
  minimal,
  
  /// Fullscreen with no navigation chrome
  /// - No header
  /// - No navigation
  /// - No footer
  /// - No breadcrumbs
  /// Use: AR viewer, media players, immersive experiences
  fullscreen,
  
  /// Floating layout with floating action button
  /// - No persistent chrome
  /// - Floating menu button
  /// - Gesture-based navigation
  /// Use: Maps, galleries, stories
  floating,
}

/// Configuration for layout behavior
@freezed
class LayoutConfig with _$LayoutConfig {
  const factory LayoutConfig({
    required LayoutMode mode,
    
    /// Show breadcrumbs (if mode allows)
    @Default(true) bool showBreadcrumbs,
    
    /// Show footer (if mode allows)
    @Default(true) bool showFooter,
    
    /// Show back-to-top button (if mode allows)
    @Default(true) bool showBackToTop,
    
    /// Enable scroll restoration
    @Default(true) bool enableScrollRestoration,
    
    /// Constrain content width
    @Default(true) bool constrainWidth,
    
    /// Custom max width (overrides default)
    double? maxWidth,
    
    /// Custom background color
    Color? backgroundColor,
  }) = _LayoutConfig;
  
  /// Default standard layout
  const factory LayoutConfig.standard() = _LayoutConfigStandard;
  
  /// Default minimal layout
  const factory LayoutConfig.minimal() = _LayoutConfigMinimal;
  
  /// Default fullscreen layout
  const factory LayoutConfig.fullscreen() = _LayoutConfigFullscreen;
}
```

**Responsibility**: Define what layout modes exist and their configurations.

---

#### **Step 1.2: Create Layout Providers**

**File**: `lib/layout/providers/layout_providers.dart`

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/layout_mode.dart';
import '../../navigation/providers/navigation_providers.dart';

/// Current layout configuration
/// 
/// This is computed from:
/// 1. Current route's metadata (from navigation config)
/// 2. Page-specific overrides
/// 3. User preferences (if applicable)
final layoutConfigProvider = Provider<LayoutConfig>((ref) {
  final currentRoute = ref.watch(currentRouteProvider);
  
  // Get layout mode from route metadata
  final navItem = navigationConfig
      .where((item) => item.path == currentRoute)
      .firstOrNull;
  
  if (navItem?.metadata?.layoutMode != null) {
    return navItem!.metadata!.layoutMode!;
  }
  
  // Default to standard layout
  return const LayoutConfig.standard();
});

/// Whether to show header (computed from layout mode)
final showHeaderProvider = Provider<bool>((ref) {
  final config = ref.watch(layoutConfigProvider);
  return config.mode != LayoutMode.fullscreen;
});

/// Whether to show navigation (computed from layout mode + screen size)
final showNavigationProvider = Provider<bool>((ref) {
  final config = ref.watch(layoutConfigProvider);
  return config.mode == LayoutMode.standard;
});

/// Whether to show footer
final showFooterProvider = Provider<bool>((ref) {
  final config = ref.watch(layoutConfigProvider);
  return config.showFooter && config.mode == LayoutMode.standard;
});

/// Whether to show breadcrumbs
final showBreadcrumbsProvider = Provider<bool>((ref) {
  final config = ref.watch(layoutConfigProvider);
  return config.showBreadcrumbs && config.mode == LayoutMode.standard;
});
```

**Responsibility**: Manage global layout state based on route and configuration.

---

#### **Step 1.3: Update Navigation Config Model**

**File**: `lib/navigation/models/nav_item.dart` (modify existing)

```dart
// Add to NavMetadata
@freezed
class NavMetadata with _$NavMetadata {
  const factory NavMetadata({
    @Default(true) bool showInNav,
    @Default(false) bool requiresAuth,
    @Default(0) int order,
    @Default(true) bool showInBreadcrumb,
    
    // 🆕 NEW: Layout configuration
    LayoutConfig? layoutConfig,  // Custom layout for this route
  }) = _NavMetadata;
}
```

**Responsibility**: Allow routes to specify their layout requirements.

---

#### **Step 1.4: Create Unified Shell System**

**File**: `lib/layout/shells/adaptive_shell.dart` (REWRITE)

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/theme/theme_extensions.dart';
import '../providers/layout_providers.dart';
import '../components/headers/adaptive_app_bar.dart';
import '../components/navigation/bottom_nav_bar.dart';
import '../components/navigation/drawer.dart';
import '../components/navigation/navigation_rail.dart';
import '../components/navigation/sidebar.dart';
import '../components/chrome/breadcrumbs.dart';
import '../components/chrome/footer.dart';
import '../components/chrome/back_to_top_button.dart';

/// ADAPTIVE SHELL
/// ==============
/// 
/// Main layout shell that provides responsive navigation and chrome.
/// Adapts based on:
/// 1. Screen size (breakpoints)
/// 2. Layout mode (from route metadata)
/// 3. Platform conventions
///
/// RESPONSIBILITY:
/// - Provide appropriate navigation UI for screen size
/// - Show/hide chrome based on layout mode
/// - Manage scroll controller for scroll restoration
/// - Coordinate header, navigation, content, footer
///
/// NOT RESPONSIBLE FOR:
/// - Route logic (handled by navigation layer)
/// - Page content (handled by pages)
/// - Business logic (handled by domains)
class AdaptiveShell extends ConsumerStatefulWidget {
  final Widget body;
  
  const AdaptiveShell({
    super.key,
    required this.body,
  });

  @override
  ConsumerState<AdaptiveShell> createState() => _AdaptiveShellState();
}

class _AdaptiveShellState extends ConsumerState<AdaptiveShell> {
  late ScrollController _scrollController;
  
  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    
    // TODO: Restore scroll position if returning to route
  }
  
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    // Get layout configuration
    final layoutConfig = ref.watch(layoutConfigProvider);
    final showHeader = ref.watch(showHeaderProvider);
    final showNavigation = ref.watch(showNavigationProvider);
    final showFooter = ref.watch(showFooterProvider);
    final showBreadcrumbs = ref.watch(showBreadcrumbsProvider);
    
    // Return appropriate shell based on layout mode
    return switch (layoutConfig.mode) {
      LayoutMode.fullscreen => _buildFullscreenShell(),
      LayoutMode.floating => _buildFloatingShell(),
      LayoutMode.minimal => _buildMinimalShell(),
      LayoutMode.standard => _buildStandardShell(
        showHeader: showHeader,
        showNavigation: showNavigation,
        showFooter: showFooter,
        showBreadcrumbs: showBreadcrumbs,
      ),
    };
  }
  
  /// Standard layout with full chrome
  Widget _buildStandardShell({
    required bool showHeader,
    required bool showNavigation,
    required bool showFooter,
    required bool showBreadcrumbs,
  }) {
    return Scaffold(
      appBar: showHeader ? const AdaptiveAppBar() : null,
      
      drawer: context.isMobile && showNavigation
          ? const AppDrawer()
          : null,
      
      body: Row(
        children: [
          // Desktop sidebar
          if (context.isDesktop && showNavigation)
            const DesktopSidebar(),
          
          // Tablet navigation rail
          if (context.isTablet && showNavigation)
            const TabletNavigationRail(),
          
          // Main content
          Expanded(
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                // Breadcrumbs
                if (showBreadcrumbs)
                  const SliverToBoxAdapter(
                    child: Breadcrumbs(),
                  ),
                
                // Page content
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    children: [
                      Expanded(child: widget.body),
                      if (showFooter) const AppFooter(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      
      bottomNavigationBar: context.isMobile && showNavigation
          ? const BottomNavBar()
          : null,
      
      floatingActionButton: const BackToTopButton(),
    );
  }
  
  /// Fullscreen layout (no chrome)
  Widget _buildFullscreenShell() {
    return Scaffold(
      body: widget.body,
    );
  }
  
  /// Floating layout (floating button only)
  Widget _buildFloatingShell() {
    return Scaffold(
      body: widget.body,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Show menu overlay
        },
        child: const Icon(Icons.menu),
      ),
    );
  }
  
  /// Minimal layout (header only)
  Widget _buildMinimalShell() {
    return Scaffold(
      appBar: const AdaptiveAppBar(),
      body: widget.body,
    );
  }
}
```

**Responsibility**: 
- Provide appropriate shell based on layout mode
- Coordinate all layout chrome elements
- Manage scroll controller
- Adapt to screen size

**Key Design Decisions**:
1. **Uses providers** to determine what to show (reactive)
2. **Single widget** handles all layout modes (not multiple shells)
3. **Screen size** checked via context extensions (from design system)
4. **Scroll controller** managed here for restoration

---

### **Phase 2: Migrate Components** 🟡 *Medium Risk - Requires Testing*

#### **Step 2.1: Move Navigation UI to Layout**

**Actions**:
1. Move `lib/navigation/components/bottom_nav_bar.dart` → `lib/layout/components/navigation/bottom_nav_bar.dart`
2. Move `lib/navigation/components/navigation_rail.dart` → `lib/layout/components/navigation/navigation_rail.dart`
3. Move `lib/navigation/components/sidebar.dart` → `lib/layout/components/navigation/sidebar.dart`
4. Move `lib/navigation/components/drawer.dart` → `lib/layout/components/navigation/drawer.dart`
5. Move `lib/navigation/components/adaptive_app_bar.dart` → `lib/layout/components/headers/adaptive_app_bar.dart`

**Rationale**: These are LAYOUT components (how nav looks), not NAVIGATION logic (routing).

---

#### **Step 2.2: Consolidate Header Components**

**File**: `lib/layout/components/headers/header_icons_group.dart`

**Merge**:
- `lib/layout/widgets/icons_group.dart` ✅ KEEP (rename)

**Remove**:
- Old hamburger button logic (integrated into new drawer)

**Responsibility**: Render header action icons (language, theme, user menu).

---

#### **Step 2.3: Consolidate Chrome Components**

**Files**:
- `lib/layout/components/chrome/breadcrumbs.dart` (from `widgets/breadcrumbs.dart`)
- `lib/layout/components/chrome/footer.dart` (from `widgets/app_footer.dart`)
- `lib/layout/components/chrome/back_to_top_button.dart` (from `widgets/back_to_top_button.dart`)

**Responsibility**: Page chrome elements that appear in standard layout mode.

---

### **Phase 3: Delete Duplicates** 🔴 *High Impact - Breaking Changes*

#### **Files to DELETE**

| File                                             | Reason                   | Replaced By                                                  |
| ------------------------------------------------ | ------------------------ | ------------------------------------------------------------ |
| `lib/layout/widgets/main_layout.dart`            | Replaced by shell system | `lib/layout/shells/adaptive_shell.dart`                      |
| `lib/layout/widgets/app_header.dart`             | Duplicate header         | `lib/layout/components/headers/adaptive_app_bar.dart`        |
| `lib/layout/widgets/adaptive_navigation.dart`    | Duplicate nav logic      | Navigation components in `lib/layout/components/navigation/` |
| `lib/layout/widgets/navigation_manager.dart`     | Duplicate nav logic      | Handled by shell                                             |
| `lib/layout/widgets/mobile_menu.dart`            | Duplicate drawer         | `lib/layout/components/navigation/drawer.dart`               |
| `lib/layout/widgets/mobile_menu_button.dart`     | Integrated into drawer   | N/A                                                          |
| `lib/navigation/demo/demo_nav1_page.dart.backup` | Backup file              | N/A                                                          |

---

### **Phase 4: Update Router** 🔴 *Critical - Must Be Correct*

#### **File**: `lib/navigation/config/router_config.dart`

**Before** (conflicting):
```dart
GoRouter(
  routes: _generateGoRoutes(navigationConfig), // Returns routes with MainLayout
)

List<GoRoute> _generateGoRoutes(List<NavItem> navItems) {
  return navItems.map((item) {
    return GoRoute(
      path: item.path,
      builder: (context, state) {
        return MainLayout(  // ❌ OLD: Wraps each route
          child: item.builder(context),
        );
      },
    );
  }).toList();
}
```

**After** (clean ShellRoute):
```dart
GoRouter(
  routes: [
    ShellRoute(
      builder: (context, state, child) => AdaptiveShell(body: child),
      routes: _generateGoRoutes(navigationConfig),
    ),
  ],
)

List<GoRoute> _generateGoRoutes(List<NavItem> navItems) {
  return navItems.map((item) {
    return GoRoute(
      path: item.path,
      name: item.id,
      builder: (context, state) {
        return item.builder(context); // ✅ NEW: Just the page
      },
      routes: item.children.isNotEmpty 
          ? _generateGoRoutes(item.children) 
          : [],
    );
  }).toList();
}
```

**Key Change**: Shell wraps ALL routes, individual routes just return page content.

---

## 🎯 Implementation Strategy

### **Recommendation: Incremental Migration**

**Why NOT "Big Bang" Rewrite:**
- High risk of breaking existing functionality
- Difficult to test all combinations
- Hard to rollback if issues found
- Long period where nothing works

**Why Incremental:**
- ✅ Can test each step
- ✅ Can rollback individual changes
- ✅ App continues working during migration
- ✅ Lower risk, easier debugging

### **Migration Steps** (DO IN ORDER)

#### **Week 1: Foundation**
1. ✅ Create `lib/layout/models/layout_mode.dart`
2. ✅ Create `lib/layout/providers/layout_providers.dart`
3. ✅ Update `nav_item.dart` to include `layoutConfig`
4. ✅ Run tests - ensure no regressions

#### **Week 2: New Shell (Parallel System)**
5. ✅ Create new `lib/layout/shells/adaptive_shell.dart`
6. ✅ Keep OLD system running (don't delete yet)
7. ✅ Add feature flag to toggle between old/new
8. ✅ Test new shell in isolation
9. ✅ Run A/B testing with users

#### **Week 3: Component Migration**
10. ✅ Move navigation components to `lib/layout/components/navigation/`
11. ✅ Update imports in new shell
12. ✅ Test each component individually
13. ✅ Ensure old system still works (imports updated)

#### **Week 4: Router Switch**
14. ✅ Update `router_config.dart` to use ShellRoute + new shell
15. ✅ Remove MainLayout wrapping from routes
16. ✅ Test all routes work correctly
17. ✅ Test navigation between routes

#### **Week 5: Cleanup**
18. ✅ Delete old `main_layout.dart`
19. ✅ Delete old `app_header.dart`
20. ✅ Delete old `adaptive_navigation.dart`
21. ✅ Delete old `navigation_manager.dart`
22. ✅ Delete old `mobile_menu.dart`
23. ✅ Update all imports
24. ✅ Run full regression test suite

#### **Week 6: Polish**
25. ✅ Add scroll restoration
26. ✅ Add layout mode transitions
27. ✅ Performance testing
28. ✅ Documentation updates

---

## 🎨 Design Decisions & Rationale

### **1. Why ShellRoute Over MainLayout Wrapping?**

**Problem with MainLayout Wrapping:**
```dart
// Each route wraps content in MainLayout
GoRoute(
  path: '/explore',
  builder: (context, state) => MainLayout(
    child: ExplorePage(),
  ),
)
```
- ❌ Navigation UI rebuilds on every route change
- ❌ Loses navigation state (selected tab)
- ❌ No smooth transitions
- ❌ Duplicate layout code

**Solution with ShellRoute:**
```dart
// Shell wraps all routes once
ShellRoute(
  builder: (context, state, child) => AdaptiveShell(body: child),
  routes: [/* all routes */],
)
```
- ✅ Navigation UI persists across routes
- ✅ Maintains navigation state
- ✅ Smooth transitions
- ✅ Single layout instance

**Conclusion**: ShellRoute is the correct pattern for persistent navigation.

---

### **2. Why Separate Layout from Navigation?**

**Current Problem**: Navigation logic mixed with layout rendering.

**Separation:**
- **Navigation Layer**: "What routes exist?" "Where do we navigate?"
- **Layout Layer**: "How does the page look?" "Where is the nav UI?"

**Benefits:**
- ✅ Clear responsibilities
- ✅ Easier testing (test route logic separately from UI)
- ✅ Reusable components
- ✅ Easier to change layout without touching routing

---

### **3. Why Layout Modes Instead of Multiple Shells?**

**Alternative Approach**: Create separate shell widgets
```dart
StandardShell(body: child)
FullscreenShell(body: child)
MinimalShell(body: child)
```

**Problem**:
- ❌ Duplicate code across shells
- ❌ Hard to share logic (scroll controller, state)
- ❌ Difficult to add new modes
- ❌ More files to maintain

**Our Approach**: Single shell with mode enum
```dart
AdaptiveShell(body: child)
// Internally switches based on layoutConfig.mode
```

**Benefits:**
- ✅ Single source of truth
- ✅ Shared scroll controller
- ✅ Easy to add new modes
- ✅ Less code duplication

---

### **4. Why Provider-Based Layout Config?**

**Alternative**: Pass layout config as parameters
```dart
AdaptiveShell(
  body: child,
  showHeader: true,
  showFooter: true,
  showNavigation: true,
)
```

**Problem**:
- ❌ Parameters must be passed through entire tree
- ❌ Can't change dynamically
- ❌ Hard to coordinate with routing

**Our Approach**: Provider-based configuration
```dart
final layoutConfig = ref.watch(layoutConfigProvider);
```

**Benefits:**
- ✅ Accessible anywhere in widget tree
- ✅ Can change dynamically
- ✅ Reactive (auto-rebuilds when changed)
- ✅ Coordinated with routing (computed from route)

---

### **5. Why Width-Based Breakpoints Over Orientation?**

**Common Mistake**:
```dart
if (MediaQuery.of(context).orientation == Orientation.landscape) {
  return TabletLayout();
} else {
  return MobileLayout();
}
```

**Problem**:
- ❌ iPhone landscape (667x375) shouldn't use tablet layout
- ❌ iPad portrait (768x1024) should use tablet layout
- ❌ Orientation ≠ Screen size

**Correct Approach**:
```dart
if (context.screenWidth >= 600) {
  return TabletLayout();
} else {
  return MobileLayout();
}
```

**Benefits:**
- ✅ Works for ANY device (phone, tablet, desktop, foldable)
- ✅ Future-proof (new devices with weird sizes)
- ✅ Responsive to browser resize
- ✅ Follows Material Design guidelines

---

## 📐 Responsive Breakpoints

### **Material Design 3 Window Size Classes**

| Class           | Width       | Typical Devices                   | Navigation Pattern          |
| --------------- | ----------- | --------------------------------- | --------------------------- |
| **Compact**     | 0-599px     | Phones (portrait)                 | Bottom nav + Drawer         |
| **Medium**      | 600-839px   | Phones (landscape), Small tablets | Navigation rail             |
| **Expanded**    | 840-1199px  | Tablets, Small laptops            | Navigation rail or Drawer   |
| **Large**       | 1200-1599px | Laptops, Desktops                 | Sidebar (persistent drawer) |
| **Extra Large** | 1600px+     | Wide monitors                     | Sidebar (persistent drawer) |

### **Our Breakpoints** (align with design system)

```dart
// lib/design/tokens/breakpoints.dart (ALREADY EXISTS)
class Breakpoints {
  static const double mobile = 600;    // Compact
  static const double tablet = 840;    // Medium
  static const double desktop = 1200;  // Expanded/Large
  static const double wide = 1600;     // Extra Large
}
```

### **Context Extensions** (ALREADY EXISTS)

```dart
// lib/design/theme/theme_extensions.dart
extension ThemeExtensions on BuildContext {
  bool get isMobile => screenWidth < 600;
  bool get isTablet => screenWidth >= 600 && screenWidth < 1200;
  bool get isDesktop => screenWidth >= 1200;
}
```

**✅ USE EXISTING SYSTEM** - Don't create new breakpoints!

---

## 🧪 Testing Strategy

### **Unit Tests** (Pure Logic)
```dart
// Test layout mode resolution
test('should use fullscreen mode for AR viewer route', () {
  final config = resolveLayoutConfig('/ar-viewer');
  expect(config.mode, LayoutMode.fullscreen);
});

// Test breakpoint logic
test('should show bottom nav on mobile', () {
  final width = 400;
  expect(shouldShowBottomNav(width), true);
  expect(shouldShowSidebar(width), false);
});
```

### **Widget Tests** (Component Testing)
```dart
testWidgets('AdaptiveShell shows bottom nav on mobile', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(size: Size(400, 800)),
        child: AdaptiveShell(body: Text('Test')),
      ),
    ),
  );
  
  expect(find.byType(BottomNavBar), findsOneWidget);
  expect(find.byType(DesktopSidebar), findsNothing);
});
```

### **Integration Tests** (Full Flow)
```dart
testWidgets('Navigation persists across routes', (tester) async {
  // Start on home
  await tester.pumpWidget(MyApp());
  expect(find.text('Home'), findsOneWidget);
  
  // Navigate to explore
  await tester.tap(find.text('Explore'));
  await tester.pumpAndSettle();
  
  // Bottom nav still visible (not rebuilt)
  expect(find.byType(BottomNavBar), findsOneWidget);
  
  // Selected tab updated
  expect(find.byIcon(Icons.explore, selected: true), findsOneWidget);
});
```

### **Manual Testing Checklist**

- [ ] **Responsive Testing**
  - [ ] Test at 400px (mobile)
  - [ ] Test at 600px (tablet breakpoint)
  - [ ] Test at 840px (desktop breakpoint)
  - [ ] Test at 1200px (wide breakpoint)
  - [ ] Test browser resize (smooth transitions)

- [ ] **Navigation Testing**
  - [ ] All routes navigate correctly
  - [ ] Back button works
  - [ ] Deep links work
  - [ ] Bottom nav highlights correct tab
  - [ ] Drawer opens/closes
  - [ ] Sidebar persists on desktop

- [ ] **Layout Mode Testing**
  - [ ] Standard pages show full chrome
  - [ ] AR viewer shows fullscreen
  - [ ] Test each layout mode

- [ ] **Cross-Platform Testing**
  - [ ] Test on Chrome (web)
  - [ ] Test on Android emulator
  - [ ] Test on iOS simulator
  - [ ] Test on iPad simulator

---

## 🚀 Success Criteria

### **Code Quality**
- ✅ Zero code duplication
- ✅ Clear separation of concerns
- ✅ Each file has single responsibility
- ✅ Under 300 lines per file
- ✅ All files documented with responsibility

### **Architecture**
- ✅ Navigation layer handles routing only
- ✅ Layout layer handles structure only
- ✅ Pages handle content only
- ✅ Clear module boundaries

### **User Experience**
- ✅ Smooth navigation transitions
- ✅ Correct navigation UI for every screen size
- ✅ No visual glitches during resize
- ✅ Intuitive navigation patterns
- ✅ Accessibility compliant

### **Performance**
- ✅ Navigation doesn't rebuild unnecessarily
- ✅ Scroll position restored correctly
- ✅ No jank during transitions
- ✅ Fast route changes

### **Maintainability**
- ✅ Easy to add new routes
- ✅ Easy to add new layout modes
- ✅ Easy to modify navigation UI
- ✅ Clear documentation
- ✅ Easy onboarding for new developers

---

## 📚 Next Steps

### **Immediate Actions** (This Week)

1. **Review This Plan**
   - Discuss with team
   - Validate approach
   - Adjust timeline

2. **Setup Foundation**
   - Create layout models
   - Create layout providers
   - Add feature flag system

3. **Build New Shell**
   - Implement AdaptiveShell
   - Test in isolation
   - Get feedback

### **Short Term** (Next 2-4 Weeks)

4. **Parallel Systems**
   - Run old and new simultaneously
   - A/B test with users
   - Gather metrics

5. **Incremental Migration**
   - Follow week-by-week plan
   - Test after each step
   - Document learnings

### **Long Term** (1-2 Months)

6. **Full Migration**
   - Switch to new system
   - Delete old code
   - Update documentation

7. **Enhancements**
   - Add scroll restoration
   - Add animations
   - Performance optimization

---

## 💡 Key Takeaways

1. **Separation of Concerns is Critical**
   - Navigation = Routing logic
   - Layout = Visual structure
   - Pages = Content

2. **ShellRoute is the Correct Pattern**
   - Persistent navigation
   - Better UX
   - Less code

3. **Provider-Based Configuration is Powerful**
   - Reactive
   - Centralized
   - Flexible

4. **Width-Based Breakpoints > Orientation**
   - Future-proof
   - Device-agnostic
   - Responsive

5. **Incremental Migration > Big Bang**
   - Lower risk
   - Easier testing
   - Can rollback

6. **Build Universal Apps, Not Platform-Specific**
   - Same code for web/mobile/desktop
   - Responsive design handles differences
   - Cost-effective and maintainable

---

## 🎓 Learning Resources

- [Material Design 3 - Adaptive Layouts](https://m3.material.io/foundations/layout/applying-layout/window-size-classes)
- [Flutter Navigation Best Practices](https://docs.flutter.dev/ui/navigation)
- [go_router Documentation](https://pub.dev/packages/go_router)
- [Riverpod Best Practices](https://riverpod.dev/docs/concepts/reading)
- [Flutter Responsive Design](https://docs.flutter.dev/ui/layout/responsive/adaptive-responsive)

---

**Document Version**: 1.0  
**Last Updated**: February 16, 2026  
**Author**: AI Assistant  
**Status**: ✅ READY FOR REVIEW
