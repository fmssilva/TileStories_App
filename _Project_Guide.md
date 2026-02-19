# 🏗️ TileStories - Project Guide (Current Implementation)

**Last Updated:** 2026-02-13  
**Project:** Grande Panorama de Lisboa AR App  
**Architecture:** Domain-Centric with Clean Architecture  
**Current Status:** MVP Phase - Panorama Domain Implemented

---

## 📊 IMPLEMENTATION STATUS

**✅ Completed:** Core i18n System + Panorama Domain (MVP)  
**🚧 In Progress:** Testing & Validation  
**📋 Planned:** 13 Additional Domains (see FUTURE_ARCHITECTURE.md)

---

## 🎯 CURRENT PROJECT STRUCTURE

```
mobile_app/
├── lib/
│   ├── main.dart                           ✅ App entry point
│   │
│   ├── core/                               ✅ Core infrastructure
│   │   └── i18n/                          ✅ Internationalization
│   │       ├── models/
│   │       │   ├── language.dart          ✅ Language enum (PT/EN)
│   │       │   └── translatable_string.dart ✅ Bilingual string model
│   │       ├── providers/
│   │       │   └── language_provider.dart ✅ Riverpod language state
│   │       ├── utils/
│   │       │   └── language_storage.dart  ✅ SharedPreferences persistence
│   │       ├── extensions/
│   │       │   └── context_extensions.dart ✅ ref.tr() & ref.language
│   │       └── widgets/
│   │           └── language_switcher.dart ✅ Language selector UI
│   │
│   └── domains/                            ✅ Business logic domains
│       └── panorama/                      ✅ Interactive panorama viewer
│           ├── models/
│           │   ├── poi.dart               ✅ POI model with i18n
│           │   ├── poi.freezed.dart       ✅ Generated immutable model
│           │   └── poi.g.dart             ✅ Generated JSON serialization
│           ├── repositories/
│           │   └── pois_repository.dart   ✅ POI data access
│           ├── providers/
│           │   └── panorama_providers.dart ✅ State management
│           ├── widgets/
│           │   ├── poi_marker.dart        ✅ Map marker widget
│           │   ├── poi_info_sheet.dart    ✅ Detail bottom sheet
│           │   └── panorama_with_pois.dart ✅ Main viewer
│           ├── pages/
│           │   └── panorama_page.dart     ✅ Main screen
│           └── panorama_domain.dart       ✅ Public API
│
├── assets/
│   ├── data/
│   │   └── pois_new.json                  ✅ POI database (10 items)
│   └── images/
│       └── panorama_full.jpg              ⚠️ NEEDS TO BE ADDED
│
└── pubspec.yaml                            ✅ Dependencies configured
```

---

## 🌍 CORE SYSTEM: i18n (Internationalization)

### Overview
Inline translation system without external files. All text uses `TranslatableString` with PT/EN content.

### Key Components

#### 1. Language Enum
```dart
enum Language {
  portuguese,  // Default
  english;
  
  String get emoji => this == portuguese ? '🇵🇹' : '🇬🇧';
  String get displayName => this == portuguese ? 'Português' : 'English';
}
```

#### 2. TranslatableString Model
```dart
@freezed
class TranslatableString with _$TranslatableString {
  const factory TranslatableString({
    required String pt,  // Portuguese text
    required String en,  // English text
  }) = _TranslatableString;
  
  String translate(Language lang) => lang == Language.portuguese ? pt : en;
}

// Shorthand helper
TranslatableString t({required String pt, required String en}) =>
    TranslatableString(pt: pt, en: en);
```

#### 3. Language Provider (Riverpod)
```dart
final languageProvider = StateNotifierProvider<LanguageNotifier, Language>(
  (ref) => LanguageNotifier(),
);

class LanguageNotifier extends StateNotifier<Language> {
  LanguageNotifier() : super(Language.portuguese) {
    _loadStoredLanguage(); // Load from SharedPreferences
  }
  
  Future<void> setLanguage(Language language) async {
    state = language;
    await LanguageStorage.saveLanguage(language);
  }
}
```

