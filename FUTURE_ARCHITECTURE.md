🏗️ ARQUITETURA COMPLETA DO PROJETO - DOMAIN-CENTRIC

📂 ESTRUTURA DE PASTAS FINAL (Domain-Driven Design)
grande-panorama-ar/
│
├── 📱 mobile_app/                          # Flutter App Principal
│   ├── .dart_tool/
│   ├── .idea/
│   ├── android/                            # Config Android
│   ├── ios/                                # Config iOS
│   ├── assets/                             # Assets estáticos
│   │   ├── images/
│   │   │   ├── icons/
│   │   │   ├── buildings/                  # Thumbnails edifícios
│   │   │   └── ui/
│   │   ├── audio/
│   │   │   ├── guide/                      # Clips narração
│   │   │   └── sfx/                        # Sound effects
│   │   ├── data/
│   │   │   ├── buildings.json              # Database edifícios
│   │   │   ├── circuits.json               # Circuitos temáticos
│   │   │   └── translations/
│   │   │       ├── en.json
│   │   │       ├── pt.json
│   │   │       └── es.json
│   │   └── fonts/
│   │
│   ├── lib/                                # 🎯 CÓDIGO FLUTTER
│   │   │
│   │   ├── main.dart                       # Entry point
│   │   │
│   │   ├── app/                            # 🌐 App-level (singleton)
│   │   │   ├── app.dart                    # MaterialApp setup
│   │   │   ├── routes.dart                 # Routing config
│   │   │   ├── theme.dart                  # Theme/colors
│   │   │   └── constants.dart              # Global constants
│   │   │
│   │   ├── core/                           # 🔧 Shared Infrastructure
│   │   │   ├── services/                   # Platform services
│   │   │   │   ├── analytics_service.dart
│   │   │   │   ├── audio_service.dart
│   │   │   │   ├── storage_service.dart    # Local storage
│   │   │   │   └── location_service.dart
│   │   │   │
│   │   │   ├── utils/                      # Helpers
│   │   │   │   ├── date_utils.dart
│   │   │   │   ├── string_utils.dart
│   │   │   │   └── validators.dart
│   │   │   │
│   │   │   ├── extensions/                 # Dart extensions
│   │   │   │   ├── string_extensions.dart
│   │   │   │   ├── datetime_extensions.dart
│   │   │   │   └── context_extensions.dart
│   │   │   │
│   │   │   ├── errors/                     # Error handling
│   │   │   │   ├── exceptions.dart
│   │   │   │   └── failures.dart
│   │   │   │
│   │   │   └── network/                    # HTTP/API
│   │   │       ├── api_client.dart
│   │   │       └── endpoints.dart
│   │   │
│   │   ├── shared/                         # 🔄 Shared UI Components
│   │   │   ├── widgets/                    # Reusable widgets
│   │   │   │   ├── custom_button.dart
│   │   │   │   ├── loading_indicator.dart
│   │   │   │   ├── error_widget.dart
│   │   │   │   └── bottom_sheet_scaffold.dart
│   │   │   │
│   │   │   └── layouts/                    # Layout templates
│   │   │       ├── page_layout.dart
│   │   │       └── modal_layout.dart
│   │   │
│   │   ├── domains/                        # 🏛️ DOMAIN FEATURES
│   │   │   │
│   │   │   ├── onboarding/                 # Domain: Onboarding
│   │   │   │   ├── models/
│   │   │   │   │   └── user_profile.dart   # Data model
│   │   │   │   ├── providers/              # State management
│   │   │   │   │   └── onboarding_provider.dart
│   │   │   │   ├── widgets/                # Domain widgets
│   │   │   │   │   ├── profile_selector.dart
│   │   │   │   │   └── age_selector.dart
│   │   │   │   ├── pages/                  # Screens
│   │   │   │   │   ├── welcome_page.dart
│   │   │   │   │   └── profile_setup_page.dart
│   │   │   │   └── onboarding_domain.dart  # Public interface
│   │   │   │
│   │   │   ├── ar_tracking/                # Domain: AR Core
│   │   │   │   ├── models/
│   │   │   │   │   ├── ar_anchor.dart
│   │   │   │   │   ├── tracked_image.dart
│   │   │   │   │   └── ar_state.dart
│   │   │   │   ├── providers/
│   │   │   │   │   ├── ar_controller_provider.dart
│   │   │   │   │   └── tracking_provider.dart
│   │   │   │   ├── services/
│   │   │   │   │   ├── ar_engine.dart      # AR Foundation wrapper
│   │   │   │   │   └── image_detector.dart
│   │   │   │   ├── widgets/
│   │   │   │   │   ├── ar_view.dart        # AR camera widget
│   │   │   │   │   ├── ar_overlay.dart     # Overlay layer
│   │   │   │   │   └── tracking_indicator.dart
│   │   │   │   ├── pages/
│   │   │   │   │   └── ar_experience_page.dart
│   │   │   │   └── ar_tracking_domain.dart
│   │   │   │
│   │   │   ├── buildings/                  # Domain: Buildings/POIs
│   │   │   │   ├── models/
│   │   │   │   │   ├── building.dart       # Building entity
│   │   │   │   │   ├── building_category.dart
│   │   │   │   │   ├── historical_period.dart
│   │   │   │   │   └── building_3d_model.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── buildings_repository.dart # Data access
│   │   │   │   ├── providers/
│   │   │   │   │   ├── buildings_provider.dart
│   │   │   │   │   ├── selected_building_provider.dart
│   │   │   │   │   └── favorites_provider.dart
│   │   │   │   ├── widgets/
│   │   │   │   │   ├── building_pin.dart   # AR pin 2D
│   │   │   │   │   ├── building_card.dart  # Info card
│   │   │   │   │   ├── building_list_item.dart
│   │   │   │   │   └── building_details_sheet.dart
│   │   │   │   ├── pages/
│   │   │   │   │   ├── buildings_list_page.dart
│   │   │   │   │   └── building_detail_page.dart
│   │   │   │   └── buildings_domain.dart
│   │   │   │
│   │   │   ├── timeline/                   # Domain: Temporal Navigation
│   │   │   │   ├── models/
│   │   │   │   │   ├── time_period.dart    # Enum: 1700/1755/Pombalina/Hoje
│   │   │   │   │   └── timeline_state.dart
│   │   │   │   ├── providers/
│   │   │   │   │   └── timeline_provider.dart
│   │   │   │   ├── widgets/
│   │   │   │   │   ├── timeline_slider.dart
│   │   │   │   │   ├── period_indicator.dart
│   │   │   │   │   └── transition_animation.dart
│   │   │   │   └── timeline_domain.dart
│   │   │   │
│   │   │   ├── circuits/                   # Domain: Guided Tours
│   │   │   │   ├── models/
│   │   │   │   │   ├── circuit.dart        # Circuit entity
│   │   │   │   │   ├── circuit_waypoint.dart
│   │   │   │   │   └── circuit_progress.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── circuits_repository.dart
│   │   │   │   ├── providers/
│   │   │   │   │   ├── circuits_provider.dart
│   │   │   │   │   ├── active_circuit_provider.dart
│   │   │   │   │   └── circuit_progress_provider.dart
│   │   │   │   ├── widgets/
│   │   │   │   │   ├── circuit_card.dart
│   │   │   │   │   ├── waypoint_arrow.dart # AR arrow overlay
│   │   │   │   │   ├── progress_bar.dart
│   │   │   │   │   └── circuit_completion_dialog.dart
│   │   │   │   ├── pages/
│   │   │   │   │   ├── circuits_list_page.dart
│   │   │   │   │   └── active_circuit_page.dart
│   │   │   │   └── circuits_domain.dart
│   │   │   │
│   │   │   ├── audio_guide/                # Domain: Audio Narration
│   │   │   │   ├── models/
│   │   │   │   │   ├── audio_clip.dart
│   │   │   │   │   └── narration_queue.dart
│   │   │   │   ├── services/
│   │   │   │   │   ├── audio_player_service.dart
│   │   │   │   │   └── spatial_audio_service.dart
│   │   │   │   ├── providers/
│   │   │   │   │   ├── audio_guide_provider.dart
│   │   │   │   │   └── playback_provider.dart
│   │   │   │   ├── widgets/
│   │   │   │   │   ├── audio_controls.dart
│   │   │   │   │   ├── now_playing_bar.dart
│   │   │   │   │   └── volume_slider.dart
│   │   │   │   └── audio_guide_domain.dart
│   │   │   │
│   │   │   ├── ai_assistant/               # Domain: GPT Q&A
│   │   │   │   ├── models/
│   │   │   │   │   ├── conversation.dart
│   │   │   │   │   ├── message.dart
│   │   │   │   │   └── context_data.dart   # Current location/buildings
│   │   │   │   ├── services/
│   │   │   │   │   ├── gpt_service.dart    # OpenAI API
│   │   │   │   │   └── tts_service.dart    # Google TTS
│   │   │   │   ├── providers/
│   │   │   │   │   └── assistant_provider.dart
│   │   │   │   ├── widgets/
│   │   │   │   │   ├── chat_bubble.dart
│   │   │   │   │   ├── voice_input_button.dart
│   │   │   │   │   └── assistant_avatar.dart
│   │   │   │   ├── pages/
│   │   │   │   │   └── ai_chat_page.dart
│   │   │   │   └── ai_assistant_domain.dart
│   │   │   │
│   │   │   ├── earthquake/                 # Domain: Terramoto Simulation
│   │   │   │   ├── models/
│   │   │   │   │   ├── simulation_state.dart
│   │   │   │   │   └── destruction_phase.dart
│   │   │   │   ├── providers/
│   │   │   │   │   └── earthquake_provider.dart
│   │   │   │   ├── widgets/
│   │   │   │   │   ├── simulation_trigger_button.dart
│   │   │   │   │   ├── phase_indicator.dart
│   │   │   │   │   └── aftermath_stats.dart
│   │   │   │   ├── pages/
│   │   │   │   │   └── earthquake_page.dart # Unity viewer
│   │   │   │   └── earthquake_domain.dart
│   │   │   │
│   │   │   ├── unity_integration/          # Domain: Unity 3D Premium
│   │   │   │   ├── models/
│   │   │   │   │   ├── unity_message.dart
│   │   │   │   │   └── building_3d_state.dart
│   │   │   │   ├── services/
│   │   │   │   │   └── unity_bridge_service.dart # Flutter↔Unity
│   │   │   │   ├── providers/
│   │   │   │   │   └── unity_controller_provider.dart
│   │   │   │   ├── widgets/
│   │   │   │   │   ├── unity_view.dart     # flutter_unity_widget
│   │   │   │   │   └── unity_loading.dart
│   │   │   │   ├── pages/
│   │   │   │   │   └── unity_viewer_page.dart
│   │   │   │   └── unity_integration_domain.dart
│   │   │   │
│   │   │   ├── gamification/               # Domain: Badges & Achievements
│   │   │   │   ├── models/
│   │   │   │   │   ├── achievement.dart
│   │   │   │   │   ├── badge.dart
│   │   │   │   │   └── user_progress.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   └── achievements_repository.dart
│   │   │   │   ├── providers/
│   │   │   │   │   ├── gamification_provider.dart
│   │   │   │   │   └── leaderboard_provider.dart
│   │   │   │   ├── widgets/
│   │   │   │   │   ├── badge_widget.dart
│   │   │   │   │   ├── progress_ring.dart
│   │   │   │   │   └── achievement_toast.dart
│   │   │   │   ├── pages/
│   │   │   │   │   ├── achievements_page.dart
│   │   │   │   │   └── leaderboard_page.dart
│   │   │   │   └── gamification_domain.dart
│   │   │   │
│   │   │   ├── maps/                       # Domain: Google Maps Integration
│   │   │   │   ├── models/
│   │   │   │   │   ├── map_marker.dart
│   │   │   │   │   └── current_location.dart
│   │   │   │   ├── services/
│   │   │   │   │   └── maps_service.dart
│   │   │   │   ├── providers/
│   │   │   │   │   └── maps_provider.dart
│   │   │   │   ├── widgets/
│   │   │   │   │   ├── building_map_view.dart
│   │   │   │   │   └── overlay_map.dart    # AR overlay map
│   │   │   │   └── maps_domain.dart
│   │   │   │
│   │   │   ├── analytics/                  # Domain: Analytics & Research
│   │   │   │   ├── models/
│   │   │   │   │   ├── event.dart
│   │   │   │   │   ├── session.dart
│   │   │   │   │   └── heatmap_data.dart
│   │   │   │   ├── services/
│   │   │   │   │   ├── firebase_analytics_service.dart
│   │   │   │   │   └── heatmap_service.dart
│   │   │   │   ├── providers/
│   │   │   │   │   └── analytics_provider.dart
│   │   │   │   └── analytics_domain.dart
│   │   │   │
│   │   │   └── settings/                   # Domain: User Settings
│   │   │       ├── models/
│   │   │       │   ├── app_settings.dart
│   │   │       │   └── user_preferences.dart
│   │   │       ├── repositories/
│   │   │       │   └── settings_repository.dart
│   │   │       ├── providers/
│   │   │       │   └── settings_provider.dart
│   │   │       ├── widgets/
│   │   │       │   ├── setting_tile.dart
│   │   │       │   └── language_selector.dart
│   │   │       ├── pages/
│   │   │       │   └── settings_page.dart
│   │   │       └── settings_domain.dart
│   │   │
│   │   └── l10n/                           # Internacionalização
│   │       ├── app_en.arb
│   │       ├── app_pt.arb
│   │       └── app_es.arb
│   │
│   ├── test/                               # Unit tests
│   │   ├── domains/
│   │   └── core/
│   │
│   ├── integration_test/                   # Integration tests
│   │
│   ├── pubspec.yaml                        # Dependencies
│   ├── analysis_options.yaml               # Linting rules
│   └── README.md
│
├── 🎮 unity_project/                       # Unity Project
│   ├── Assets/
│   │   ├── _Core/                          # Shared assets
│   │   │   ├── Models/
│   │   │   │   ├── Buildings/
│   │   │   │   │   ├── Tier1_Premium/      # 5 edifícios detalhados
│   │   │   │   │   ├── Tier2_Medium/       # 15 edifícios médios
│   │   │   │   │   └── Lisboa1755/         # Terramoto assets
│   │   │   │   ├── Props/                  # Carruagens, barcos, etc
│   │   │   │   └── Characters/             # NPCs
│   │   │   ├── Materials/
│   │   │   │   ├── Textures/
│   │   │   │   └── Shaders/
│   │   │   ├── Audio/
│   │   │   │   ├── SFX/
│   │   │   │   └── Ambience/
│   │   │   └── Prefabs/
│   │   │
│   │   ├── Scenes/
│   │   │   ├── BuildingViewer/             # Cenas edifícios individuais
│   │   │   │   ├── CasteloSaoJorge.unity
│   │   │   │   ├── SeLisboa.unity
│   │   │   │   ├── PacoRibeira.unity
│   │   │   │   ├── Jeronimos.unity
│   │   │   │   └── Carmo.unity
│   │   │   │
│   │   │   ├── Earthquake/                 # Simulação terramoto
│   │   │   │   └── Terramoto1755.unity
│   │   │   │
│   │   │   └── Development/                # Test scenes
│   │   │       └── TestScene.unity
│   │   │
│   │   ├── Scripts/                        # C# code
│   │   │   ├── Core/
│   │   │   │   ├── FlutterBridge.cs        # Comunicação Flutter↔Unity
│   │   │   │   ├── MessageTypes.cs
│   │   │   │   └── UnityBootstrap.cs
│   │   │   │
│   │   │   ├── BuildingViewer/
│   │   │   │   ├── BuildingController.cs   # Rotate, zoom, hotspots
│   │   │   │   ├── CameraController.cs
│   │   │   │   ├── InteractionManager.cs
│   │   │   │   └── HotspotSystem.cs
│   │   │   │
│   │   │   ├── Earthquake/
│   │   │   │   ├── EarthquakeSimulation.cs # Master controller
│   │   │   │   ├── BuildingDestruction.cs  # Rigidbody destruction
│   │   │   │   ├── ParticleManager.cs      # Fire, smoke, tsunami
│   │   │   │   ├── TimelineController.cs   # Phase transitions
│   │   │   │   └── CameraShake.cs
│   │   │   │
│   │   │   ├── Utils/
│   │   │   │   ├── PerformanceMonitor.cs
│   │   │   │   └── AdaptiveQuality.cs      # LOD management
│   │   │   │
│   │   │   └── UI/
│   │   │       └── UnityUIManager.cs
│   │   │
│   │   └── Plugins/                        # Third-party assets
│   │       ├── FlutterUnityWidget/
│   │       ├── ARFoundation/
│   │       └── ParticleSystems/
│   │
│   ├── ProjectSettings/
│   ├── Packages/
│   └── README.md
│
├── 📚 docs/                                # Documentação
│   ├── architecture.md
│   ├── api_reference.md
│   ├── deployment.md
│   └── user_guide.md
│
├── 🔧 scripts/                             # Build/deployment scripts
│   ├── build_android.sh
│   ├── build_ios.sh
│   └── deploy.sh
│
├── .gitignore
├── .env.example                            # Environment variables template
└── README.md                               # Project root README

