# Mobile App - Grande Panorama AR

Flutter mobile application for the Grande Panorama de Lisboa AR project.

## 📁 Project Structure

```
lib/
├── main.dart                    # App entry point
├── app/                         # App-level configuration
├── core/                        # Shared infrastructure
│   ├── services/               # Platform services
│   ├── utils/                  # Utility functions
│   ├── extensions/             # Dart extensions
│   └── errors/                 # Error handling
├── shared/                      # Reusable UI components
│   ├── widgets/                # Shared widgets
│   └── layouts/                # Layout templates
└── domains/                     # Feature domains
    └── panorama/               # Panorama viewer domain
        ├── models/             # Data models (POI)
        ├── repositories/       # Data access
        ├── providers/          # State management
        ├── widgets/            # Domain widgets
        ├── pages/              # Screens
        └── panorama_domain.dart # Public API
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK >= 3.0.0
- Dart SDK >= 3.0.0

### Installation

```bash
# Navigate to mobile_app directory
cd mobile_app

# Get dependencies
flutter pub get

# Generate Freezed code for models
flutter pub run build_runner build --delete-conflicting-outputs

# Run the app
flutter run
```

### Adding the Panorama Image

1. Obtain a high-resolution image of the "Grande Panorama de Lisboa"
2. Optimize it (recommended: 4000-6000px width, 5-10MB)
3. Save as `panorama_full.jpg` in `assets/images/`
4. Run the app

## 🏗️ Architecture Principles

### Domain-Centric Design

Each domain is self-contained with:
- **Models**: Immutable data classes (using Freezed)
- **Repositories**: Data access layer
- **Providers**: State management (Riverpod)
- **Widgets**: Reusable UI components
- **Pages**: Screen implementations
- **domain.dart**: Public API (only exported members are public)

### Dependency Flow

```
Domains → Shared → Core
```

- **Domains** can use Shared and Core
- **Shared** can use Core
- **Core** is independent (no domain imports)

### State Management - Riverpod

- Type-safe providers
- No BuildContext needed
- Easy testing
- Compile-time safety

## 🎯 Current Features (MVP Phase 1)

- [x] Interactive panorama viewer with zoom/pan
- [x] POI markers overlay
- [x] 10 historical building markers
- [x] Building info bottom sheets
- [x] Survival status (1755 earthquake)
- [x] Category icons (power, religious, civil, maritime)
- [x] Toggle POI visibility
- [x] Statistics display

## 📋 Next Steps

### Phase 2 - Enhanced Panorama
- [ ] POI list page
- [ ] Search functionality
- [ ] Category filters
- [ ] Building details page
- [ ] Favorites system

### Phase 3 - AR Integration
- [ ] AR Foundation setup
- [ ] Image tracking
- [ ] AR overlay
- [ ] Location-based activation

## 🧪 Testing

```bash
# Run all tests
flutter test

# Run specific domain tests
flutter test test/domains/panorama/

# Run with coverage
flutter test --coverage
```

## 📦 Dependencies

### Core Dependencies
- `flutter_riverpod`: State management
- `freezed`: Immutable models
- `json_annotation`: JSON serialization
- `photo_view`: Interactive image viewer
- `cached_network_image`: Image caching

### Dev Dependencies
- `build_runner`: Code generation
- `freezed`: Code generation
- `json_serializable`: JSON code generation
- `flutter_lints`: Linting rules

## 🔧 Useful Commands

```bash
# Clean build
flutter clean

# Get dependencies
flutter pub get

# Generate code (Freezed models)
flutter pub run build_runner build --delete-conflicting-outputs

# Watch mode (auto-regenerate on changes)
flutter pub run build_runner watch

# Format code
dart format lib/

# Analyze code
flutter analyze

# Run tests
flutter test
```

## 📝 Coding Conventions

### Naming
- **Files**: `snake_case.dart`
- **Classes**: `PascalCase`
- **Variables**: `camelCase`
- **Private**: `_leadingUnderscore`
- **Constants**: `lowerCamelCase`

### File Organization
1. Dart SDK imports
2. Flutter imports
3. Package imports
4. Relative imports
5. Part directives
6. Code

### Widget Best Practices
- Keep widgets small (<100 lines)
- Use composition over inheritance
- Private widgets for internal use
- Const constructors when possible

## 🐛 Troubleshooting

### Image not loading
- Ensure `panorama_full.jpg` exists in `assets/images/`
- Check `pubspec.yaml` has `assets/images/` in flutter section

### JSON parse errors
- Validate JSON at https://jsonlint.com/
- Check POI model matches JSON structure

### Freezed not generating files
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Hot reload issues
```bash
flutter clean
flutter pub get
flutter run
```

## 📖 Additional Documentation

See [Project_Guide.md](../Project_Guide.md) in the root directory for comprehensive architecture documentation.

---

**Status**: MVP Phase 1 - ✅ Complete
**Next Milestone**: Phase 2 - Enhanced Features
