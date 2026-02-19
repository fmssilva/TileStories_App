# 📋 Layout & Navigation - Quick Reference

**Full Plan**: See `LAYOUT_NAV_PLAN.md`

---

## 🎯 Current Problem

We have **TWO COMPLETE NAVIGATION SYSTEMS** fighting each other:

### System 1: Old Layout-Based (lib/layout/widgets/)
- `main_layout.dart` wraps each route individually
- `app_header.dart` with embedded navigation
- `adaptive_navigation.dart` calculates tab/hamburger mode
- `navigation_manager.dart` renders navigation
- `mobile_menu.dart` for mobile drawer

### System 2: New Navigation-Based (lib/navigation/)
- `adaptive_shell.dart` via ShellRoute wraps all routes
- `adaptive_app_bar.dart` responsive header
- `bottom_nav_bar.dart` mobile navigation
- `desktop_sidebar.dart` desktop navigation
- `app_drawer.dart` mobile drawer

### ⚠️ **These cannot coexist** - Router can only have ONE wrapper!

---

## ✅ Solution: Unified System

### Clear Separation of Concerns

```
NAVIGATION LAYER (lib/navigation/)
├─ Routing logic
├─ Route definitions  
├─ Navigation state
└─ Route guards

LAYOUT LAYER (lib/layout/)
├─ Page structure
├─ Responsive UI components
├─ Navigation UI placement
└─ Layout modes

PAGES (lib/domains/)
├─ Content
├─ Business logic
└─ User interactions
```

---

## 🏗️ New Structure

```
lib/navigation/               # ROUTING LOGIC ONLY
├── config/
│   ├── navigation_config.dart    ✅ KEEP
│   └── router_config.dart        ✅ KEEP (modify to use ShellRoute)
├── models/                   ✅ KEEP
├── providers/                ✅ KEEP
├── observers/                ✅ KEEP
├── utils/                    ✅ KEEP
└── extensions/               ✅ KEEP

lib/layout/                   # UI STRUCTURE
├── shells/                   🆕 NEW
│   ├── adaptive_shell.dart       (unified responsive shell)
│   ├── fullscreen_shell.dart     (AR/media - no chrome)
│   └── minimal_shell.dart        (reading mode - minimal chrome)
├── components/               🆕 RENAMED from widgets/
│   ├── headers/              🆕 NEW
│   │   ├── adaptive_app_bar.dart
│   │   └── header_icons_group.dart
│   ├── navigation/           🆕 NEW (moved from lib/navigation/components/)
│   │   ├── bottom_nav_bar.dart
│   │   ├── navigation_rail.dart
│   │   ├── sidebar.dart
│   │   └── drawer.dart
│   └── chrome/               🆕 NEW
│       ├── breadcrumbs.dart
│       ├── footer.dart
│       └── back_to_top_button.dart
├── models/                   🆕 NEW
│   └── layout_mode.dart          (standard/minimal/fullscreen/floating)
└── providers/                🆕 NEW
    └── layout_providers.dart     (layout configuration state)
```

---

## 🗑️ Files to DELETE

| File                                          | Reason                              |
| --------------------------------------------- | ----------------------------------- |
| `lib/layout/widgets/main_layout.dart`         | ❌ Replaced by adaptive_shell.dart   |
| `lib/layout/widgets/app_header.dart`          | ❌ Replaced by adaptive_app_bar.dart |
| `lib/layout/widgets/adaptive_navigation.dart` | ❌ Logic moved to shell              |
| `lib/layout/widgets/navigation_manager.dart`  | ❌ Logic moved to shell              |
| `lib/layout/widgets/mobile_menu.dart`         | ❌ Replaced by drawer.dart           |
| `lib/layout/widgets/mobile_menu_button.dart`  | ❌ Integrated into drawer            |
| `lib/navigation/demo/*.backup`                | ❌ Backup files                      |

---

## 🔄 Migration Strategy

### Phase 1: Foundation (Week 1)
1. Create `layout/models/layout_mode.dart`
2. Create `layout/providers/layout_providers.dart`
3. Update `nav_item.dart` to include layout config

### Phase 2: New Shell (Week 2)
4. Create new `layout/shells/adaptive_shell.dart`
5. Keep old system running (feature flag)
6. Test new shell in isolation