🎯 PRINCÍPIOS DOMAIN-CENTRIC APLICADOS
1. Cohesão por Domínio
❌ Abordagem Tradicional (Feature Folders):
lib/
├── models/           # Todos os models misturados
│   ├── building.dart
│   ├── circuit.dart
│   └── user_profile.dart
├── pages/            # Todas as páginas juntas
│   ├── ar_page.dart
│   ├── circuit_page.dart
│   └── settings_page.dart
└── widgets/          # Todos os widgets misturados
    ├── building_card.dart
    └── audio_controls.dart
Problema: Difícil saber o que pertence a quê, mudanças num domínio espalham-se por 5 pastas diferentes.

✅ Abordagem Domain-Centric (Tua Estrutura):
lib/domains/
├── buildings/                    # TUDO de Buildings aqui
│   ├── models/building.dart
│   ├── widgets/building_card.dart
│   ├── pages/building_page.dart
│   ├── providers/buildings_provider.dart
│   └── buildings_domain.dart     # Public API
│
└── circuits/                     # TUDO de Circuits aqui
    ├── models/circuit.dart
    ├── widgets/circuit_card.dart
    ├── pages/circuit_page.dart
    └── circuits_domain.dart
Vantagem:

Tudo relacionado junto
Fácil de encontrar
Mudanças localizadas
Pode ser extraído para package separado se necessário