#### 4. WidgetRef Extensions
```dart
extension I18nWidgetRef on WidgetRef {
  Language get language => watch(languageProvider);
  String tr(TranslatableString text) => text.translate(language);
}
```

### Usage Examples

#### In UI Components:
```dart
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Text(ref.tr(t(
      pt: 'Olá Mundo',
      en: 'Hello World',
    )));
  }
}
```

#### In Data Models:
```dart
@freezed
class POI with _$POI {
  const factory POI({
    required String id,
    required TranslatableString name,
    required TranslatableString description,
  }) = _POI;
}

// Usage
Text(ref.tr(poi.name))
```

#### Language Switching:
```dart
// Change language
await ref.read(languageProvider.notifier).setLanguage(Language.english);

// Toggle
final current = ref.read(languageProvider);
final newLang = current == Language.portuguese 
    ? Language.english 
    : Language.portuguese;
await ref.read(languageProvider.notifier).setLanguage(newLang);
```

---

## 🏛️ DOMAIN: Panorama

### Overview
Interactive panorama viewer showing 18th-century Lisbon with historical POIs (Points of Interest).

### Features
- ✅ Pan/zoom panorama image (PhotoView)
- ✅ 10 POIs with bilingual content
- ✅ Color-coded markers (green=survived 1755 earthquake, red=destroyed)
- ✅ Bottom sheet with POI details
- ✅ Toggle POI visibility
- ✅ Legend overlay
- ✅ Statistics counter
- ✅ Info dialog with instructions
- ✅ Language switcher in AppBar

### Data Model

#### POI (Point of Interest)
```dart
@freezed
class POI with _$POI {
  const factory POI({
    required String id,                      // Unique ID
    required TranslatableString name,        // Building name (PT/EN)
    required String category,                // "power"/"religious"/"civil"/"maritime"
    required double x,                       // Position X (0.0-1.0)
    required double y,                       // Position Y (0.0-1.0)
    required TranslatableString description, // Historical info (PT/EN)
    required bool survived1755,              // Earthquake survival status
  }) = _POI;
}

enum POICategory {
  power,      // 👑 Castles, palaces
  religious,  // ⛪ Churches, monasteries
  civil,      // 🏛️ Public buildings
  maritime;   // ⚓ Ports, warehouses
}
```

### State Management

#### Providers:
```dart
// Repository singleton
final poisRepositoryProvider = Provider<POIsRepository>((ref) => POIsRepository());

// Async POI list
final poisProvider = FutureProvider<List<POI>>((ref) async {
  final repo = ref.watch(poisRepositoryProvider);
  return repo.loadPOIs();
});

// Selected POI (nullable)
final selectedPOIProvider = StateProvider<POI?>((ref) => null);

// Show/hide toggle
final showPOIsProvider = StateProvider<bool>((ref) => true);
```

### Widget Architecture

#### 1. PanoramaPage (Main Screen)
```dart
class PanoramaPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final poisAsync = ref.watch(poisProvider);
    final showPOIs = ref.watch(showPOIsProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(ref.tr(t(pt: 'Grande Panorama de Lisboa', en: '...'))),
        actions: [
          LanguageSwitcher(),
          IconButton(/* visibility toggle */),
          IconButton(/* info dialog */),
        ],
      ),
      body: poisAsync.when(
        data: (pois) => _buildPanoramaView(pois, showPOIs),
        loading: () => CircularProgressIndicator(),
        error: (e, s) => ErrorWidget(),
      ),
    );
  }
}
```

#### 2. PanoramaWithPOIs (Viewer)
```dart
class PanoramaWithPOIs extends StatefulWidget {
  final List<POI> pois;
  final Function(POI) onPOITap;
  final bool showPOIs;
  
  // Uses PhotoView for zoom/pan
  // Listens to transformation changes
  // Recalculates marker positions
}
```

