# TileStories App - Grande Panorama de Lisboa AR

An Augmented Reality mobile application for exploring the historical "Grande Panorama de Lisboa" (1700-1755) created by Gabriel del Barco.

## 🎯 Project Overview

This app combines Flutter for the mobile interface with Unity for 3D visualization, implementing a domain-centric architecture inspired by Clean Architecture and Domain-Driven Design principles.

### Key Features (Planned)
- 📱 Interactive panorama viewer with POI markers
- 🎨 AR image tracking for museum wall overlay
- ⏱️ Time-travel timeline (1700 → 1755 → Pombaline → Today)
- 🏛️ 3D building models (5 premium + 15 medium detail)
- 🔊 Audio guide narration
- 🤖 AI assistant for historical Q&A
- 🏆 Gamification with badges and achievements
- 💥 1755 Earthquake simulation in Unity

## 🏗️ Architecture

Domain-Centric Architecture with clear separation of concerns:

```
lib/
├── app/              # App-level configuration (routes, theme)
├── core/             # Shared infrastructure (services, utils)
├── shared/           # Reusable UI components
└── domains/          # Feature modules
    ├── panorama/     # Main panorama viewer
    ├── buildings/    # Buildings catalog
    ├── ar_tracking/  # AR functionality
    ├── timeline/     # Temporal navigation
    └── ...           # Other domains
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>= 3.0.0)
- Dart SDK (>= 3.0.0)
- Android Studio / Xcode (for mobile development)
- Unity 2021+ (for 3D content development)

### Installation

```bash
# Clone repository
git clone https://github.com/fmssilva/TileStories_App.git
cd TileStories_App

# Install dependencies
flutter pub get

# Run code generation (for Freezed models)
flutter pub run build_runner build --delete-conflicting-outputs

# Run the app
flutter run
```

## 📚 Documentation

See [Project_Guide.md](Project_Guide.md) for comprehensive architecture documentation, coding patterns, and implementation guidelines.

## 🧪 Testing

```bash
# Run all tests
flutter test

# Run specific domain tests
flutter test test/domains/panorama/
```

## 📝 Development Phases

### Phase 1: MVP - Panorama Viewer (Current)
- [x] Project setup
- [ ] Basic panorama viewer with zoom/pan
- [ ] POI markers overlay
- [ ] Building info bottom sheets
- [ ] POI list and search

### Phase 2: AR Integration
- [ ] AR Foundation setup
- [ ] Image tracking for museum wall
- [ ] AR overlay with 3D markers
- [ ] Location-based POI activation

### Phase 3: Timeline & 3D
- [ ] Timeline slider (4 periods)
- [ ] Unity integration
- [ ] Premium 3D building models
- [ ] Earthquake simulation

### Phase 4: Enhanced Features
- [ ] Audio guide system
- [ ] AI assistant (GPT integration)
- [ ] Gamification system
- [ ] Analytics & heatmaps

## 🤝 Contributing

This is an academic research project. For collaboration inquiries, please contact the project team.

## 📄 License

TBD - Academic Research Project

## 👥 Team

- Francisco Silva (Project Lead)
- [Additional team members]

## 🙏 Acknowledgments

- Gabriel del Barco (Original Panorama Artist, 18th century)
- [Museum/Institution name]
- [Research advisors]

---

**Status:** 🚧 In Development - Phase 1 MVP