2. Public Interface Pattern
Cada domínio expõe um único ficheiro como "porta de entrada":
buildings_domain.dart (exemplo):
dart/// Public API for Buildings domain
library buildings_domain;

// Models
export 'models/building.dart';
export 'models/building_category.dart';

// Providers
export 'providers/buildings_provider.dart';
export 'providers/favorites_provider.dart';

// Widgets (only public ones)
export 'widgets/building_card.dart';
export 'widgets/building_pin.dart';

// Pages
export 'pages/building_detail_page.dart';

// Repository (if needed externally)
export 'repositories/buildings_repository.dart';

// Internal widgets NOT exported:
// - _BuildingCardContent (private)
// - _ThumbnailImage (private)
Uso noutro domínio:
dart// circuits/widgets/circuit_card.dart

// ✅ BOM: Import do domain
import 'package:grande_panorama/domains/buildings/buildings_domain.dart';

// ❌ MAU: Import direto de ficheiros internos
import 'package:grande_panorama/domains/buildings/widgets/building_card.dart';
```

**Vantagem:**
- Clara separação público vs privado
- Refactoring interno não quebra outros domínios
- Documentação auto-evidente

---

### **3. Dependency Rule (Clean Architecture)**

**Fluxo de dependências:**
```
┌─────────────────────────────────────┐
│  Domains (Features)                 │  ← Nível mais alto
│  - buildings                         │
│  - circuits                          │
│  - ar_tracking                       │
└─────────────┬───────────────────────┘
              │ depende de ↓
┌─────────────▼───────────────────────┐
│  Shared (UI Components)              │  ← Nível médio
│  - widgets/custom_button            │
│  - layouts/page_layout              │
└─────────────┬───────────────────────┘
              │ depende de ↓
┌─────────────▼───────────────────────┐
│  Core (Infrastructure)               │  ← Nível mais baixo
│  - services/analytics               │
│  - utils/validators                 │
└─────────────────────────────────────┘
Regra de Ouro:

✅ Domains podem usar Shared e Core
✅ Shared pode usar Core
❌ Core NUNCA usa Domains ou Shared
❌ Shared NUNCA usa Domains

Exemplo prático:
dart// ✅ BOM: Domain usa Core service
// domains/buildings/repositories/buildings_repository.dart
import 'package:grande_panorama/core/services/storage_service.dart';

class BuildingsRepository {
  final StorageService _storage;
  // ...
}
dart// ❌ MAU: Core service usa Domain
// core/services/analytics_service.dart
import 'package:grande_panorama/domains/buildings/buildings_domain.dart'; // ❌

// Isto cria dependência circular!

🔧 STATE MANAGEMENT - RIVERPOD PATTERN
Por que Riverpod?

✅ Compile-time safety (vs Provider runtime errors)
✅ Não precisa BuildContext
✅ Testing fácil
✅ Performance ótima
✅ Copilot conhece bem

Estrutura Típica de Provider:
buildings_provider.dart:
dartimport 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/building.dart';
import '../repositories/buildings_repository.dart';

// 1. Repository Provider (singleton)
final buildingsRepositoryProvider = Provider<BuildingsRepository>((ref) {
  return BuildingsRepository();
});

// 2. State Provider - Lista de todos os edifícios
final buildingsProvider = FutureProvider<List<Building>>((ref) async {
  final repository = ref.watch(buildingsRepositoryProvider);
  return repository.getAllBuildings();
});

// 3. State Provider - Edifício selecionado (nullable)
final selectedBuildingProvider = StateProvider<Building?>((ref) => null);

// 4. Computed Provider - Edifícios filtrados por categoria
final buildingsByCategoryProvider = Provider.family<List<Building>, BuildingCategory>(
  (ref, category) {
    final buildings = ref.watch(buildingsProvider).value ?? [];
    return buildings.where((b) => b.category == category).toList();
  },
);

// 5. State Notifier - Para lógica complexa (ex: favoritos)
class FavoritesNotifier extends StateNotifier<Set<String>> {
  FavoritesNotifier() : super({});

  void toggle(String buildingId) {
    if (state.contains(buildingId)) {
      state = {...state}..remove(buildingId);
    } else {
      state = {...state, buildingId};
    }
  }
  
  bool isFavorite(String buildingId) => state.contains(buildingId);
}

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, Set<String>>(
  (ref) => FavoritesNotifier(),
);
Uso no Widget:
dartclass BuildingCard extends ConsumerWidget {
  final String buildingId;
  
  const BuildingCard({required this.buildingId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch selected building
    final selectedBuilding = ref.watch(selectedBuildingProvider);
    final isSelected = selectedBuilding?.id == buildingId;
    
    // Watch favorites
    final favorites = ref.watch(favoritesProvider);
    final isFavorite = favorites.contains(buildingId);
    
    return GestureDetector(
      onTap: () {
        // Read para actions (não rebuild)
        final building = /* get building somehow */;
        ref.read(selectedBuildingProvider.notifier).state = building;
      },
      child: Container(
        decoration: BoxDecoration(
          border: isSelected ? Border.all(color: Colors.blue) : null,
        ),
        child: Column(
          children: [
            // ... conteúdo
            IconButton(
              icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
              onPressed: () {
                ref.read(favoritesProvider.notifier).toggle(buildingId);
              },
            ),
          ],
        ),
      ),
    );
  }
}

📦 MODELS & DATA CLASSES
Pattern: Freezed + JSON Serializable
Por que Freezed?

✅ Imutabilidade automática
✅ copyWith() gerado
✅ Equality (==) automático
✅ toString() útil
✅ Union types (sealed classes)

Exemplo building.dart:
dartimport 'package:freezed_annotation/freezed_annotation.dart';

part 'building.freezed.dart';
part 'building.g.dart';

@freezed
class Building with _$Building {
  const factory Building({
    required String id,
    required String name,
    required String nameEn,
    required String nameEs,
    required BuildingCategory category,
    required double latitude,
    required double longitude,
    required List<HistoricalPeriod> existsIn,
    
    @Default([]) List<String> imageUrls,
    @Default('') String description,
    @Default('') String descriptionEn,
    @Default('') String descriptionEs,
    
    String? model3dUrl,
    String? audioClipId,
    
    @JsonKey(name: 'is_premium') @Default(false) bool isPremium,
    @JsonKey(name: 'polygon_count') int? polygonCount,
  }) = _Building;

  // From JSON
  factory Building.fromJson(Map<String, dynamic> json) => 
      _$BuildingFromJson(json);
}

// Enums
enum BuildingCategory {
  @JsonValue('religious') religious,
  @JsonValue('power') power,
  @JsonValue('civil') civil,
  @JsonValue('maritime') maritime,
}

enum HistoricalPeriod {
  @JsonValue('1700') pre1755,
  @JsonValue('1755') earthquake,
  @JsonValue('pombalina') pombalina,
  @JsonValue('today') today,
}
Uso:
dart// Criar
final building = Building(
  id: '1',
  name: 'Castelo de São Jorge',
  nameEn: 'St. George Castle',
  nameEs: 'Castillo de San Jorge',
  category: BuildingCategory.power,
  latitude: 38.7139,
  longitude: -9.1334,
  existsIn: [
    HistoricalPeriod.pre1755,
    HistoricalPeriod.earthquake,
    HistoricalPeriod.pombalina,
    HistoricalPeriod.today,
  ],
  isPremium: true,
);

// Modificar (imutável, retorna nova instância)
final updatedBuilding = building.copyWith(
  description: 'Nova descrição',
);

// Comparar
if (building1 == building2) { /* são iguais */ }

// Debug
print(building); // toString() automático bonito

🎨 WIDGETS - COMPOSITION OVER INHERITANCE
Pattern: Small, Composable Widgets
❌ MAU: Widget monolítico (God Widget):
dartclass BuildingCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      // 200 linhas de UI aqui...
      // Impossível reusar partes
      // Difícil de testar
    );
  }
}
✅ BOM: Composição de widgets pequenos:
dart// domains/buildings/widgets/building_card.dart
class BuildingCard extends StatelessWidget {
  final Building building;
  final VoidCallback? onTap;
  