#### 3. POIMarker (Map Pin)
```dart
class POIMarker extends ConsumerWidget {
  final POI poi;
  final VoidCallback onTap;
  
  // Circular marker with:
  // - Color coding (green/red)
  // - Category emoji icon
  // - Tooltip with translated name
}
```

#### 4. POIInfoSheet (Details)
```dart
class POIInfoSheet extends ConsumerWidget {
  final POI poi;
  
  // Bottom sheet showing:
  // - Translated name
  // - Category icon
  // - Survival status badge
  // - Translated description
  // - Action buttons (TODO)
}
```

### Data Flow

```
assets/data/pois_new.json
          ↓
    POIsRepository
          ↓
   poisProvider (FutureProvider)
          ↓
    PanoramaPage (watches)
          ↓
  PanoramaWithPOIs (renders)
          ↓
    POIMarker × 10 (interactive)
          ↓
   POIInfoSheet (on tap)
```

### JSON Data Format

```json
[
  {
    "id": "1",
    "name": {
      "pt": "Castelo de São Jorge",
      "en": "St. George's Castle"
    },
    "category": "power",
    "x": 0.72,
    "y": 0.35,
    "description": {
      "pt": "Fortificação moura do século XI...",
      "en": "Moorish fortification from 11th century..."
    },
    "survived1755": true
  }
]
```

---

## 🔧 TECHNICAL PATTERNS

### 1. Riverpod State Management

#### Provider Types Used:
```dart
// Singleton service
final myServiceProvider = Provider<MyService>((ref) => MyService());

// Async data
final dataProvider = FutureProvider<Data>((ref) async {
  return await loadData();
});

// Mutable state
final counterProvider = StateProvider<int>((ref) => 0);

// Complex state with logic
final myNotifierProvider = StateNotifierProvider<MyNotifier, MyState>(
  (ref) => MyNotifier(),
);
```

#### Usage in Widgets:
```dart
// ConsumerWidget
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dataProvider);  // Rebuild on change
    final service = ref.read(serviceProvider);  // No rebuild
    
    return ElevatedButton(
      onPressed: () {
        ref.read(counterProvider.notifier).state++;
      },
    );
  }
}

// ConsumerStatefulWidget
class MyStatefulWidget extends ConsumerStatefulWidget {
  @override
  ConsumerState<MyStatefulWidget> createState() => _MyStatefulWidgetState();
}

class _MyStatefulWidgetState extends ConsumerState<MyStatefulWidget> {
  @override
  Widget build(BuildContext context) {
    // ref available here
  }
}
```

### 2. Freezed Data Classes

#### Basic Model:
```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'model.freezed.dart';
part 'model.g.dart';

@freezed
class MyModel with _$MyModel {
  const factory MyModel({
    required String id,
    required String name,
    @Default(0) int count,
  }) = _MyModel;
  
  factory MyModel.fromJson(Map<String, dynamic> json) => 
      _$MyModelFromJson(json);
}
```

#### Usage:
```dart
// Create
final model = MyModel(id: '1', name: 'Test');

// Modify (immutable - creates new instance)
final updated = model.copyWith(count: 5);

// Equality
if (model1 == model2) { /* same values */ }

// JSON
final json = model.toJson();
final model2 = MyModel.fromJson(json);
```

### 3. Widget Composition

#### Small, Focused Widgets:
```dart
// ❌ BAD: Monolithic widget
class BigWidget extends StatelessWidget {
  Widget build(context) {
    return Container(
      // 200 lines of UI...
    );
  }
}

// ✅ GOOD: Composed widgets
class MyPage extends StatelessWidget {
  Widget build(context) {
    return Column(
      children: [
        _Header(),
        _Content(),
        _Footer(),
      ],
    );
  }
}

class _Header extends StatelessWidget { /* ... */ }
class _Content extends StatelessWidget { /* ... */ }
class _Footer extends StatelessWidget { /* ... */ }
```

