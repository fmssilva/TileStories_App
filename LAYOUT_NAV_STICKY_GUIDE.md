# 🧭 Layout & Navigation Implementation Guide for AI Agents

> **For**: AI agents implementing Flutter layout and navigation systems  
> **Context**: Flutter app adapting React navigation architecture  
> **Goal**: Modern UX with routing, scroll restoration, sticky headers, adaptive navigation

---

## 📋 Table of Contents

1. [Architecture Overview](#architecture-overview)
2. [Decision Trees](#decision-trees)
3. [Routing Strategy](#routing-strategy)
4. [State Management](#state-management)
5. [Scroll Restoration](#scroll-restoration)
6. [Sticky Headers](#sticky-headers)
7. [Adaptive Navigation](#adaptive-navigation)
8. [Breadcrumbs](#breadcrumbs)
9. [Auth Flows](#auth-flows)
10. [Implementation Patterns](#implementation-patterns)
11. [Best Practices](#best-practices)

---

## 🏗️ Architecture Overview

### React Architecture Analyzed

**Key Components:**
- **Centralized Config**: Single `navigationConfig` array driving all routes, menus, breadcrumbs
- **Context State Management**: `NavigationProvider` managing history, scroll positions, breadcrumbs
- **Programmatic API**: Clean hooks (`useNavigation`) wrapping React Router complexity
- **Adaptive UI**: Width-based calculations for tabs/hamburger navigation
- **Sticky System**: Layer-based sticky positioning with z-index management

**Core Features:**
1. ✅ **History Tracking**: Last 50 navigation entries with timestamps, scroll positions, custom state
2. ✅ **Scroll Restoration**: POP → restore position, PUSH → scroll to top
3. ✅ **Return-After-Auth**: Save origin, navigate to login, return after auth
4. ✅ **Breadcrumb Auto-Generation**: Built from route hierarchy
5. ✅ **Responsive Navigation**: Tabs → More dropdown → Hamburger menu
6. ✅ **Sticky Headers**: Hierarchical layers with scroll-shrink, hysteresis
7. ✅ **i18n Support**: InlineTranslation for all navigation labels

### Flutter-Idiomatic Equivalents

| React Pattern       | Flutter Equivalent                      | Notes                                |
| ------------------- | --------------------------------------- | ------------------------------------ |
| React Router config | `go_router` or MaterialApp routes       | go_router preferred for complex apps |
| Context API         | Riverpod Providers                      | Type-safe, compile-time checked      |
| useNavigate         | `context.go()` or NavigationService     | go_router has built-in API           |
| Manual scroll Map   | ScrollController + PageStorageKey       | Flutter has built-in support         |
| ResizeObserver      | LayoutBuilder + MediaQuery              | Built into Flutter widget tree       |
| CSS sticky          | SliverAppBar or custom ScrollController | SliverAppBar for simple cases        |
| Custom hooks        | Extension methods on BuildContext       | Or custom Riverpod hooks             |
| InlineTranslation   | TranslatableString (existing)           | Already implemented in project       |

---

## 🌲 Decision Trees

### 1. Routing Approach Decision Tree

```
START: Choose routing system
│
├─ Q: Do you need nested navigation, deep linking, and route parameters?
│  ├─ YES → Go to Q2
│  └─ NO  → Simple MaterialApp with named routes ✅
│
├─ Q2: Do you need browser URL support (web app)?
│  ├─ YES → Use go_router ⭐ RECOMMENDED
│  └─ NO  → Go to Q3
│
└─ Q3: Do you need complex route guards and redirects?
   ├─ YES → Use go_router ⭐ RECOMMENDED
   └─ NO  → MaterialApp with onGenerateRoute ✅

RESULT: For TileStories → go_router
Reasons: Future multi-page expansion, web support, clean API, route guards
```

### 2. Sticky Header Decision Tree

```
START: Choose sticky implementation
│
├─ Q: Is your header simple (just app bar, no nested sticky sections)?
│  ├─ YES → Use SliverAppBar with pinned: true ✅ SIMPLE
│  └─ NO  → Go to Q2
│
├─ Q2: Do you need hierarchical sticky layers (e.g., sticky tabs under sticky header)?
│  ├─ YES → Go to Q3
│  └─ NO  → CustomScrollView with SliverPersistentHeader ✅
│
├─ Q3: Do you need scroll-shrink with hysteresis (prevent trembling)?
│  ├─ YES → Custom sticky system with ScrollController ⭐ RECOMMENDED
│  └─ NO  → Nested SliverAppBars ✅
│
└─ Q4: Do you need dynamic layer activation (conditional sticky)?
   ├─ YES → Custom sticky provider system ⭐ REQUIRED
   └─ NO  → Static SliverPersistentHeaders ✅

RESULT: For TileStories (initially) → SliverAppBar
Future: Custom system when adding hierarchical sticky sections
```

### 3. Navigation State Management

```
START: Choose state solution
│
├─ Q: Already using state management library?
│  ├─ YES (Riverpod) → Use Riverpod providers ⭐ RECOMMENDED
│  ├─ YES (Bloc) → Use Bloc for navigation state
│  └─ NO → Go to Q2
│
├─ Q2: Need global navigation state (history, breadcrumbs)?
│  ├─ YES → Choose state library first, then integrate
│  └─ NO  → Local StatefulWidget state ✅
│
└─ Q3: For TileStories (already has Riverpod)
   └─ Create navigation providers:
      - currentRouteProvider (StateProvider<String>)
      - navigationHistoryProvider (StateNotifierProvider)
      - scrollPositionsProvider (StateProvider<Map<String, double>>)
      - breadcrumbsProvider (computed from route hierarchy)

RESULT: Riverpod providers for navigation state ✅
```

### 4. Scroll Restoration Strategy

```
START: Implement scroll restoration
│
├─ Q: Single page or multi-page app?
│  ├─ SINGLE → Don't need restoration
│  └─ MULTI → Go to Q2
│
├─ Q2: Need to preserve scroll across navigation?
│  ├─ YES → Go to Q3
│  └─ NO  → Always scroll to top (simplest)
│
├─ Q3: Using PageView or TabBarView?
│  ├─ YES → Use PageStorageKey ✅ BUILT-IN
│  └─ NO  → Go to Q4
│
└─ Q4: Using go_router or custom navigation?
   ├─ go_router → Implement in route observers
   └─ Custom → Manual ScrollController management

IMPLEMENTATION for TileStories:
1. Create scrollPositionsProvider: StateProvider<Map<String, double>>
2. Wrap Scaffold body in NotificationListener<ScrollNotification>
3. Save scroll on route change (RouteObserver)
4. Restore in initState based on navigation type (POP vs PUSH)

POP navigation → Restore saved position
PUSH navigation → Scroll to top (0.0)
```

---

## 🛣️ Routing Strategy

### Recommended: go_router Implementation

**Step 1: Create Navigation Config Model**

```dart
/// lib/navigation/models/nav_item.dart
import 'package:flutter/material.dart';
import 'package:grande_panorama/utils/i18n/models/translatable_string.dart';

@freezed
class NavItem with _$NavItem {
  const factory NavItem({
    required String id,
    required String path,
    required TranslatableString label,
    TranslatableString? labelShort,
    required WidgetBuilder builder, // Widget Function(BuildContext context)
    NavItem? parent,
    List<NavItem>? children,
    NavMetadata? metadata,
  }) = _NavItem;
}

@freezed
class NavMetadata with _$NavMetadata {
  const factory NavMetadata({
    @Default(true) bool showInNav,
    @Default(false) bool requiresAuth,
    @Default(0) int order,
    @Default(true) bool showInBreadcrumb,
  }) = _NavMetadata;
}
```

**Step 2: Create Centralized Navigation Config**

```dart
/// lib/navigation/config/navigation_config.dart
import '../models/nav_item.dart';
import '../../domains/panorama/pages/panorama_page.dart';
import '../../utils/i18n/utils/translatable_string_helpers.dart';

final List<NavItem> navigationConfig = [
  NavItem(
    id: 'home',
    path: '/',
    label: t(pt: 'Início', en: 'Home'),
    builder: (context) => const PanoramaPage(), // Temporarily home
    metadata: const NavMetadata(showInNav: true, order: 1),
  ),
  
  NavItem(
    id: 'explore',
    path: '/explore',
    label: t(pt: 'Explorar', en: 'Explore'),
    labelShort: t(pt: 'Explorar', en: 'Explore'),
    builder: (context) => const ExplorePage(),
    metadata: const NavMetadata(showInNav: true, order: 2),
  ),
  
  NavItem(
    id: 'about',
    path: '/about',
    label: t(pt: 'Sobre', en: 'About'),
    builder: (context) => const AboutPage(),
    metadata: const NavMetadata(showInNav: true, order: 3),
  ),
];
```

**Step 3: Generate go_router Routes**

```dart
/// lib/navigation/config/router_config.dart
import 'package:go_router/go_router.dart';
import 'navigation_config.dart';

final GoRouter router = GoRouter(
  initialLocation: '/',
  routes: _generateGoRoutes(navigationConfig),
  // Add route observers for breadcrumbs/history
  observers: [
    NavigationHistoryObserver(),
    BreadcrumbObserver(),
  ],
);

List<GoRoute> _generateGoRoutes(List<NavItem> navItems) {
  return navItems.map((item) {
    return GoRoute(
      path: item.path,
      name: item.id,
      builder: (context, state) => item.builder(context),
      routes: item.children != null 
        ? _generateGoRoutes(item.children!) 
        : [],
    );
  }).toList();
}
```

**Step 4: Update main.dart**

```dart
/// lib/main.dart
return MaterialApp.router(
  routerConfig: router, // Use go_router
  title: 'TileStories',
  theme: AppTheme.light(),
  darkTheme: AppTheme.dark(),
  themeMode: themeMode,
);
```

### Alternative: MaterialApp with Named Routes

```dart
/// lib/navigation/config/routes.dart
class Routes {
  static const String home = '/';
  static const String explore = '/explore';
  static const String about = '/about';
  
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => const PanoramaPage());
      case explore:
        return MaterialPageRoute(builder: (_) => const ExplorePage());
      case about:
        return MaterialPageRoute(builder: (_) => const AboutPage());
      default:
        return MaterialPageRoute(builder: (_) => const NotFoundPage());
    }
  }
}

// In main.dart
return MaterialApp(
  onGenerateRoute: Routes.onGenerateRoute,
  initialRoute: Routes.home,
  // ...
);
```

---

## 🎯 State Management

### Navigation State Providers (Riverpod)

```dart
/// lib/navigation/providers/navigation_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/navigation_state.dart';

// Current route path
final currentRouteProvider = StateProvider<String>((ref) => '/');

// Navigation history (last 50 entries)
final navigationHistoryProvider = 
  StateNotifierProvider<NavigationHistoryNotifier, List<HistoryEntry>>((ref) {
    return NavigationHistoryNotifier();
  });

// Scroll positions for each route
final scrollPositionsProvider = StateProvider<Map<String, double>>((ref) => {});

// Breadcrumb trail (computed from current route)
final breadcrumbsProvider = Provider<List<NavItem>>((ref) {
  final currentPath = ref.watch(currentRouteProvider);
  return _buildBreadcrumbTrail(currentPath, navigationConfig);
});

// Previous route (for goBack logic)
final previousRouteProvider = StateProvider<String?>((ref) => null);

// Return-after-auth state
final returnToRouteProvider = StateProvider<String?>((ref) => null);
```

**Navigation History Model**

```dart
/// lib/navigation/models/navigation_state.dart
@freezed
class HistoryEntry with _$HistoryEntry {
  const factory HistoryEntry({
    required String path,
    required DateTime timestamp,
    @Default(0.0) double scrollPosition,
    Map<String, dynamic>? state,
  }) = _HistoryEntry;
}

class NavigationHistoryNotifier extends StateNotifier<List<HistoryEntry>> {
  NavigationHistoryNotifier() : super([]);
  
  void addEntry(String path, {double scrollPosition = 0.0}) {
    state = [
      HistoryEntry(
        path: path,
        timestamp: DateTime.now(),
        scrollPosition: scrollPosition,
      ),
      ...state.take(49), // Keep last 50
    ];
  }
  
  HistoryEntry? getLastEntry() => state.isNotEmpty ? state.first : null;
  
  HistoryEntry? findByPath(String path) {
    return state.cast<HistoryEntry?>().firstWhere(
      (entry) => entry?.path == path,
      orElse: () => null,
    );
  }
}
```

---

## 📜 Scroll Restoration

### Implementation Pattern

**Step 1: Scroll Controller with Restoration**

```dart
/// lib/navigation/utils/scroll_restoration.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ScrollRestorationWrapper extends ConsumerStatefulWidget {
  final Widget child;
  final String routePath;
  
  const ScrollRestorationWrapper({
    required this.child,
    required this.routePath,
    super.key,
  });
  
  @override
  ConsumerState<ScrollRestorationWrapper> createState() => 
    _ScrollRestorationWrapperState();
}

class _ScrollRestorationWrapperState 
    extends ConsumerState<ScrollRestorationWrapper> {
  late final ScrollController _scrollController;
  
  @override
  void initState() {
    super.initState();
    
    // Get saved scroll position for this route
    final savedPositions = ref.read(scrollPositionsProvider);
    final savedPosition = savedPositions[widget.routePath] ?? 0.0;
    
    _scrollController = ScrollController(
      initialScrollOffset: savedPosition,
    );
    
    // Save scroll position on changes
    _scrollController.addListener(_saveScrollPosition);
  }
  
  void _saveScrollPosition() {
    final positions = ref.read(scrollPositionsProvider);
    ref.read(scrollPositionsProvider.notifier).state = {
      ...positions,
      widget.routePath: _scrollController.offset,
    };
  }
  
  @override
  void dispose() {
    _scrollController.removeListener(_saveScrollPosition);
    _scrollController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return PrimaryScrollController(
      controller: _scrollController,
      child: widget.child,
    );
  }
}
```

**Step 2: Route Observer for Navigation Type**

```dart
/// lib/navigation/observers/navigation_observer.dart
class NavigationHistoryObserver extends RouteObserver<PageRoute<dynamic>> {
  @override
  void didPop(Route route, Route? previousRoute) {
    super.didPop(route, previousRoute);
    // POP navigation → scroll position already restored by ScrollController
    debugPrint('📍 Navigation: POP to ${previousRoute?.settings.name}');
  }
  
  @override
  void didPush(Route route, Route? previousRoute) {
    super.didPush(route, previousRoute);
    // PUSH navigation → scroll to top
    debugPrint('📍 Navigation: PUSH to ${route.settings.name}');
    
    // Schedule scroll to top after frame builds
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final primaryScroll = PrimaryScrollController.of(
        route.navigator!.context
      );
      if (primaryScroll != null && primaryScroll.hasClients) {
        primaryScroll.jumpTo(0);
      }
    });
  }
}
```

**Step 3: go_router Integration**

```dart
final router = GoRouter(
  observers: [NavigationHistoryObserver()],
  // ... routes
);
```

---

## 📌 Sticky Headers

### Option A: SliverAppBar (Simple)

**When to use:**
- Single sticky header (app bar)
- No hierarchical sticky sections
- Built-in scroll effects (stretch, opacity, color)

```dart
class PageWithStickyHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true, // Stays sticky
            floating: false,
            expandedHeight: 200.0,
            flexibleSpace: FlexibleSpaceBar(
              title: Text('Grande Panorama'),
              background: Image.asset('assets/images/panorama.jpg'),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => ListTile(title: Text('Item $index')),
              childCount: 50,
            ),
          ),
        ],
      ),
    );
  }
}
```

### Option B: Custom Sticky System (Advanced)

**When to use:**
- Hierarchical sticky layers (tabs under header)
- Scroll-shrink with hysteresis
- Conditional layer activation
- Complex z-index management

**Step 1: Sticky Configuration**

```dart
/// lib/layout/sticky/config/sticky_config.dart
import 'package:flutter/material.dart';

class StickyLayerConfig {
  final String id;
  final String label;
  final double height;
  final int zIndex;
  final String? parent; // Parent layer ID
  final bool Function()? activeWhen; // Conditional activation
  final Color? backgroundColor;
  
  const StickyLayerConfig({
    required this.id,
    required this.label,
    required this.height,
    required this.zIndex,
    this.parent,
    this.activeWhen,
    this.backgroundColor,
  });
}

final List<StickyLayerConfig> stickyLayers = [
  StickyLayerConfig(
    id: 'header',
    label: 'Main Header',
    height: 80,
    zIndex: 1000,
    backgroundColor: Colors.blue,
  ),
  StickyLayerConfig(
    id: 'tabs',
    label: 'Section Tabs',
    height: 60,
    zIndex: 990,
    parent: 'header', // Child of header
    backgroundColor: Colors.white,
  ),
];
```

**Step 2: Sticky Provider**

```dart
/// lib/layout/sticky/providers/sticky_provider.dart
final stickyStateProvider = StateNotifierProvider<StickyStateNotifier, StickyState>(
  (ref) => StickyStateNotifier(),
);

class StickyState {
  final Map<String, bool> activeLayers;
  final Map<String, double> measuredHeights;
  final double scrollY;
  
  const StickyState({
    this.activeLayers = const {},
    this.measuredHeights = const {},
    this.scrollY = 0.0,
  });
  
  StickyState copyWith({
    Map<String, bool>? activeLayers,
    Map<String, double>? measuredHeights,
    double? scrollY,
  }) {
    return StickyState(
      activeLayers: activeLayers ?? this.activeLayers,
      measuredHeights: measuredHeights ?? this.measuredHeights,
      scrollY: scrollY ?? this.scrollY,
    );
  }
}

class StickyStateNotifier extends StateNotifier<StickyState> {
  StickyStateNotifier() : super(const StickyState());
  
  void updateScrollY(double scrollY) {
    state = state.copyWith(scrollY: scrollY);
    _recalculateActiveLayers();
  }
  
  void registerLayer(String layerId, double height) {
    final newHeights = {...state.measuredHeights, layerId: height};
    state = state.copyWith(measuredHeights: newHeights);
  }
  
  void _recalculateActiveLayers() {
    // Logic to determine which layers should be sticky
    // based on scroll position and hierarchy
  }
  
  double getOffset(String layerId) {
    // Calculate cumulative offset from all active parent layers
    double offset = 0.0;
    String? currentId = layerId;
    
    while (currentId != null) {
      final layer = stickyLayers.firstWhere((l) => l.id == currentId);
      if (layer.parent != null && (state.activeLayers[layer.parent] ?? false)) {
        final parentHeight = state.measuredHeights[layer.parent] ?? 
          stickyLayers.firstWhere((l) => l.id == layer.parent).height;
        offset += parentHeight;
      }
      currentId = layer.parent;
    }
    
    return offset;
  }
}
```

**Step 3: Sticky Widget**

```dart
/// lib/layout/sticky/widgets/sticky_widget.dart
class StickyWidget extends ConsumerStatefulWidget {
  final String layerId;
  final Widget child;
  
  const StickyWidget({
    required this.layerId,
    required this.child,
    super.key,
  });
  
  @override
  ConsumerState<StickyWidget> createState() => _StickyWidgetState();
}

class _StickyWidgetState extends ConsumerState<StickyWidget> {
  final GlobalKey _key = GlobalKey();
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureHeight());
  }
  
  void _measureHeight() {
    final box = _key.currentContext?.findRenderObject() as RenderBox?;
    if (box != null) {
      ref.read(stickyStateProvider.notifier)
        .registerLayer(widget.layerId, box.size.height);
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final stickyState = ref.watch(stickyStateProvider);
    final isSticky = stickyState.activeLayers[widget.layerId] ?? false;
    final offset = ref.read(stickyStateProvider.notifier)
      .getOffset(widget.layerId);
    
    final config = stickyLayers.firstWhere((l) => l.id == widget.layerId);
    
    return Positioned(
      key: _key,
      top: isSticky ? offset : null,
      left: 0,
      right: 0,
      child: Container(
        color: config.backgroundColor,
        child: widget.child,
      ),
    );
  }
}
```

---

## 📱 Adaptive Navigation

### Responsive Navigation Strategy

**Breakpoints**

```dart
/// lib/design/sizes/breakpoints.dart (already exists)
class Breakpoints {
  static const double mobile = 600;
  static const double tablet = 900;
  static const double desktop = 1200;
}
```

**Navigation Modes**

```dart
enum NavigationMode {
  tabs,      // All items visible as tabs
  partial,   // Some tabs + "More" dropdown
  hamburger, // Hamburger menu (mobile)
}
```

**Adaptive Navigation Widget**

```dart
/// lib/layout/navigation/widgets/adaptive_navigation.dart
class AdaptiveNavigation extends ConsumerWidget {
  final List<NavItem> items;
  
  const AdaptiveNavigation({
    required this.items,
    super.key,
  });
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final mode = _calculateMode(constraints.maxWidth, items.length);
        
        switch (mode) {
          case NavigationMode.hamburger:
            return const HamburgerMenuButton();
            
          case NavigationMode.partial:
            return _buildPartialNavigation(constraints.maxWidth);
            
          case NavigationMode.tabs:
            return _buildTabNavigation();
        }
      },
    );
  }
  
  NavigationMode _calculateMode(double width, int itemCount) {
    const tabWidth = 120.0;
    const moreButtonWidth = 80.0;
    const hamburgerThreshold = 600.0;
    
    if (width < hamburgerThreshold) {
      return NavigationMode.hamburger;
    }
    
    final spaceNeeded = itemCount * tabWidth;
    if (spaceNeeded <= width) {
      return NavigationMode.tabs;
    }
    
    // Check if we can fit at least 2 tabs + More button
    if (width >= (2 * tabWidth + moreButtonWidth)) {
      return NavigationMode.partial;
    }
    
    return NavigationMode.hamburger;
  }
  
  Widget _buildTabNavigation() {
    return Row(
      children: items.map((item) => NavTab(item: item)).toList(),
    );
  }
  
  Widget _buildPartialNavigation(double availableWidth) {
    const tabWidth = 120.0;
    const moreButtonWidth = 80.0;
    
    final maxVisible = ((availableWidth - moreButtonWidth) / tabWidth).floor();
    final visibleItems = items.take(maxVisible).toList();
    final overflowItems = items.skip(maxVisible).toList();
    
    return Row(
      children: [
        ...visibleItems.map((item) => NavTab(item: item)),
        if (overflowItems.isNotEmpty)
          MoreMenuButton(items: overflowItems),
      ],
    );
  }
}
```

**Navigation Tab Widget**

```dart
class NavTab extends ConsumerWidget {
  final NavItem item;
  
  const NavTab({required this.item, super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentPath = GoRouter.of(context).location;
    final isActive = currentPath == item.path;
    final label = ref.tr(item.label);
    
    return InkWell(
      onTap: () => context.go(item.path),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? Colors.white.withAlpha(64) : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
```

**More Menu Dropdown**

```dart
class MoreMenuButton extends ConsumerWidget {
  final List<NavItem> items;
  
  const MoreMenuButton({required this.items, super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Text('More', style: TextStyle(color: Colors.white)),
            SizedBox(width: 4),
            Icon(Icons.arrow_drop_down, color: Colors.white),
          ],
        ),
      ),
      itemBuilder: (context) => items.map((item) {
        return PopupMenuItem<String>(
          value: item.path,
          child: Text(ref.tr(item.label)),
        );
      }).toList(),
      onSelected: (path) => context.go(path),
    );
  }
}
```

---

## 🍞 Breadcrumbs

### Auto-Generation from Route Hierarchy

**Step 1: Build Breadcrumb Trail**

```dart
/// lib/navigation/utils/breadcrumb_helpers.dart
List<NavItem> buildBreadcrumbTrail(String currentPath, List<NavItem> navConfig) {
  final trail = <NavItem>[];
  NavItem? current = _findNavItemByPath(currentPath, navConfig);
  
  while (current != null) {
    if (current.metadata?.showInBreadcrumb ?? true) {
      trail.insert(0, current); // Add to beginning
    }
    current = current.parent;
  }
  
  return trail;
}

NavItem? _findNavItemByPath(String path, List<NavItem> items) {
  for (final item in items) {
    if (item.path == path) return item;
    
    if (item.children != null) {
      final found = _findNavItemByPath(path, item.children!);
      if (found != null) return found;
    }
  }
  return null;
}
```

**Step 2: Breadcrumb Widget**

```dart
/// lib/layout/navigation/widgets/breadcrumbs.dart
class Breadcrumbs extends ConsumerWidget {
  final int maxItems;
  final String separator;
  
  const Breadcrumbs({
    this.maxItems = 5,
    this.separator = '/',
    super.key,
  });
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final breadcrumbs = ref.watch(breadcrumbsProvider);
    
    if (breadcrumbs.length <= 1) {
      return const SizedBox.shrink(); // Don't show on home
    }
    
    final displayCrumbs = _truncateIfNeeded(breadcrumbs, maxItems);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Row(
        children: _buildCrumbWidgets(context, ref, displayCrumbs),
      ),
    );
  }
  
  List<NavItem> _truncateIfNeeded(List<NavItem> crumbs, int max) {
    if (crumbs.length <= max) return crumbs;
    
    // Keep first, last, and ellipsis in middle
    return [
      crumbs.first,
      NavItem(id: 'ellipsis', path: '#', label: t(pt: '...', en: '...')),
      ...crumbs.sublist(crumbs.length - (max - 2)),
    ];
  }
  
  List<Widget> _buildCrumbWidgets(
    BuildContext context,
    WidgetRef ref,
    List<NavItem> crumbs,
  ) {
    final widgets = <Widget>[];
    
    for (int i = 0; i < crumbs.length; i++) {
      final crumb = crumbs[i];
      final isLast = i == crumbs.length - 1;
      
      // Separator
      if (i > 0) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(separator, style: const TextStyle(color: Colors.grey)),
          ),
        );
      }
      
      // Breadcrumb
      if (isLast || crumb.id == 'ellipsis') {
        widgets.add(
          Text(
            ref.tr(crumb.label),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        );
      } else {
        widgets.add(
          InkWell(
            onTap: () => context.go(crumb.path),
            child: Text(
              ref.tr(crumb.label),
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        );
      }
    }
    
    return widgets;
  }
}
```

---

## 🔐 Auth Flows

### Return-After-Auth Pattern

**Step 1: Save Return Path**

```dart
/// lib/navigation/extensions/navigation_extensions.dart
extension NavigationExtensions on BuildContext {
  /// Navigate to login, save current path to return after auth
  void navigateToLogin() {
    final currentPath = GoRouter.of(this).location;
    
    // Save return path in provider
    final container = ProviderScope.containerOf(this);
    container.read(returnToRouteProvider.notifier).state = currentPath;
    
    // Navigate to login
    go('/login');
  }
  
  /// Return to saved path after successful auth
  void returnFromAuth({String fallback = '/'}) {
    final container = ProviderScope.containerOf(this);
    final returnPath = container.read(returnToRouteProvider);
    
    // Clear saved path
    container.read(returnToRouteProvider.notifier).state = null;
    
    // Navigate to return path or fallback
    go(returnPath ?? fallback);
  }
}
```

**Step 2: Route Guards**

```dart
/// lib/navigation/config/router_config.dart
final router = GoRouter(
  redirect: (context, state) {
    final container = ProviderScope.containerOf(context);
    final isAuthenticated = container.read(authStateProvider).isAuthenticated;
    
    final currentPath = state.location;
    final navItem = _findNavItemByPath(currentPath, navigationConfig);
    final requiresAuth = navItem?.metadata?.requiresAuth ?? false;
    
    // Redirect to login if not authenticated and route requires auth
    if (requiresAuth && !isAuthenticated) {
      // Save return path
      container.read(returnToRouteProvider.notifier).state = currentPath;
      return '/login';
    }
    
    // Redirect to home if authenticated and on login page
    if (currentPath == '/login' && isAuthenticated) {
      return container.read(returnToRouteProvider) ?? '/';
    }
    
    return null; // No redirect
  },
  // ... routes
);
```

**Step 3: Login Page Usage**

```dart
class LoginPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            // Perform login
            await ref.read(authServiceProvider).login();
            
            // Return to saved path
            if (context.mounted) {
              context.returnFromAuth();
            }
          },
          child: const Text('Login'),
        ),
      ),
    );
  }
}
```

---

## 🛠️ Implementation Patterns

### 1. Main Layout Wrapper

```dart
/// lib/layout/widgets/main_layout.dart
class MainLayout extends ConsumerWidget {
  final Widget child;
  final bool showBreadcrumbs;
  
  const MainLayout({
    required this.child,
    this.showBreadcrumbs = true,
    super.key,
  });
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: const AppHeader(), // Custom header with navigation
      body: Column(
        children: [
          if (showBreadcrumbs) const Breadcrumbs(),
          Expanded(
            child: ScrollRestorationWrapper(
              routePath: GoRouter.of(context).location,
              child: child,
            ),
          ),
        ],
      ),
      floatingActionButton: const BackToTopButton(),
      bottomNavigationBar: const AppFooter(),
    );
  }
}
```

### 2. App Header with Gradient

```dart
/// lib/layout/widgets/app_header.dart
class AppHeader extends ConsumerStatefulWidget implements PreferredSizeWidget {
  const AppHeader({super.key});
  
  @override
  Size get preferredSize => const Size.fromHeight(80);
  
  @override
  ConsumerState<AppHeader> createState() => _AppHeaderState();
}

class _AppHeaderState extends ConsumerState<AppHeader> {
  final ScrollController _scrollController = ScrollController();
  bool _isScrolled = false;
  
  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }
  
  void _onScroll() {
    final isScrolled = _scrollController.offset > 10;
    if (isScrolled != _isScrolled) {
      setState(() => _isScrolled = isScrolled);
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final navItems = navigationConfig
      .where((item) => item.metadata?.showInNav ?? false)
      .toList()
      ..sort((a, b) => 
        (a.metadata?.order ?? 0).compareTo(b.metadata?.order ?? 0)
      );
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _isScrolled
            ? [Color(0xFF1E3A8A), Color(0xFF1E3A8A)] // Solid when scrolled
            : [Color(0xFF1E3A8A), Color(0xFF1E3A8A).withAlpha(230)],
        ),
        boxShadow: _isScrolled
          ? [BoxShadow(color: Colors.black26, blurRadius: 8)]
          : null,
      ),
      child: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const AppLogo(),
        actions: [
          AdaptiveNavigation(items: navItems),
          const SizedBox(width: 16),
          const LanguageSwitcher(),
          const SizedBox(width: 8),
          const ThemeToggleIcon(),
          const SizedBox(width: 16),
        ],
      ),
    );
  }
}
```

### 3. Mobile Menu with Slide Animation

```dart
/// lib/layout/navigation/widgets/mobile_menu.dart
class MobileMenu extends ConsumerStatefulWidget {
  final bool isOpen;
  final VoidCallback onClose;
  
  const MobileMenu({
    required this.isOpen,
    required this.onClose,
    super.key,
  });
  
  @override
  ConsumerState<MobileMenu> createState() => _MobileMenuState();
}

class _MobileMenuState extends ConsumerState<MobileMenu>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(1, 0), // Off screen right
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));
  }
  
  @override
  void didUpdateWidget(MobileMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }
  
  @override
  Widget build(BuildContext context) {
    if (!widget.isOpen && _controller.isDismissed) {
      return const SizedBox.shrink();
    }
    
    final navItems = navigationConfig
      .where((item) => item.metadata?.showInNav ?? false)
      .toList();
    
    return Stack(
      children: [
        // Backdrop
        GestureDetector(
          onTap: widget.onClose,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 300),
            opacity: widget.isOpen ? 1.0 : 0.0,
            child: Container(
              color: Colors.black54,
            ),
          ),
        ),
        
        // Menu Panel
        Align(
          alignment: Alignment.topRight,
          child: SlideTransition(
            position: _slideAnimation,
            child: Container(
              width: 280,
              height: double.infinity,
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.white, Color(0xFFF5F5F5)],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  const BoxShadow(
                    color: Colors.black26,
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.grey),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Menu',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: widget.onClose,
                        ),
                      ],
                    ),
                  ),
                  
                  // Navigation Items
                  Expanded(
                    child: ListView.builder(
                      itemCount: navItems.length,
                      itemBuilder: (context, index) {
                        final item = navItems[index];
                        final currentPath = GoRouter.of(context).location;
                        final isActive = currentPath == item.path;
                        
                        return ListTile(
                          title: Text(ref.tr(item.label)),
                          selected: isActive,
                          selectedTileColor: Colors.blue.withAlpha(25),
                          onTap: () {
                            context.go(item.path);
                            widget.onClose();
                          },
                        );
                      },
                    ),
                  ),
                  
                  // Footer
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('TileStories © 2024'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
```

### 4. Back to Top Button

```dart
/// lib/layout/widgets/back_to_top_button.dart
class BackToTopButton extends ConsumerStatefulWidget {
  final double showAfter;
  
  const BackToTopButton({
    this.showAfter = 200,
    super.key,
  });
  
  @override
  ConsumerState<BackToTopButton> createState() => _BackToTopButtonState();
}

class _BackToTopButtonState extends ConsumerState<BackToTopButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  bool _isVisible = false;
  double _scrollProgress = 0.0;
  
  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    // Listen to scroll position
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final scrollController = PrimaryScrollController.of(context);
      scrollController?.addListener(_onScroll);
    });
  }
  
  void _onScroll() {
    final scrollController = PrimaryScrollController.of(context);
    if (scrollController == null) return;
    
    final offset = scrollController.offset;
    final maxScroll = scrollController.position.maxScrollExtent;
    
    final progress = maxScroll > 0 ? (offset / maxScroll).clamp(0.0, 1.0) : 0.0;
    final shouldShow = offset > widget.showAfter;
    
    if (shouldShow != _isVisible) {
      setState(() => _isVisible = shouldShow);
      if (shouldShow) {
        _fadeController.forward();
      } else {
        _fadeController.reverse();
      }
    }
    
    if (progress != _scrollProgress) {
      setState(() => _scrollProgress = progress);
    }
  }
  
  void _scrollToTop() {
    final scrollController = PrimaryScrollController.of(context);
    scrollController?.animateTo(
      0,
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOutCubic,
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeController,
      child: FloatingActionButton(
        onPressed: _scrollToTop,
        tooltip: 'Voltar ao topo',
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Progress ring
            SizedBox(
              width: 48,
              height: 48,
              child: CircularProgressIndicator(
                value: _scrollProgress,
                strokeWidth: 3,
                backgroundColor: Colors.grey.withAlpha(50),
                valueColor: AlwaysStoppedAnimation(
                  Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            // Arrow icon
            const Icon(Icons.arrow_upward),
          ],
        ),
      ),
    );
  }
  
  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }
}
```

---

## ✅ Best Practices

### 1. **Use Centralized Navigation Config**
- ✅ Single source of truth for all routes, menus, breadcrumbs
- ✅ Easier to maintain and refactor
- ✅ Prevents route/menu mismatches
- ❌ Avoid duplicating routes in multiple files

### 2. **Leverage Flutter Built-ins**
- ✅ Use go_router for routing (web support, type safety)
- ✅ Use ScrollController with PageStorageKey for scroll restoration
- ✅ Use LayoutBuilder for responsive layouts
- ✅ Use SliverAppBar for simple sticky headers
- ❌ Don't reinvent Flutter's wheel unless necessary

### 3. **Riverpod for Navigation State**
- ✅ Type-safe, compile-time checked
- ✅ Easy testing with ProviderContainer
- ✅ Great dev tools support
- ✅ Works well with go_router

### 4. **Scroll Restoration Strategy**
- ✅ Always restore on POP navigation
- ✅ Always scroll to top on PUSH navigation
- ✅ Use PageStorageKey for tabs/pageviews
- ✅ Save scroll position before navigation
- ❌ Don't restore scroll on REPLACE navigation

### 5. **Adaptive Navigation**
- ✅ Use LayoutBuilder to measure available width
- ✅ Calculate breakpoints based on content, not device
- ✅ Provide smooth transitions between modes
- ✅ Test on multiple screen sizes
- ❌ Don't hardcode pixel breakpoints without testing

### 6. **i18n Integration**
- ✅ Use existing TranslatableString for nav labels
- ✅ Use ref.tr() extension for translations
- ✅ Support label and labelShort variants
- ✅ Test with longest translations (usually PT)

### 7. **Performance**
- ✅ Use const constructors wherever possible
- ✅ Avoid rebuilding entire tree on scroll
- ✅ Use AnimatedBuilder for scroll animations
- ✅ Lazy-load routes with go_router
- ❌ Don't listen to scroll in main widget tree

### 8. **Accessibility**
- ✅ Provide semantic labels for icon buttons
- ✅ Support keyboard navigation
- ✅ Maintain focus order
- ✅ Test with screen readers
- ✅ Sufficient color contrast (WCAG AA)

### 9. **Testing Strategy**
- ✅ Test navigation flows (push, pop, replace)
- ✅ Test scroll restoration on all routes
- ✅ Test responsive breakpoints
- ✅ Test auth guard redirects
- ✅ Widget tests for individual components
- ✅ Integration tests for complete flows

### 10. **Code Organization**
```
lib/
├── navigation/
│   ├── models/
│   │   ├── nav_item.dart
│   │   └── navigation_state.dart
│   ├── config/
│   │   ├── navigation_config.dart
│   │   └── router_config.dart
│   ├── providers/
│   │   └── navigation_providers.dart
│   ├── observers/
│   │   └── navigation_observer.dart
│   ├── utils/
│   │   ├── breadcrumb_helpers.dart
│   │   └── navigation_helpers.dart
│   └── extensions/
│       └── navigation_extensions.dart
├── layout/
│   ├── widgets/
│   │   ├── main_layout.dart
│   │   ├── app_header.dart
│   │   ├── app_footer.dart
│   │   ├── breadcrumbs.dart
│   │   ├── back_to_top_button.dart
│   │   ├── mobile_menu.dart
│   │   └── adaptive_navigation.dart
│   ├── sticky/          # Only if using custom sticky
│   │   ├── config/
│   │   ├── providers/
│   │   └── widgets/
│   └── utils/
│       └── scroll_restoration.dart
```

---

## 🎯 Quick Reference

### When to Use What

| Feature              | Simple App   | Medium App      | Complex App        |
| -------------------- | ------------ | --------------- | ------------------ |
| **Routing**          | Named routes | go_router       | go_router + nested |
| **Navigation State** | Local state  | Riverpod        | Riverpod + history |
| **Scroll Restore**   | Not needed   | PageStorageKey  | Full restoration   |
| **Sticky Headers**   | SliverAppBar | SliverAppBar    | Custom system      |
| **Breadcrumbs**      | Not needed   | Simple provider | Auto-generated     |
| **Adaptive Nav**     | MediaQuery   | LayoutBuilder   | Full responsive    |
| **Auth**             | Simple guard | Redirect logic  | Full flow tracking |

### Common Pitfalls

1. ❌ **Not using go_router for web apps** → Use go_router from the start
2. ❌ **Hardcoding routes in multiple places** → Use centralized config
3. ❌ **Not testing scroll restoration** → Test POP and PUSH separately
4. ❌ **Forgetting mobile menu scroll lock** → Lock body scroll when menu open
5. ❌ **Not handling deep links** → Configure go_router for all paths
6. ❌ **Using context after async** → Always check `context.mounted`
7. ❌ **Not disposing controllers** → Always dispose in dispose()
8. ❌ **Rebuilding on every scroll** → Use AnimatedBuilder or listeners

---

## 📚 Further Reading

- [go_router documentation](https://pub.dev/packages/go_router)
- [Riverpod navigation](https://riverpod.dev/docs/cookbooks/navigation)
- [Flutter scroll patterns](https://docs.flutter.dev/cookbook/lists/mixed-list)
- [Responsive layouts](https://docs.flutter.dev/ui/layout/responsive)
- [Material Design navigation](https://m3.material.io/components/navigation-drawer)

---

**Last Updated**: 2024  
**For**: TileStories Flutter App  
**Maintained**: AI Agent Context System