  const BuildingCard({
    required this.building,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Column(
          children: [
            _BuildingThumbnail(imageUrl: building.imageUrls.first),
            _BuildingTitle(name: building.name),
            _BuildingCategory(category: building.category),
            _BuildingActions(buildingId: building.id),
          ],
        ),
      ),
    );
  }
}

// Widgets privados (prefix _)
class _BuildingThumbnail extends StatelessWidget {
  final String imageUrl;
  const _BuildingThumbnail({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        placeholder: (_, __) => const ShimmerPlaceholder(),
        errorWidget: (_, __, ___) => const ErrorPlaceholder(),
      ),
    );
  }
}

class _BuildingTitle extends StatelessWidget {
  final String name;
  const _BuildingTitle({required this.name});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        name,
        style: Theme.of(context).textTheme.titleMedium,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _BuildingCategory extends StatelessWidget {
  final BuildingCategory category;
  const _BuildingCategory({required this.category});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(category.displayName),
      avatar: Icon(category.icon),
    );
  }
}

class _BuildingActions extends ConsumerWidget {
  final String buildingId;
  const _BuildingActions({required this.buildingId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(
      favoritesProvider.select((favs) => favs.contains(buildingId)),
    );
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        IconButton(
          icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
          onPressed: () {
            ref.read(favoritesProvider.notifier).toggle(buildingId);
          },
        ),
        IconButton(
          icon: const Icon(Icons.share),
          onPressed: () => _shareBuilding(context, buildingId),
        ),
      ],
    );
  }
  
  void _shareBuilding(BuildContext context, String id) {
    // Share logic
  }
}
Vantagens:

Cada widget faz UMA coisa
Fácil de testar individualmente
Pode reusar _BuildingThumbnail noutros sítios
Hot reload mais rápido (rebuilds menores)
Código mais limpo


🔄 SERVICES - SINGLETON PATTERN
Core Services Structure:
core/services/analytics_service.dart:
dartimport 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  
  // Singleton pattern
  static final AnalyticsService _instance = AnalyticsService._internal();
  factory AnalyticsService() => _instance;
  AnalyticsService._internal();

  // Log events
  Future<void> logEvent({
    required String name,
    Map<String, dynamic>? parameters,
  }) async {
    await _analytics.logEvent(
      name: name,
      parameters: parameters,
    );
  }

  // Screen tracking
  Future<void> logScreenView(String screenName) async {
    await _analytics.logScreenView(screenName: screenName);
  }

  // Custom events específicos do domínio
  Future<void> logBuildingViewed(String buildingId) {
    return logEvent(
      name: 'building_viewed',
      parameters: {'building_id': buildingId},
    );
  }

  Future<void> logCircuitStarted(String circuitId) {
    return logEvent(
      name: 'circuit_started',
      parameters: {'circuit_id': circuitId},
    );
  }
}

// Provider
final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService();
});
Uso:
dart// Em qualquer widget
class BuildingDetailPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analytics = ref.read(analyticsServiceProvider);
    
    // Log screen view
    analytics.logScreenView('building_detail');
    
    return Scaffold(
      // ...
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          analytics.logBuildingViewed(buildingId);
          // ...
        },
      ),
    );
  }
}

📡 REPOSITORIES - DATA ACCESS LAYER
Pattern: Repository com Cache
buildings_repository.dart:
dartimport 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/building.dart';

class BuildingsRepository {
  // In-memory cache
  List<Building>? _cachedBuildings;
  
  // Load from assets/data/buildings.json
  Future<List<Building>> getAllBuildings() async {
    // Return cache if exists
    if (_cachedBuildings != null) {
      return _cachedBuildings!;
    }
    
    // Load from JSON
    final jsonString = await rootBundle.loadString('assets/data/buildings.json');
    final List<dynamic> jsonList = json.decode(jsonString);
    
    _cachedBuildings = jsonList
        .map((json) => Building.fromJson(json as Map<String, dynamic>))
        .toList();
    
    return _cachedBuildings!;
  }

  // Get by ID
  Future<Building?> getBuildingById(String id) async {
    final buildings = await getAllBuildings();
    return buildings.firstWhere(
      (b) => b.id == id,
      orElse: () => throw BuildingNotFoundException(id),
    );
  }

  // Get by category
  Future<List<Building>> getBuildingsByCategory(BuildingCategory category) async {
    final buildings = await getAllBuildings();
    return buildings.where((b) => b.category == category).toList();
  }

  // Get by period
  Future<List<Building>> getBuildingsByPeriod(HistoricalPeriod period) async {
    final buildings = await getAllBuildings();
    return buildings.where((b) => b.existsIn.contains(period)).toList();
  }

  // Search
  Future<List<Building>> searchBuildings(String query) async {
    final buildings = await getAllBuildings();
    final lowerQuery = query.toLowerCase();
    
    return buildings.where((b) {
      return b.name.toLowerCase().contains(lowerQuery) ||
             b.nameEn.toLowerCase().contains(lowerQuery) ||
             b.description.toLowerCase().contains(lowerQuery);
    }).toList();
  }
  
  // Clear cache (útil para testes ou reload)
  void clearCache() {
    _cachedBuildings = null;
  }
}

// Custom exception
class BuildingNotFoundException implements Exception {
  final String buildingId;
  BuildingNotFoundException(this.buildingId);
  
  @override
  String toString() => 'Building not found: $buildingId';
}

🌉 FLUTTER ↔ UNITY COMMUNICATION
Unity Bridge Service:
unity_integration/services/unity_bridge_service.dart:
dartimport 'package:flutter_unity_widget/flutter_unity_widget.dart';

class UnityBridgeService {
  UnityWidgetController? _controller;
  
  // Set controller when Unity view initializes
  void setController(UnityWidgetController controller) {
    _controller = controller;
  }

  // Send message TO Unity
  void sendToUnity({
    required String gameObject,
    required String method,
    required String message,
  }) {
    _controller?.postMessage(gameObject, method, message);
  }

  // Specific messages
  void loadBuilding(String buildingId) {
    sendToUnity(
      gameObject: 'BuildingManager',
      method: 'LoadBuilding',
      message: buildingId,
    );
  }

  void changeTimePeriod(HistoricalPeriod period) {
    sendToUnity(
      gameObject: 'TimelineManager',
      method: 'SetPeriod',
      message: period.name,
    );
  }

  void startEarthquake() {
    sendToUnity(
      gameObject: 'EarthquakeController',
      method: 'StartSimulation',
      message: '',
    );
  }

  // Receive messages FROM Unity
  void onUnityMessage(String message) {
    // Parse message (JSON)
    final data = json.decode(message);
    final type = data['type'] as String;
    
    switch (type) {
      case 'building_loaded':
        _handleBuildingLoaded(data);
        break;
      case 'earthquake_phase':
        _handleEarthquakePhase(data);
        break;
      default:
        print('Unknown Unity message: $type');
    }
  }

  void _handleBuildingLoaded(Map<String, dynamic> data) {
    // Notify Flutter que Unity terminou load
    // Pode usar EventBus ou StateProvider
  }

  void _handleEarthquakePhase(Map<String, dynamic> data) {
    final phase = data['phase'] as int;
    // Update UI Flutter com fase do terramoto
  }
}
Unity C# side (FlutterBridge.cs):
csharpusing UnityEngine;
using FlutterUnityIntegration;