### 4. Repository Pattern

```dart
class MyRepository {
  List<Item>? _cache;
  
  Future<List<Item>> getAll() async {
    if (_cache != null) return _cache!;
    
    final json = await rootBundle.loadString('assets/data.json');
    final list = json.decode(json) as List;
    _cache = list.map((e) => Item.fromJson(e)).toList();
    return _cache!;
  }
  
  void clearCache() => _cache = null;
}
```

---

## 🎨 UI/UX PATTERNS

### Material Design 3
```dart
ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: Color(0xFF1E3A8A),  // Deep blue
    brightness: Brightness.light,
  ),
  useMaterial3: true,
)
```

### Responsive Overlays
```dart
Stack(
  children: [
    MainContent(),
    Positioned(top: 16, right: 16, child: Legend()),
    Positioned(bottom: 16, left: 16, child: Stats()),
  ],
)
```

### Modal Bottom Sheets
```dart
showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  builder: (context) => MySheet(),
);
```

### Async State Handling
```dart
asyncValue.when(
  data: (data) => SuccessWidget(data),
  loading: () => LoadingWidget(),
  error: (error, stack) => ErrorWidget(error),
)
```

---

## 📝 CODING CONVENTIONS

### Naming
- **Files:** `snake_case.dart`
- **Classes:** `PascalCase`
- **Variables/Functions:** `camelCase`
- **Constants:** `lowerCamelCase`
- **Private:** `_prefixUnderscore`
- **Providers:** `descriptiveNameProvider`

### File Structure
```dart
// 1. Imports (grouped)
import 'dart:async';                      // Dart SDK
import 'package:flutter/material.dart';   // Flutter
import 'package:riverpod/riverpod.dart';  // Packages

import '../../core/...';                  // Relative

// 2. Part directives
part 'file.freezed.dart';
part 'file.g.dart';

// 3. Constants
const kMyConstant = 42;

// 4. Providers
final myProvider = Provider(...);

// 5. Classes
class MyClass {}

// 6. Extensions
extension MyExtension on MyClass {}
```

### Documentation
```dart
/// Public API documentation (shows in IDE)
/// 
/// [param]: Parameter description
/// Returns: What it returns
```

### @index Tags
```dart
/// @index-<type> <name>
/// @layer <layer-path>
/// @description <what-it-does>
/// @depends-on <dependencies>
```

---

## 🚀 DEVELOPMENT WORKFLOW

### Initial Setup
```bash
# Clone repo
git clone <repo-url>
cd TileStories_App/mobile_app

# Get dependencies
flutter pub get

# Generate code
flutter pub run build_runner build --delete-conflicting-outputs

# Run app
flutter run -d windows  # or -d chrome for web
```

### Daily Development
```bash
# Run with hot reload
flutter run

# In app: Press 'r' to hot reload, 'R' to hot restart

# Generate code after model changes
flutter pub run build_runner build --delete-conflicting-outputs

# Format code
dart format .

# Analyze
flutter analyze
```

### Regenerate Summaries
```bash
# From project root
dart run PROJECT_GUIDES/SUMMARY_FILES/Summaries_Maker.dart
```

### Testing
```bash
# Unit tests
flutter test

# Widget tests
flutter test test/widgets/

# Check coverage
flutter test --coverage
```

---

## 📚 LEARNING RESOURCES

