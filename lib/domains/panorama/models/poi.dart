import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../i18n/models/translatable_string.dart';

// Freezed will generate immutable model code
part 'poi.freezed.dart';
part 'poi.g.dart';

/// @index-model panorama
/// @layer domain
/// @description Ponto de Interesse (POI) - edifício histórico no panorama de Lisboa
/// @fields id, name (TranslatableString), category, x, y, description, survived1755
/// @serialization freezed + json_serializable
/// @depends-on utils/i18n/models/translatable_string
///
/// Represents a Point of Interest (POI) in the panorama
///
/// Each POI is a historical building or landmark in Lisbon
/// that appears in the Grande Panorama de Lisboa painting.
///
/// POIs have:
/// - A unique identifier
/// - Multilingual name and description
/// - Category (power, religious, civil, maritime)
/// - Position coordinates on the panorama image (0.0-1.0)
/// - Survival status from the 1755 earthquake
@freezed
sealed class POI with _$POI {
  /// Creates a POI
  ///
  /// [id]: Unique identifier (e.g., "1", "2", etc.)
  /// [name]: Translatable name (Portuguese and English)
  /// [category]: Type of building (power/religious/civil/maritime)
  /// [x]: Horizontal position on panorama (0.0 = left, 1.0 = right)
  /// [y]: Vertical position on panorama (0.0 = top, 1.0 = bottom)
  /// [description]: Translatable description with historical info
  /// [survivedEarthquake1755]: Whether the building survived the 1755 earthquake
  const factory POI({
    required String id,

    /// Name of the building in multiple languages
    /// Example: { pt: "Castelo de São Jorge", en: "St. George's Castle" }
    required TranslatableString name,

    /// Category/type of building
    /// Values: "power", "religious", "civil", "maritime"
    required String category,

    /// Horizontal position as percentage (0.0 - 1.0)
    /// 0.0 = leftmost edge, 1.0 = rightmost edge
    required double x,

    /// Vertical position as percentage (0.0 - 1.0)
    /// 0.0 = top edge, 1.0 = bottom edge
    required double y,

    /// Description with historical information in multiple languages
    required TranslatableString description,

    /// Did this building survive the 1755 Lisbon earthquake?
    /// true = survived, false = destroyed
    required bool survived1755,
  }) = _POI;

  /// Create POI from JSON data
  ///
  /// Expected JSON format:
  /// ```json
  /// {
  ///   "id": "1",
  ///   "name": {
  ///     "pt": "Castelo de São Jorge",
  ///     "en": "St. George's Castle"
  ///   },
  ///   "category": "power",
  ///   "x": 0.72,
  ///   "y": 0.35,
  ///   "description": {
  ///     "pt": "Fortificação moura...",
  ///     "en": "Moorish fortification..."
  ///   },
  ///   "survived1755": true
  /// }
  /// ```
  factory POI.fromJson(Map<String, dynamic> json) => _$POIFromJson(json);
}

/// @index-model panorama-category
/// @layer domain
/// @description Categoria de POI (poder, religioso, civil, marítimo)
/// @fields power, religious, civil, maritime
/// @serialization json_annotation
///
/// Enum for POI categories
///
/// Each category represents a type of building and has:
/// - JSON value for serialization
/// - Display name in Portuguese and English
/// - Icon emoji for visual representation
enum POICategory {
  /// Buildings related to political/military power (castles, palaces)
  @JsonValue('power')
  power,

  /// Religious buildings (churches, monasteries, convents)
  @JsonValue('religious')
  religious,

  /// Civil buildings (squares, government buildings)
  @JsonValue('civil')
  civil,

  /// Maritime/port-related buildings (customs house, docks)
  @JsonValue('maritime')
  maritime,
}

/// @index-extension POICategory
/// @layer domain
/// @description Adiciona nomes display (PT/EN) e ícones emoji para cada categoria
/// @domain-usage panorama (UI dos marcadores e info sheets)
///
/// Extension methods for POICategory
///
/// Provides display names and icons for each category
extension POICategoryX on POICategory {
  /// Get category name in Portuguese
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

  /// Get category name in English
  String get displayNameEn {
    switch (this) {
      case POICategory.power:
        return 'Power';
      case POICategory.religious:
        return 'Religious';
      case POICategory.civil:
        return 'Civil';
      case POICategory.maritime:
        return 'Maritime';
    }
  }

  /// Get icon emoji for category
  ///
  /// Visual representation used in markers and UI
  String get icon {
    switch (this) {
      case POICategory.power:
        return '👑'; // Crown for power
      case POICategory.religious:
        return '⛪'; // Church for religious
      case POICategory.civil:
        return '🏛️'; // Classical building for civil
      case POICategory.maritime:
        return '⚓'; // Anchor for maritime
    }
  }
}