public class FlutterBridge : MonoBehaviour
{
    void Start()
    {
        // Register message handler
        UnityMessageManager.Instance.OnMessage += HandleMessage;
    }

    void HandleMessage(string message)
    {
        // Called when Flutter sends message
        Debug.Log($"Message from Flutter: {message}");
    }

    // Send message TO Flutter
    public void SendToFlutter(string type, object data)
    {
        var message = new
        {
            type = type,
            data = data
        };
        
        string json = JsonUtility.ToJson(message);
        UnityMessageManager.Instance.SendMessageToFlutter(json);
    }

    // Example: Building loaded callback
    public void OnBuildingLoaded(string buildingId)
    {
        SendToFlutter("building_loaded", new { building_id = buildingId });
    }
}
```

---

## 🧪 TESTING STRUCTURE
```
test/
├── domains/
│   ├── buildings/
│   │   ├── models/
│   │   │   └── building_test.dart
│   │   ├── providers/
│   │   │   └── buildings_provider_test.dart
│   │   └── repositories/
│   │       └── buildings_repository_test.dart
│   │
│   └── circuits/
│       └── ...
│
├── core/
│   ├── services/
│   │   └── analytics_service_test.dart
│   └── utils/
│       └── validators_test.dart
│
└── helpers/
    ├── mock_data.dart
    └── test_providers.dart
Exemplo test:
dart// test/domains/buildings/repositories/buildings_repository_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama/domains/buildings/buildings_domain.dart';

void main() {
  group('BuildingsRepository', () {
    late BuildingsRepository repository;

    setUp(() {
      repository = BuildingsRepository();
    });

    test('getAllBuildings returns non-empty list', () async {
      final buildings = await repository.getAllBuildings();
      
      expect(buildings, isNotEmpty);
      expect(buildings.first, isA<Building>());
    });

    test('getBuildingById returns correct building', () async {
      const testId = '1';
      final building = await repository.getBuildingById(testId);
      
      expect(building, isNotNull);
      expect(building!.id, equals(testId));
    });

    test('getBuildingById throws when not found', () async {
      expect(
        () => repository.getBuildingById('invalid_id'),
        throwsA(isA<BuildingNotFoundException>()),
      );
    });
  });
}

📝 BOAS PRÁTICAS IMPLEMENTAÇÃO
1. Naming Conventions
dart// Classes: PascalCase
class BuildingCard {}
class ARTrackingService {}

// Files: snake_case
// building_card.dart
// ar_tracking_service.dart

// Variables/Functions: camelCase
final selectedBuilding = ...;
void loadBuildings() {}

// Constants: lowerCamelCase
const maxBuildingsPerPage = 20;

// Private: prefix _
class _InternalWidget {}
void _helperFunction() {}

// Providers: descriptive + Provider suffix
final buildingsProvider = ...;
final selectedBuildingProvider = ...;
2. File Organization Rules
dart// Order inside file:
// 1. Imports (grouped)
import 'dart:async';                    // Dart SDK
import 'package:flutter/material.dart'; // Flutter
import 'package:riverpod/riverpod.dart'; // Pub packages

import '../../core/services/...';       // Relative imports
import '../models/...';

// 2. Part directives (Freezed, etc)
part 'building.freezed.dart';
part 'building.g.dart';

// 3. Constants
const kMaxNameLength = 100;

// 4. Class definition
class Building {}

// 5. Extensions (if any)
extension BuildingX on Building {}
3. Evitar Duplicação - DRY Principle
❌ MAU: Código duplicado
dart// buildings/pages/building_list_page.dart
ListTile(
  leading: CircleAvatar(backgroundImage: NetworkImage(building.imageUrl)),
  title: Text(building.name),
  subtitle: Text(building.category.name),
)

// circuits/pages/circuit_page.dart
ListTile(
  leading: CircleAvatar(backgroundImage: NetworkImage(building.imageUrl)),
  title: Text(building.name),
  subtitle: Text(building.category.name),
)
✅ BOM: Widget reutilizável
dart// shared/widgets/building_list_tile.dart
class BuildingListTile extends StatelessWidget {
  final Building building;
  final VoidCallback? onTap;
  
  const BuildingListTile({required this.building, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: NetworkImage(building.imageUrls.first),
      ),
      title: Text(building.name),
      subtitle: Text(building.category.displayName),
      onTap: onTap,
    );
  }
}

// Uso em ambos:
BuildingListTile(building: building)
4. Type Safety - Sempre!
dart// ❌ MAU: dynamic ou var esconde erros
dynamic building = getBuildingById('1');
var name = building.name; // Runtime error se building null

// ✅ BOM: Tipos explícitos
Building? building = getBuildingById('1');
String? name = building?.name; // Compile error se errado
5. Null Safety - Use-o bem
dart// ❌ MAU: Force unwrap (!)
String name = building!.name!; // Crash se null

// ✅ BOM: Null-aware operators
String name = building?.name ?? 'Unknown';

// ✅ BOM: Early return
if (building == null) return;
String name = building.name; // Aqui é seguro
6. Async/Await - Pattern Correto
dart// ❌ MAU: Fire and forget
void loadBuildings() {
  repository.getAllBuildings(); // Não espera!
}

// ✅ BOM: Await + error handling
Future<void> loadBuildings() async {
  try {
    final buildings = await repository.getAllBuildings();
    // Usa buildings...
  } catch (e) {
    // Handle error
    print('Error loading buildings: $e');
  }
}

🎯 CHECKLIST ANTES DE COMMITAR
markdown✅ Código está no domínio correto?
✅ Imports organizados (Dart → Flutter → Packages → Relative)?
✅ Sem warnings no IDE?
✅ Tipos explícitos (não dynamic/var)?
✅ Null safety usado corretamente?
✅ Widgets pequenos (<100 linhas)?
✅ Providers bem nomeados?
✅ Comentários onde necessário (não óbvios)?
✅ Formatado (dart format .)?
✅ Tests passam (flutter test)?

🚀 PRÓXIMOS PASSOS PRÁTICOS
Semana 1 - Setup Estrutura:
bash# 1. Criar projeto
flutter create grande_panorama_ar
cd grande_panorama_ar

# 2. Criar estrutura pastas
mkdir -p lib/app
mkdir -p lib/core/{services,utils,extensions,errors,network}
mkdir -p lib/shared/{widgets,layouts}
mkdir -p lib/domains/{onboarding,ar_tracking,buildings,timeline,circuits,audio_guide,ai_assistant,earthquake,unity_integration,gamification,maps,analytics,settings}

# 3. Adicionar dependências (pubspec.yaml)
flutter pub add riverpod
flutter pub add flutter_riverpod
flutter pub add freezed_annotation
flutter pub add json_annotation
flutter pub add go_router
flutter pub add cached_network_image
flutter pub add ar_flutter_plugin
flutter pub add flutter_unity_widget

flutter pub add --dev build_runner
flutter pub add --dev freezed
flutter pub add --dev json_serializable
flutter pub add --dev flutter_lints

# 4. Copilot setup
code . # Abre VS Code com Copilot
Semana 2 - Primeiro Domain (Buildings):
bash# Criar ficheiros base
touch lib/domains/buildings/models/building.dart
touch lib/domains/buildings/repositories/buildings_repository.dart
touch lib/domains/buildings/providers/buildings_provider.dart
touch lib/domains/buildings/widgets/building_card.dart
touch lib/domains/buildings/pages/buildings_list_page.dart
touch lib/domains/buildings/buildings_domain.dart

# Criar JSON data
mkdir -p assets/data
touch assets/data/buildings.json
Depois é iterar domínio a domínio, seguindo a estrutura.

Queres que detalhe algum domínio específico (ex: AR Tracking completo) ou algum pattern em particular? 🎯Dá-me agora o guia para as tarefas para o set up inicial. Exemplo tendo a estrutura de pastas, que files criar para ter uma home page simples com um screen grande  e para "import" ?? Uma imagem base e depois implementar "point matching??" Isto é um bom primeiro passo? Pego na imagem do mosaico e faço so um sreen em que eu vou movendo a imagem e automaticamente aparecem os pontos identificados na imagem? Ex castelo são Jorge, mosteiro Jerónimos etc?12:56🚀 GUIA SETUP INICIAL - PRIMEIROS PASSOS PRÁTICOS

📋 ROADMAP DO MVP INICIAL (Primeiras 2 Semanas)
Meta Final desta Secção:
App funcional onde:

✅ Abre e vê imagem completa do Grande Panorama
✅ Pode fazer pan/zoom na imagem
✅ Pontos de interesse (POIs) aparecem automaticamente sobre edifícios
✅ Toca num ponto → popup com info básica do edifício