### Official Docs
- [Flutter Documentation](https://flutter.dev/docs)
- [Riverpod Documentation](https://riverpod.dev)
- [Freezed Documentation](https://pub.dev/packages/freezed)

### Key Concepts to Master
1. **StatelessWidget vs StatefulWidget vs ConsumerWidget**
2. **Riverpod providers (Provider, StateProvider, FutureProvider)**
3. **Freezed immutability and copyWith**
4. **Async/await and Futures**
5. **Widget composition patterns**

### Project-Specific Patterns
1. **Inline i18n with TranslatableString**
2. **ref.tr() for translations**
3. **Domain-centric folder structure**
4. **Repository pattern for data access**
5. **@index tags for AI context**

---

## 🎯 NEXT STEPS

### Immediate (This Week)
1. Add panorama image to assets
2. Test app on device
3. Validate all features work
4. Fix any issues

### Short-term (2 Weeks)
1. Implement action buttons (More Info, Map, Share)
2. Add error boundaries
3. Performance testing
4. Gather user feedback

### Medium-term (1-2 Months)
1. Design second domain (Buildings or AR)
2. Implement following same patterns
3. Add unit tests
4. CI/CD setup

---

## 📞 SUPPORT & TROUBLESHOOTING

### Common Issues

#### "Build runner fails"
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

#### "Hot reload not working"
```bash
# Press 'R' for hot restart instead of 'r'
```

#### "Providers not found"
```bash
# Ensure ProviderScope at app root in main.dart
```

#### "Translations not updating"
```bash
# Check ref.watch(languageProvider) is called
# Verify widget extends ConsumerWidget
```

---

**For full 14-domain architecture vision, see:** `FUTURE_ARCHITECTURE.md`  
**For current implementation status, see:** `PROJECT_STATUS.md`  
**For AI agent workflow, see:** `PROJECT_CONTEXT_GUIDE.md`

---

## 🧭 NAVIGATION & LAYOUT SYSTEM (Phase 1-3 Complete)

### Overview
Complete professional navigation system with routing, layout, auth flows, and responsive design. Built using go_router, Riverpod, and Flutter's Sliver widgets for optimal UX.

### Architecture Layers

```
┌─────────────────────────────────────────────────────────────┐
│                    NAVIGATION SYSTEM                         │
├─────────────────────────────────────────────────────────────┤
│  Layer 1: ROUTING FOUNDATION (Phase 1)                      │
│  - go_router configuration                                   │
│  - NavItem model (route definitions)                         │
│  - Navigation providers (state management)                   │
│  - Navigation observer (scroll restoration)                  │
├─────────────────────────────────────────────────────────────┤
│  Layer 2: LAYOUT SYSTEM (Phase 2)                           │
│  - MainLayout (SliverAppBar + ScrollView)                   │
│  - AdaptiveNavigation (responsive: tabs/partial/hamburger)  │
│  - AppHeader (gradient header with branding)                │
│  - Breadcrumbs (hierarchical navigation)                    │
│  - MobileMenu (slide-in drawer)                             │
│  - BackToTopButton (scroll progress indicator)              │
│  - AppFooter (branding + version)                           │
├─────────────────────────────────────────────────────────────┤
│  Layer 3: UTILITIES & AUTH (Phase 3)                        │
│  - Navigation helpers (utility functions)                    │
│  - Navigation extensions (convenience methods)              │
│  - Auth provider (state management)                         │
│  - Auth guard (route protection)                            │
│  - Login/Profile pages (auth flows)                         │
└─────────────────────────────────────────────────────────────┘
```

### Folder Structure

```
lib/
├── navigation/                          ✅ Navigation system
│   ├── config/
│   │   ├── navigation_config.dart      ✅ Route definitions (single source)
│   │   └── router_config.dart          ✅ go_router setup
│   ├── models/
│   │   ├── nav_item.dart               ✅ Route model with metadata
│   │   ├── nav_item.freezed.dart       ✅ Generated immutable
│   │   ├── navigation_state.dart       ✅ Navigation state model
│   │   └── navigation_state.freezed.dart ✅ Generated
│   ├── providers/
│   │   └── navigation_providers.dart   ✅ Riverpod state (route, history, scroll)
│   ├── observers/
│   │   └── navigation_observer.dart    ✅ Scroll restoration logic
│   ├── utils/
│   │   └── navigation_helpers.dart     ✅ Utility functions (Phase 3)
│   ├── extensions/
│   │   └── navigation_extensions.dart  ✅ Context/WidgetRef extensions (Phase 3)
│   └── navigation.dart                 ✅ Public API barrel file
│
├── layout/                              ✅ Layout components
│   ├── widgets/
│   │   ├── main_layout.dart            ✅ Main app layout wrapper
│   │   ├── app_header.dart             ✅ Gradient header with logo
│   │   ├── adaptive_navigation.dart    ✅ Responsive nav (3 modes)
│   │   ├── breadcrumbs.dart            ✅ Hierarchical breadcrumbs
│   │   ├── mobile_menu.dart            ✅ Slide-in drawer
│   │   ├── mobile_menu_button.dart     ✅ Hamburger button
│   │   ├── back_to_top_button.dart     ✅ Scroll to top with progress
│   │   └── app_footer.dart             ✅ Footer with branding
│   └── layout.dart                     ✅ Public API barrel file
│
└── domains/
    └── auth/                            ✅ Authentication domain (Phase 3)
        ├── providers/
        │   └── auth_provider.dart      ✅ Auth state management
        ├── widgets/
        │   └── auth_guard.dart         ✅ Route protection widget
        └── pages/
            ├── login_page.dart         ✅ Login UI
            └── profile_page.dart       ✅ Protected profile page
```

### Phase 1: Routing Foundation

**KEY FILES:**

1. **`navigation/models/nav_item.dart`** (260 lines)
   - NavItem model with freezed (immutable)
   - Properties: id, path, label, icon, builder, metadata, children
   - Metadata: showInNav, requiresAuth, order, showInBreadcrumb
   - STUDENT NOTE: Single source of truth for all routes

2. **`navigation/config/navigation_config.dart`** (580 lines)
   - List of all NavItem definitions
   - Currently: Home, Panorama, Explore, User, Login, Profile
   - PATTERN: Add route once, auto-generates everywhere

3. **`navigation/config/router_config.dart`** (211 lines)
   - Creates GoRouter from navigationConfig
   - Auto-wraps pages in MainLayout
   - STUDENT NOTE: No route duplication needed

4. **`navigation/providers/navigation_providers.dart`** (350 lines)
   - `currentRouteProvider`: Current route path
   - `routeHistoryProvider`: Navigation history
   - `scrollPositionsProvider`: Scroll positions per route
   - `returnToRouteProvider`: Auth flow return path
   - PATTERN: Centralized state management

5. **`navigation/observers/navigation_observer.dart`** (199 lines)
   - Watches navigation events (push, pop, replace)
   - Updates providers on route changes
   - Handles scroll restoration logic
   - STUDENT NOTE: Glue between go_router and Riverpod

### Phase 2: Layout System

**KEY FILES:**

1. **`layout/widgets/main_layout.dart`** (410 lines)
   - CustomScrollView with SliverAppBar (pinned header)
   - Integrates: AppHeader, AdaptiveNavigation, Breadcrumbs
   - Content area + BackToTopButton + AppFooter
   - Scroll restoration: Saves/restores position per route
   - STUDENT NOTE: Sliver = efficient scrolling (only builds visible)

2. **`layout/widgets/adaptive_navigation.dart`** (380 lines)
   - 3 responsive modes based on screen width:
     - TABS (>1000px): Full horizontal tabs
     - PARTIAL (700-1000px): Show first 3 + "More" dropdown
     - HAMBURGER (<700px): Mobile menu button
   - Smart selection with accent borders
   - COLORS: Primary/Surface backgrounds, OnPrimary/OnSurface text
   - Z-INDEX: elevation=2 for floating effect

3. **`layout/widgets/app_header.dart`** (220 lines)
   - Linear gradient background (Primary → Secondary)
   - TileStories logo + language switcher + theme switcher
   - Responsive padding (Spacing.xl desktop, lg mobile)
   - HEIGHT: 80px desktop, 64px mobile
   - STUDENT NOTE: Gradient adds visual depth

4. **`layout/widgets/breadcrumbs.dart`** (290 lines)
   - Shows: Home > Current Page
   - Builds trail from NavItem hierarchy
   - Clickable for navigation
   - Auto-hides on mobile (<600px width)
   - COLORS: OnSurface text, Primary accent on hover

5. **`layout/widgets/mobile_menu.dart`** (450 lines)
   - Slide-in from left (width: 280px)
   - Animated: 300ms curve easeInOut
   - Semi-transparent backdrop (60% opacity)
   - Includes: Logo, nav items, language/theme switchers, close button
   - STUDENT NOTE: Uses AnimationController for smooth slide

6. **`layout/widgets/back_to_top_button.dart`** (310 lines)
   - Circular button with arrow + progress indicator
   - Shows when scrolled >200px
   - Animated: fade + scale
   - Progress ring: 0-100% based on scroll depth
   - POSITION: Bottom-right with Spacing.lg padding
   - SIZE: 56x56px (Material FAB standard)
   - Z-INDEX: elevation=6 (floats above content)

7. **`layout/widgets/app_footer.dart`** (180 lines)
   - TileStories logo + copyright + version
   - Responsive: Column (mobile) / Row (desktop)
   - COLORS: Surface background, OnSurface text (dimmed)
   - MIN-HEIGHT: 120px

### Phase 3: Utilities & Auth

**KEY FILES:**

1. **`navigation/utils/navigation_helpers.dart`** (260 lines)
   - Pure utility functions (no side effects)
   - Functions:
     - `getNavItemLabel`: Get translated label
     - `getMainNavItems`: Filter showInNav=true, sort by order
     - `getProtectedNavItems`: Filter requiresAuth=true
     - `findNavItemByPath` / `findNavItemById`: Lookup helpers
     - `buildBreadcrumbTrail`: Build home→current path
     - `isPathActive`: Check if route is active
     - `requiresAuth` / `showInBreadcrumb`: Metadata checkers
   - STUDENT NOTE: Centralize logic, avoid duplication

2. **`navigation/extensions/navigation_extensions.dart`** (180 lines)
   - BuildContext extensions:
     - `navigateToLogin(ref)`: Save route, go to login
     - `returnFromAuth(ref)`: Return to saved route
     - `navigateAndSaveReturn`: Save + navigate
     - `goHome()`: Quick home navigation
     - `goBackOrHome(ref)`: Smart back button
   - WidgetRef extensions:
     - `currentRoute`: Current route getter
     - `previousRoute`: Previous route getter
     - `returnToRoute`: Saved return route
     - `canNavigateBack`: Check if can pop
   - STUDENT NOTE: Makes code cleaner and more readable

3. **`domains/auth/providers/auth_provider.dart`** (152 lines)
   - AuthState model: isAuthenticated, userId, userName
   - AuthNotifier: login(userId, userName), logout()
   - Providers: authProvider, isAuthenticatedProvider, currentUserIdProvider
   - PLACEHOLDER: Simulates auth (replace with Firebase/JWT later)
   - STUDENT NOTE: Centralized auth state

4. **`domains/auth/widgets/auth_guard.dart`** (140 lines)
   - Protects routes by checking auth
   - If authenticated → show child (protected page)
   - If not → redirect to login, save current route
   - Uses addPostFrameCallback (avoids navigation during build)
   - STUDENT NOTE: Wrap protected pages in AuthGuard

5. **`domains/auth/pages/login_page.dart`** (170 lines)
   - Username field (placeholder - no password for demo)
   - Login button → authProvider.login() → returnFromAuth()
   - Cancel button → goHome()
   - Error handling with SnackBar
   - DESIGN: Centered card, max-width 400px, lock icon

6. **`domains/auth/pages/profile_page.dart`** (180 lines)
   - Protected page (wrapped in AuthGuard)
   - Shows user info: ID, username, status
   - Logout button → authProvider.logout() → goHome()
   - DESIGN: Centered card, max-width 600px, profile icon

### Navigation Flow Examples

#### 1. Basic Navigation
```dart
// User clicks "Explore" in nav menu
context.go('/explore');
// → MainLayout wraps content
// → Breadcrumbs show "Home > Explore"
// → Scroll position saved for previous page
```

#### 2. Auth Flow
```dart
// User tries to access /profile (not logged in)
// → AuthGuard detects isAuthenticated=false
// → context.navigateToLogin(ref) saves '/profile' to returnToRouteProvider
// → Navigates to /login

// User enters username, clicks "Login"
// → authProvider.login('user123')
// → context.returnFromAuth(ref)
// → Reads saved '/profile' from returnToRouteProvider
// → Navigates back to /profile
// → AuthGuard detects isAuthenticated=true
// → Shows ProfilePage
```

#### 3. Scroll Restoration
```dart
// User scrolls down on /panorama, scrolls to 500px
// → NavigationObserver saves scrollPositionsProvider['/panorama'] = 500

// User navigates to /explore
// → NavigationObserver detects PUSH (new page)
// → Scrolls to top (fresh page experience)

// User presses back button
// → NavigationObserver detects POP (returning)
// → Restores scroll to 500px (continuity)
```

### Design System Integration

**COLORS** (from `design/theme/color_palette.dart`):
- Primary: Main brand color (navigation accents, buttons)
- Secondary: Complementary color (gradients, highlights)
- Surface: Card/container backgrounds
- OnSurface: Text on surface backgrounds
- OnPrimary: Text on primary backgrounds
- Error: Error states
- Success: Success states (e.g., survived 1755 POIs)

**SPACING** (from `design/sizes/spacing.dart`):
- xs: 4px (tight spacing)
- sm: 8px (compact)
- md: 16px (standard padding)
- lg: 24px (loose spacing)
- xl: 32px (section spacing)
- xxl: 48px (major sections)

**BREAKPOINTS** (from `design/sizes/breakpoints.dart`):
- mobile: 0-599px
- tablet: 600-1023px
- desktop: 1024px+

**Z-INDEX** (layering):
- Content: 0 (base layer)
- AppHeader: 1 (above content)
- AdaptiveNavigation: 2 (above header)
- Breadcrumbs: 1 (same as header)
- BackToTopButton: 6 (floats above everything)
- MobileMenu: 10 (modal overlay)

### i18n Integration

All navigation elements support bilingual text (PT/EN):

```dart
// In navigation_config.dart
NavItem(
  label: t(pt: 'Início', en: 'Home'),
  // ...
)

// In UI components
Text(ref.tr(t(pt: 'Voltar ao Topo', en: 'Back to Top')))
```

Language switches instantly update all labels across:
- Navigation menu items
- Breadcrumbs
- Button labels
- Page titles

### Testing Navigation

**Manual Test Checklist:**
1. ✅ Navigate between all pages (Home, Panorama, Explore, User)
2. ✅ Verify scroll restoration (scroll down, navigate away, return)
3. ✅ Test responsive breakpoints (resize browser)
   - >1000px: Tabs mode
   - 700-1000px: Partial mode
   - <700px: Hamburger mode
4. ✅ Test mobile menu (open, select item, close)
5. ✅ Test breadcrumbs (click to navigate)
6. ✅ Test back to top button (scroll down, click, verify top)
7. ✅ Test auth flow (access profile → login → redirect back)
8. ✅ Test language switch (verify all labels update)
9. ✅ Test theme switch (light/dark/auto)

### Future Enhancements

**Planned (Phase 4+):**
- [ ] Role-based access control (admin, user, guest)
- [ ] Nested navigation (sub-routes)
- [ ] Tab navigation within pages
- [ ] Route animations/transitions
- [ ] Deep linking from URLs
- [ ] Navigation analytics (track user paths)

---