### Phase 3: Component Migration (Week 3)
7. Move navigation components to `layout/components/navigation/`
8. Test each component

### Phase 4: Router Switch (Week 4)
9. Update `router_config.dart` to use ShellRoute
10. Test all routes

### Phase 5: Cleanup (Week 5)
11. Delete old files
12. Update imports
13. Run regression tests

### Phase 6: Polish (Week 6)
14. Add scroll restoration
15. Performance optimization
16. Documentation

---

## 🎨 Key Concepts

### Layout Modes

```dart
enum LayoutMode {
  standard,    // Full chrome (header, nav, footer, breadcrumbs)
  minimal,     // Header only (reading mode)
  fullscreen,  // No chrome (AR viewer, media player)
  floating,    // Floating button only (maps, galleries)
}
```

### Route-Based Configuration

```dart
NavItem(
  path: '/ar-viewer',
  metadata: NavMetadata(
    layoutConfig: LayoutConfig.fullscreen(), // No navigation!
  ),
)

NavItem(
  path: '/explore',
  metadata: NavMetadata(
    layoutConfig: LayoutConfig.standard(), // Full navigation
  ),
)
```

### ShellRoute Pattern

```dart
GoRouter(
  routes: [
    ShellRoute(
      builder: (context, state, child) => AdaptiveShell(body: child),
      routes: [
        GoRoute(path: '/', builder: (_, __) => HomePage()),
        GoRoute(path: '/explore', builder: (_, __) => ExplorePage()),
      ],
    ),
  ],
)
```

**Benefits**:
- ✅ Navigation UI persists across routes
- ✅ Maintains navigation state
- ✅ Smooth transitions
- ✅ Single layout instance

---

## 📱 Responsive Patterns

### Material Design 3 Window Classes

| Width      | Device       | Navigation                 |
| ---------- | ------------ | -------------------------- |
| <600px     | Mobile       | Bottom nav + Drawer        |
| 600-840px  | Tablet       | Navigation rail            |
| 840-1200px | Desktop      | Navigation rail or Sidebar |
| >1200px    | Wide Desktop | Sidebar (persistent)       |

### Implementation

```dart
// In AdaptiveShell
Widget build(BuildContext context) {
  return Scaffold(
    drawer: context.isMobile ? AppDrawer() : null,
    body: Row(
      children: [
        if (context.isDesktop) DesktopSidebar(),
        if (context.isTablet) TabletNavigationRail(),
        Expanded(child: widget.body),
      ],
    ),
    bottomNavigationBar: context.isMobile ? BottomNavBar() : null,
  );
}
```

---

## ✅ Success Criteria

### Code Quality
- [ ] Zero code duplication
- [ ] Clear separation of concerns
- [ ] Single responsibility per file
- [ ] All files under 300 lines
- [ ] Comprehensive documentation

### Architecture
- [ ] Navigation handles routing only
- [ ] Layout handles structure only
- [ ] Pages handle content only
- [ ] Clear module boundaries

### UX
- [ ] Smooth navigation transitions
- [ ] Correct nav UI for all screen sizes
- [ ] No glitches during resize
- [ ] Intuitive patterns
- [ ] Accessibility compliant

### Performance
- [ ] Navigation doesn't rebuild unnecessarily
- [ ] Scroll position restored
- [ ] No jank during transitions
- [ ] Fast route changes

---

## 🎓 Best Practices Applied

1. ✅ **ShellRoute** for persistent navigation
2. ✅ **Provider-based** layout configuration
3. ✅ **Width-based** breakpoints (not orientation)
4. ✅ **Layout modes** for different page types
5. ✅ **Component composition** over monolithic widgets
6. ✅ **Separation of concerns** (Navigation ≠ Layout ≠ Content)
7. ✅ **Incremental migration** over big bang rewrite
8. ✅ **Universal responsive design** (web + mobile + desktop)

---

## 🚀 Next Steps

1. **Review** this plan with team
2. **Start** with Phase 1 (foundation)
3. **Test** incrementally after each phase
4. **Document** learnings and decisions
5. **Iterate** based on feedback

---

**See LAYOUT_NAV_PLAN.md for full details**