SEM AR ainda (isso vem depois) - primeiro dominar manipulação imagem + POIs.

🎯 FASE 0: SETUP PROJETO (2-3 horas)
Step 1: Criar Projeto Flutter
bash# Terminal
flutter create grande_panorama_ar
cd grande_panorama_ar

# Testar que funciona
flutter run
# Deve abrir app demo Flutter padrão

Step 2: Limpar Projeto Demo
bash# Apaga ficheiro demo
rm lib/main.dart

# Cria estrutura base
mkdir -p lib/app
mkdir -p lib/core/services
mkdir -p lib/shared/widgets
mkdir -p lib/domains/panorama/{models,providers,widgets,pages}
mkdir -p assets/images
mkdir -p assets/data

Step 3: Adicionar Dependências
Edita pubspec.yaml:
yamlname: grande_panorama_ar
description: AR app for Grande Panorama de Lisboa
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  
  # State Management
  flutter_riverpod: ^2.4.9
  
  # Image handling
  cached_network_image: ^3.3.0
  
  # Interactive image viewer (pan/zoom)
  photo_view: ^0.14.0
  
  # JSON
  freezed_annotation: ^2.4.1
  json_annotation: ^4.8.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.1
  
  # Code generation
  build_runner: ^2.4.6
  freezed: ^2.4.5
  json_serializable: ^6.7.1

flutter:
  uses-material-design: true
  
  assets:
    - assets/images/
    - assets/data/
bash# Instalar dependências
flutter pub get

Step 4: Obter Imagem do Panorama
Opção A - Alta Resolução (Recomendado):

Vai ao site do museu ou Google Arts & Culture
Procura "Grande Panorama Lisboa Gabriel del Barco"
Download maior resolução possível (idealmente 8000+ px width)
Salva como panorama_full.jpg em assets/images/

Opção B - Placeholder Temporário:
bash# Por agora, usa uma imagem placeholder qualquer de Lisboa antiga
# Podes substituir depois pela real
Optimização da imagem:
bash# Se imagem for MUITO grande (>20MB), redimensiona:
# macOS/Linux com ImageMagick:
convert panorama_full.jpg -resize 6000x panorama_optimized.jpg

# Ou online: https://squoosh.app/
# Target: ~5-10MB, 4000-6000px width
Coloca imagem final em: assets/images/panorama_full.jpg

Step 5: Dados POIs Iniciais
Cria assets/data/pois.json com 10 pontos para começar:
json[
  {
    "id": "1",
    "name": "Castelo de São Jorge",
    "nameEn": "St. George's Castle",
    "category": "power",
    "x": 0.72,
    "y": 0.35,
    "description": "Fortificação moura do século XI, símbolo de Lisboa.",
    "descriptionEn": "Moorish fortification from 11th century, symbol of Lisbon.",
    "survived1755": true
  },
  {
    "id": "2",
    "name": "Sé de Lisboa",
    "nameEn": "Lisbon Cathedral",
    "category": "religious",
    "x": 0.68,
    "y": 0.42,
    "description": "Catedral gótica de 1147, igreja mais antiga de Lisboa.",
    "descriptionEn": "Gothic cathedral from 1147, oldest church in Lisbon.",
    "survived1755": true
  },
  {
    "id": "3",
    "name": "Paço da Ribeira",
    "nameEn": "Ribeira Palace",
    "category": "power",
    "x": 0.50,
    "y": 0.60,
    "description": "Palácio Real à beira-Tejo. Destruído no terramoto de 1755.",
    "descriptionEn": "Royal Palace by the Tagus. Destroyed in 1755 earthquake.",
    "survived1755": false
  },
  {
    "id": "4",
    "name": "Mosteiro dos Jerónimos",
    "nameEn": "Jerónimos Monastery",
    "category": "religious",
    "x": 0.15,
    "y": 0.50,
    "description": "Obra-prima manuelina de 1501. Sobreviveu ao terramoto.",
    "descriptionEn": "Manueline masterpiece from 1501. Survived the earthquake.",
    "survived1755": true
  },
  {
    "id": "5",
    "name": "Torre de Belém",
    "nameEn": "Belém Tower",
    "category": "maritime",
    "x": 0.08,
    "y": 0.55,
    "description": "Torre defensiva de 1519, Património Mundial UNESCO.",
    "descriptionEn": "Defensive tower from 1519, UNESCO World Heritage.",
    "survived1755": true
  },
  {
    "id": "6",
    "name": "Convento do Carmo",
    "nameEn": "Carmo Convent",
    "category": "religious",
    "x": 0.58,
    "y": 0.38,
    "description": "Convento gótico de 1389. Destruído, ficou em ruínas.",
    "descriptionEn": "Gothic convent from 1389. Destroyed, left in ruins.",
    "survived1755": false
  },
  {
    "id": "7",
    "name": "Igreja de São Vicente de Fora",
    "nameEn": "St. Vincent Outside the Walls",
    "category": "religious",
    "x": 0.78,
    "y": 0.40,
    "description": "Mosteiro maneirista de 1582, panteão real português.",
    "descriptionEn": "Mannerist monastery from 1582, Portuguese royal pantheon.",
    "survived1755": true
  },
  {
    "id": "8",
    "name": "Terreiro do Paço",
    "nameEn": "Commerce Square",
    "category": "civil",
    "x": 0.52,
    "y": 0.65,
    "description": "Praça principal de Lisboa, em frente ao Paço da Ribeira.",
    "descriptionEn": "Lisbon's main square, in front of Ribeira Palace.",
    "survived1755": false
  },
  {
    "id": "9",
    "name": "Igreja de Santa Engrácia",
    "nameEn": "Santa Engrácia Church",
    "category": "religious",
    "x": 0.82,
    "y": 0.48,
    "description": "Igreja barroca iniciada em 1682, atual Panteão Nacional.",
    "descriptionEn": "Baroque church started 1682, now National Pantheon.",
    "survived1755": true
  },
  {
    "id": "10",
    "name": "Alfândega",
    "nameEn": "Customs House",
    "category": "maritime",
    "x": 0.48,
    "y": 0.62,
    "description": "Casa da Alfândega junto ao Tejo. Destruída em 1755.",
    "descriptionEn": "Customs House by the Tagus. Destroyed in 1755.",
    "survived1755": false
  }
]
Nota sobre coordenadas (x, y):

x: posição horizontal (0.0 = esquerda, 1.0 = direita)
y: posição vertical (0.0 = topo, 1.0 = fundo)
Valores são percentuais da imagem completa
Vais ajustar estes valores olhando para tua imagem real


🏗️ FASE 1: CÓDIGO BASE (3-4 horas)
Step 1: Models - POI Data Class
Cria lib/domains/panorama/models/poi.dart:
dartimport 'package:freezed_annotation/freezed_annotation.dart';

part 'poi.freezed.dart';
part 'poi.g.dart';

@freezed
class POI with _$POI {
  const factory POI({
    required String id,
    required String name,
    required String nameEn,
    required String category,
    required double x, // 0.0 - 1.0 (percentual horizontal)
    required double y, // 0.0 - 1.0 (percentual vertical)
    required String description,
    required String descriptionEn,
    @JsonKey(name: 'survived1755') required bool survived1755,
  }) = _POI;

  factory POI.fromJson(Map<String, dynamic> json) => _$POIFromJson(json);
}

// Categorias como enum (opcional, mas bom para type safety)
enum POICategory {
  @JsonValue('power') power,
  @JsonValue('religious') religious,
  @JsonValue('civil') civil,
  @JsonValue('maritime') maritime,
}

extension POICategoryX on POICategory {
  String get displayName {
    switch (this) {
      case POICategory.power:
        return 'Poder';
      case POICategory.religious:
        return 'Religioso';
      case POICategory.civil:
        return 'Civil';
      case POICategory.maritime:
        return 'Marítimo';
    }
  }
  
  // Ícone por categoria
  String get icon {
    switch (this) {
      case POICategory.power:
        return '👑';
      case POICategory.religious:
        return '⛪';
      case POICategory.civil:
        return '🏛️';
      case POICategory.maritime:
        return '⚓';
    }
  }
}
Gera código Freezed:
bashflutter pub run build_runner build --delete-conflicting-outputs

Step 2: Repository - Carregar POIs do JSON
Cria lib/domains/panorama/repositories/pois_repository.dart:
dartimport 'dart:convert';
import 'package:flutter/services.dart';
import '../models/poi.dart';

class POIsRepository {
  // Cache em memória
  List<POI>? _cachedPOIs;

  Future<List<POI>> loadPOIs() async {
    // Se já carregou, retorna cache
    if (_cachedPOIs != null) {
      return _cachedPOIs!;
    }

    // Carrega JSON
    final String jsonString = await rootBundle.loadString('assets/data/pois.json');
    final List<dynamic> jsonList = json.decode(jsonString);

    // Parse para POI objects
    _cachedPOIs = jsonList
        .map((json) => POI.fromJson(json as Map<String, dynamic>))
        .toList();

    return _cachedPOIs!;
  }

  // Helper: encontrar POI por ID
  Future<POI?> getPOIById(String id) async {
    final pois = await loadPOIs();
    try {
      return pois.firstWhere((poi) => poi.id == id);
    } catch (e) {
      return null;
    }
  }

  // Limpar cache (útil para reload)
  void clearCache() {
    _cachedPOIs = null;
  }
}

Step 3: Providers - State Management
Cria lib/domains/panorama/providers/panorama_providers.dart:
dartimport 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/poi.dart';
import '../repositories/pois_repository.dart';

// Repository provider (singleton)
final poisRepositoryProvider = Provider<POIsRepository>((ref) {
  return POIsRepository();
});

// POIs list provider (async)
final poisProvider = FutureProvider<List<POI>>((ref) async {
  final repository = ref.watch(poisRepositoryProvider);
  return repository.loadPOIs();
});

// Selected POI provider (null quando nenhum selecionado)
final selectedPOIProvider = StateProvider<POI?>((ref) => null);

// Show/hide POIs toggle
final showPOIsProvider = StateProvider<bool>((ref) => true);

Step 4: Widget - POI Marker (Pin na imagem)
Cria lib/domains/panorama/widgets/poi_marker.dart:
dartimport 'package:flutter/material.dart';
import '../models/poi.dart';

class POIMarker extends StatelessWidget {
  final POI poi;
  final VoidCallback onTap;

  const POIMarker({
    Key? key,
    required this.poi,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: poi.survived1755 
              ? Colors.green.withOpacity(0.9)
              : Colors.red.withOpacity(0.9),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Center(
          child: Text(
            _getCategoryIcon(poi.category),
            style: const TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }

  String _getCategoryIcon(String category) {
    switch (category) {
      case 'power':
        return '👑';
      case 'religious':
        return '⛪';
      case 'civil':
        return '🏛️';
      case 'maritime':
        return '⚓';
      default:
        return '📍';
    }
  }
}

Step 5: Widget - POI Info Bottom Sheet
Cria lib/domains/panorama/widgets/poi_info_sheet.dart:
dartimport 'package:flutter/material.dart';
import '../models/poi.dart';

class POIInfoSheet extends StatelessWidget {
  final POI poi;

  const POIInfoSheet({Key? key, required this.poi}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Título
          Row(
            children: [
              Text(
                _getCategoryIcon(poi.category),
                style: const TextStyle(fontSize: 32),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      poi.name,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Text(
                      poi.nameEn,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Status Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: poi.survived1755 ? Colors.green[50] : Colors.red[50],
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: poi.survived1755 ? Colors.green : Colors.red,
              ),
            ),
            child: Text(
              poi.survived1755 
                  ? '✓ Sobreviveu ao Terramoto 1755'
                  : '✕ Destruído no Terramoto 1755',
              style: TextStyle(
                color: poi.survived1755 ? Colors.green[900] : Colors.red[900],
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Descrição
          Text(
            poi.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),

          const SizedBox(height: 24),

          // Botões de ação
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ActionButton(
                icon: Icons.info_outline,
                label: 'Mais Info',
                onTap: () {
                  // TODO: Navegar para página detalhes
                },
              ),
              _ActionButton(
                icon: Icons.map_outlined,
                label: 'Ver no Mapa',
                onTap: () {
                  // TODO: Abrir Google Maps
                },
              ),
              _ActionButton(
                icon: Icons.share_outlined,
                label: 'Partilhar',
                onTap: () {
                  // TODO: Share
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getCategoryIcon(String category) {
    switch (category) {
      case 'power':
        return '👑';
      case 'religious':
        return '⛪';
      case 'civil':
        return '🏛️';
      case 'maritime':
        return '⚓';
      default:
        return '📍';
    }
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, size: 28, color: Theme.of(context).primaryColor),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Step 6: Page - Panorama Viewer (Main Screen)
Cria lib/domains/panorama/pages/panorama_page.dart:
dartimport 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_view/photo_view.dart';
import '../models/poi.dart';
import '../providers/panorama_providers.dart';
import '../widgets/poi_marker.dart';
import '../widgets/poi_info_sheet.dart';

class PanoramaPage extends ConsumerStatefulWidget {
  const PanoramaPage({Key? key}) : super(key: key);

  @override
  ConsumerState<PanoramaPage> createState() => _PanoramaPageState();
}

class _PanoramaPageState extends ConsumerState<PanoramaPage> {
  final PhotoViewController _photoViewController = PhotoViewController();

  @override
  void dispose() {
    _photoViewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final poisAsync = ref.watch(poisProvider);
    final showPOIs = ref.watch(showPOIsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Grande Panorama de Lisboa'),
        actions: [
          // Toggle POIs visibility
          IconButton(
            icon: Icon(showPOIs ? Icons.visibility : Icons.visibility_off),
            onPressed: () {
              ref.read(showPOIsProvider.notifier).state = !showPOIs;
            },
            tooltip: showPOIs ? 'Ocultar Pontos' : 'Mostrar Pontos',
          ),
          // Reset zoom
          IconButton(
            icon: const Icon(Icons.zoom_out_map),
            onPressed: () {
              _photoViewController.reset();
            },
            tooltip: 'Reset Zoom',
          ),
        ],
      ),
      body: poisAsync.when(
        data: (pois) => _buildPanoramaView(pois, showPOIs),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Erro ao carregar: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref.invalidate(poisProvider);
                },
                child: const Text('Tentar Novamente'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPanoramaView(List<POI> pois, bool showPOIs) {
    return Stack(
      children: [
        // Imagem com zoom/pan
        PhotoView(
          imageProvider: const AssetImage('assets/images/panorama_full.jpg'),
          controller: _photoViewController,
          minScale: PhotoViewComputedScale.contained,
          maxScale: PhotoViewComputedScale.covered * 4.0,
          initialScale: PhotoViewComputedScale.contained,
          backgroundDecoration: const BoxDecoration(
            color: Colors.black,
          ),
          loadingBuilder: (context, event) => const Center(
            child: CircularProgressIndicator(),
          ),
          errorBuilder: (context, error, stackTrace) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.broken_image, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text('Erro ao carregar imagem do panorama'),
                const SizedBox(height: 8),
                Text('$error', style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),

        // POI Markers overlay
        if (showPOIs)
          ...pois.map((poi) => _buildPOIMarker(poi)),

        // Legend
        if (showPOIs) _buildLegend(),
      ],
    );
  }

  Widget _buildPOIMarker(POI poi) {
    return Positioned(
      // Converte coordenadas % para pixels
      // Usa LayoutBuilder para saber tamanho da tela
      left: null, // Será calculado no LayoutBuilder
      top: null,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Get screen size
          final screenWidth = MediaQuery.of(context).size.width;
          final screenHeight = MediaQuery.of(context).size.height;

          // Calcula posição (ajusta conforme zoom - simplificado)
          final left = poi.x * screenWidth - 20; // -20 = metade largura marker
          final top = poi.y * screenHeight - 20;

          return Transform.translate(
            offset: Offset(left, top),
            child: POIMarker(
              poi: poi,
              onTap: () => _showPOIInfo(poi),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLegend() {
    return Positioned(
      top: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Legenda',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _LegendItem(
              color: Colors.green,
              label: 'Sobreviveu 1755',
            ),
            _LegendItem(
              color: Colors.red,
              label: 'Destruído 1755',
            ),
          ],
        ),
      ),
    );
  }

  void _showPOIInfo(POI poi) {
    // Set selected POI
    ref.read(selectedPOIProvider.notifier).state = poi;

    // Show bottom sheet
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => POIInfoSheet(poi: poi),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
NOTA IMPORTANTE: Este código tem bug proposital - os markers não seguem o zoom/pan corretamente. Vamos corrigir já a seguir!

Step 7: Main App Entry Point
Cria lib/main.dart:
dartimport 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'domains/panorama/pages/panorama_page.dart';

void main() {
  runApp(
    // Wrap app com ProviderScope (Riverpod)
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Grande Panorama AR',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const PanoramaPage(),
    );
  }
}

🐛 FASE 2: CORRIGIR POI MARKERS (2-3 horas)
Problema: Markers não seguem zoom/pan
O código acima coloca markers em posições fixas da tela, mas quando damos zoom/pan na imagem, os markers ficam desalinhados.
Solução: Usar Stack + Transform sobre PhotoView corretamente.

Abordagem Melhor: Custom Painter para POIs
Substitui _buildPOIMarker() e overlay por uma abordagem diferente:
Cria lib/domains/panorama/widgets/panorama_with_pois.dart:
dartimport 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import '../models/poi.dart';

class PanoramaWithPOIs extends StatefulWidget {
  final List<POI> pois;
  final Function(POI) onPOITap;
  final bool showPOIs;

  const PanoramaWithPOIs({
    Key? key,
    required this.pois,
    required this.onPOITap,
    required this.showPOIs,
  }) : super(key: key);

  @override
  State<PanoramaWithPOIs> createState() => _PanoramaWithPOIsState();
}

class _PanoramaWithPOIsState extends State<PanoramaWithPOIs> {
  final PhotoViewController _controller = PhotoViewController();
  
  // Tracking da transformação atual
  Offset _position = Offset.zero;
  double _scale = 1.0;

  @override
  void initState() {
    super.initState();
    _controller.outputStateStream.listen((PhotoViewControllerValue value) {
      setState(() {
        _position = value.position;
        _scale = value.scale ?? 1.0;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;

        return Stack(
          children: [
            // PhotoView da imagem
            PhotoView(
              imageProvider: const AssetImage('assets/images/panorama_full.jpg'),
              controller: _controller,
              minScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 4.0,
              initialScale: PhotoViewComputedScale.contained,
              backgroundDecoration: const BoxDecoration(color: Colors.black),
            ),

            // POI Markers que seguem transformação
            if (widget.showPOIs)
              ...widget.pois.map((poi) {
                // Calcula posição transformada
                final markerX = (poi.x * screenWidth * _scale) + _position.dx;
                final markerY = (poi.y * screenHeight * _scale) + _position.dy;

                return Positioned(
                  left: markerX - 20, // Center marker (40px / 2)
                  top: markerY - 20,
                  child: GestureDetector(
                    onTap: () => widget.onPOITap(poi),
                    child: _buildMarker(poi),
                  ),
                );
              }).toList(),
          ],
        );
      },
    );
  }

  Widget _buildMarker(POI poi) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: poi.survived1755 
            ? Colors.green.withOpacity(0.9)
            : Colors.red.withOpacity(0.9),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: Text(
          _getCategoryIcon(poi.category),
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
  }

  String _getCategoryIcon(String category) {
    switch (category) {
      case 'power':
        return '👑';
      case 'religious':
        return '⛪';
      case 'civil':
        return '🏛️';
      case 'maritime':
        return '⚓';
      default:
        return '📍';
    }
  }
}
Atualiza panorama_page.dart para usar:
dart// Substitui _buildPanoramaView() por:
Widget _buildPanoramaView(List<POI> pois, bool showPOIs) {
  return Stack(
    children: [
      PanoramaWithPOIs(
        pois: pois,
        showPOIs: showPOIs,
        onPOITap: _showPOIInfo,
      ),
      if (showPOIs) _buildLegend(),
    ],
  );
}

✅ FASE 3: CALIBRAR COORDENADAS POIs (1-2 horas)
Agora precisas ajustar os valores x/y em pois.json para alinharem com tua imagem real.
Ferramenta Helper - Coordinate Finder
Cria modo debug para clicar na imagem e ver coordenadas:
Adiciona em PanoramaWithPOIs:
dart// Adiciona ao build():
GestureDetector(
  onTapDown: (details) {
    if (kDebugMode) { // só em modo debug
      final RenderBox box = context.findRenderObject() as RenderBox;
      final localPosition = box.globalToLocal(details.globalPosition);
      
      final screenWidth = box.size.width;
      final screenHeight = box.size.height;
      
      // Calcula coordenadas relativas (0.0 - 1.0)
      final relativeX = localPosition.dx / screenWidth;
      final relativeY = localPosition.dy / screenHeight;
      
      print('📍 POI Coordinate: x: ${relativeX.toStringAsFixed(3)}, y: ${relativeY.toStringAsFixed(3)}');
      
      // Mostra também na tela
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('x: ${relativeX.toStringAsFixed(3)}, y: ${relativeY.toStringAsFixed(3)}'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  },
  child: Container(color: Colors.transparent), // Overlay invisível
),
```

**Como usar:**
1. Run app em modo debug
2. Clica num edifício na imagem
3. Console mostra: `📍 POI Coordinate: x: 0.723, y: 0.348`
4. Copia valores para `pois.json`

---

## 🧪 FASE 4: TESTAR E ITERAR (ongoing)

### **Checklist Funcionalidades:**
```
✅ App abre sem crashes
✅ Imagem panorama carrega
✅ Pode fazer zoom in/out
✅ Pode fazer pan (arrastar imagem)
✅ 10 POI markers aparecem
✅ Markers ficam sobre edifícios corretos
✅ Markers seguem zoom/pan corretamente
✅ Tocar marker abre bottom sheet
✅ Bottom sheet mostra info correta
✅ Toggle POIs (mostrar/esconder) funciona
✅ Reset zoom funciona
✅ Performance OK (sem lag)

Testing no Dispositivo Real:
bash# Android
flutter run

# iOS (precisa Mac + Xcode)
flutter run

# Se tiveres problemas:
flutter clean
flutter pub get
flutter run

🎨 PRÓXIMOS PASSOS (Semana 2)
Depois do básico funcionar, adiciona:
1. Lista de POIs (Sidebar)
dart// Nova página: lib/domains/panorama/pages/pois_list_page.dart
// Acesso via Drawer lateral
2. Filtros por Categoria
dart// Botões: Religiosos | Poder | Civil | Marítimo
// Filtra markers visíveis
3. Search POIs
dart// TextField no AppBar
// Pesquisa por nome, filtra lista
4. Melhorar Markers
dart// Animação pulse quando POI descoberto
// Número badge se POI tem múltiplas infos
5. Onboarding
dart// Primeira vez: tutorial
// "Zoom na imagem", "Toca nos pontos verdes", etc.

🔧 TROUBLESHOOTING COMUM
Imagem não aparece:
yaml# Verifica pubspec.yaml tem:
flutter:
  assets:
    - assets/images/

# E ficheiro existe:
assets/images/panorama_full.jpg
JSON parse error:
bash# Valida JSON em: https://jsonlint.com/
# Copia pois.json, valida sintaxe
Freezed não gera ficheiros:
bashflutter pub run build_runner build --delete-conflicting-outputs

# Se continuar erro:
flutter pub cache repair
flutter pub get
```

### **Markers desalinhados:**
```
# Calibra coordenadas usando modo debug
# Clica exatamente no centro de cada edifício
# Ajusta valores em pois.json
```

---

## 📊 ESTRUTURA FINAL DESTE SETUP
```
grande_panorama_ar/
├── lib/
│   ├── main.dart
│   └── domains/
│       └── panorama/
│           ├── models/
│           │   └── poi.dart (.freezed, .g gerados)
│           ├── repositories/
│           │   └── pois_repository.dart
│           ├── providers/
│           │   └── panorama_providers.dart
│           ├── widgets/
│           │   ├── poi_marker.dart (deprecated)
│           │   ├── poi_info_sheet.dart
│           │   └── panorama_with_pois.dart
│           └── pages/
│               └── panorama_page.dart
│
├── assets/
│   ├── images/
│   │   └── panorama_full.jpg
│   └── data/
│       └── pois.json
│
└── pubspec.yaml
```

---

## ✅ CHECKLIST FINAL - ESTÁ PRONTO QUANDO:
```
☑ App compila sem erros
☑ Imagem panorama carrega (<5s)
☑ Zoom suave (60 FPS)
☑ 10 POI markers visíveis e alinhados
☑ Toque em marker → bottom sheet correto
☑ Info sheet tem nome, descrição, badge status 1755
☑ Toggle POIs funciona
☑ Reset zoom funciona
☑ Testado em dispositivo real (não só emulador)
☑ Screenshot tirado para mostrar ao orientador ✨

🚀 PRÓXIMA MILESTONE (Semana 2-3)
Depois disto funcionar, vais adicionar:

AR real (ar_flutter_plugin)
Image tracking (reconhecer parede museu)
Overlay AR (markers aparecem sobre parede real)
Timeline temporal (slider para viajar épocas)

Mas primeiro, domina este setup básico! É fundação de tudo.
