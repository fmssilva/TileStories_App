import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../utils/i18n/models/translatable_string.dart';

// Freezed will generate immutable model code
part 'poi.freezed.dart';
part 'poi.g.dart';

/// @index-model panorama
/// @layer domain
/// @description Ponto de Interesse (POI) - edifício histórico no panorama de Lisboa
/// @fields id, name (TranslatableString), poiType, x, y, description, survivalStatus, destructionLevel
/// @serialization freezed + json_serializable
/// @depends-on utils/i18n/models/translatable_string
///
/// Represents a Point of Interest (POI) in the panorama.
/// Each POI is a historical building or landmark in Lisbon
/// appearing in the Grande Panorama de Lisboa painting.
@freezed
sealed class POI with _$POI {
  const factory POI({
    required String id,

    /// Name of the building in multiple languages.
    required TranslatableString name,

    /// Legacy category string — kept for backward-compat with existing JSON.
    /// New code should use [poiTypeEnum] via the POIX extension.
    /// Values: "power", "religious", "civil", "maritime", "residential",
    ///         "military", "infrastructure", "landscape", "commerce"
    required String category,

    /// Horizontal position as percentage (0.0 - 1.0). 0.0 = leftmost edge.
    required double x,

    /// Vertical position as percentage (0.0 - 1.0). 0.0 = top edge.
    required double y,

    /// Description with historical information in multiple languages.
    required TranslatableString description,

    /// 3-state outcome from the 1755 Lisbon earthquake.
    /// "intact" | "damaged" | "destroyed"
    required String survivalStatus,

    /// Earthquake destruction level 0–100.
    /// 0 = fully intact, 100 = completely vanished.
    /// Drives marker border color (green→red spectrum) and style (solid→dotted).
    /// Defaults to 0 (intact) when omitted from JSON.
    @Default(0) int destructionLevel,

    /// Optional URL of a current-day photograph of the building (or its site).
    /// Used by the "Then vs Now" widget. Content-gated — null until sourced.
    String? currentPhotoUrl,

    /// Display priority for marker crowding resolution (1=most important, 5=least).
    @Default(5) int priority,
  }) = _POI;

  /// Create POI from JSON data.
  ///
  /// Expected JSON format:
  /// ```json
  /// {
  ///   "id": "1",
  ///   "name": { "pt": "Castelo de São Jorge", "en": "St. George's Castle" },
  ///   "category": "power",
  ///   "x": 0.72,
  ///   "y": 0.35,
  ///   "description": { "pt": "Fortificação moura...", "en": "Moorish fortification..." },
  ///   "survivalStatus": "intact"
  /// }
  /// ```
  factory POI.fromJson(Map<String, dynamic> json) => _$POIFromJson(json);
}

// ── Destruction color ramp ────────────────────────────────────────────────────

/// Destruction-level color ramp — 6 stops, 0 % intact → 100 % vanished.
/// Single source of truth: used by [ARPOIMarker] border and
/// [POILegendButton] spectrum bar.
const List<Color> kDestructionColors = [
  Color(0xFF22C55E), //   0 % — intact
  Color(0xFF84CC16), //  20 % — minor
  Color(0xFFEAB308), //  40 % — partial
  Color(0xFFF97316), //  60 % — heavy
  Color(0xFFEF4444), //  80 % — ruins
  Color(0xFF991B1B), // 100 % — vanished
];

// ── POIType ───────────────────────────────────────────────────────────────────

/// Eight semantic building types for the Grande Panorama.
///
/// Each type encodes: colour (marker background), icon path (SVG-like custom
/// painter key), and multilingual display name.
///
/// Design decision: 8 types > 5 legacy categories — provides richer visual
/// vocabulary without overwhelming the legend. Colors match the HTML design
/// files (poi_markers_legend_menu.html + poi_markers_style.html).
///
/// Backward-compat: the legacy [POI.category] string still parses into this
/// via [POIX.poiTypeEnum].
enum POIType {
  /// Churches, convents, chapels — deep violet.
  religious,

  /// Royal palaces, noble quintas, gardens — amber/gold.
  royal,

  /// Castles, towers, coastal forts — crimson.
  military,

  /// Residential blocks, squares, hospitals — cobalt blue.
  civic,

  /// Quays, shipyards, fishing villages — teal/cyan.
  maritime,

  /// Bridges, city gates, fountains, mills — stone grey.
  infrastructure,

  /// Hills, streams, viewpoints — forest green.
  landscape,

  /// Markets, merchant houses — warm orange.
  commerce,
}

// ── POIType extensions ────────────────────────────────────────────────────────

extension POITypeX on POIType {
  /// Dark background fill colour for the marker circle.
  /// Exact values from poi_markers_style.html CSS variables (--rel-bg etc).
  /// Deep-tinted type colours ensure white icons always contrast.
  Color get markerBackground {
    return switch (this) {
      POIType.religious => const Color(0xFF2E1065), // --rel-bg
      POIType.royal => const Color(0xFF451A03), // --roy-bg
      POIType.military => const Color(0xFF450A0A), // --mil-bg
      POIType.civic => const Color(0xFF172554), // --civ-bg
      POIType.maritime => const Color(0xFF083344), // --mar-bg
      POIType.infrastructure => const Color(0xFF0F172A), // --inf-bg
      POIType.landscape => const Color(0xFF052E16), // --lan-bg
      POIType.commerce => const Color(0xFF431407), // --com-bg
    };
  }

  /// Icon fill colour. HTML spec: icons are always white/cream on dark bg —
  /// never type-coloured. Using parchment at 92% to match --parch.
  Color get iconColor => const Color(0xEBF0E6CC); // parchment 92%

  /// Saturated accent colour used for pulse rings, glow, and legend dots.
  /// Matches HTML CSS variables: --rel-ac, --roy-ac, etc.
  Color get accentColor {
    return switch (this) {
      POIType.religious => const Color(0xFF8B5CF6), // --rel-ac
      POIType.royal => const Color(0xFFF59E0B), // --roy-ac
      POIType.military => const Color(0xFFEF4444), // --mil-ac
      POIType.civic => const Color(0xFF3B82F6), // --civ-ac
      POIType.maritime => const Color(0xFF06B6D4), // --mar-ac
      POIType.infrastructure => const Color(0xFF94A3B8), // --inf-ac
      POIType.landscape => const Color(0xFF22C55E), // --lan-ac
      POIType.commerce => const Color(0xFFF97316), // --com-ac
    };
  }

  /// Display name in Portuguese.
  String get namePt {
    return switch (this) {
      POIType.religious => 'Religioso',
      POIType.royal => 'Real / Nobre',
      POIType.military => 'Militar',
      POIType.civic => 'Cívico',
      POIType.maritime => 'Marítimo',
      POIType.infrastructure => 'Infraestrutura',
      POIType.landscape => 'Paisagem',
      POIType.commerce => 'Comércio',
    };
  }

  /// Display name in English.
  String get nameEn {
    return switch (this) {
      POIType.religious => 'Religious',
      POIType.royal => 'Royal / Noble',
      POIType.military => 'Military',
      POIType.civic => 'Civic',
      POIType.maritime => 'Maritime',
      POIType.infrastructure => 'Infrastructure',
      POIType.landscape => 'Landscape',
      POIType.commerce => 'Commerce',
    };
  }

  /// Display name in Spanish.
  String get nameEs {
    return switch (this) {
      POIType.religious => 'Religioso',
      POIType.royal => 'Real / Noble',
      POIType.military => 'Militar',
      POIType.civic => 'Cívico',
      POIType.maritime => 'Marítimo',
      POIType.infrastructure => 'Infraestructura',
      POIType.landscape => 'Paisaje',
      POIType.commerce => 'Comercio',
    };
  }

  /// Icon key used by [ARPOIMarkerIcon] to select the correct Material icon.
  /// Matches keys defined in marker_icons.dart.
  String get iconKey {
    return switch (this) {
      POIType.religious => 'cross',
      POIType.royal => 'crown',
      POIType.military => 'shield',
      POIType.civic => 'columns',
      POIType.maritime => 'anchor',
      POIType.infrastructure => 'arch',
      POIType.landscape => 'hill',
      POIType.commerce => 'scales',
    };
  }

  /// Material icon data for this POI type.
  /// Used by [ARPOIMarkerIcon] and the legend type cells.
  IconData get iconData {
    return switch (this) {
      POIType.religious => Icons.church,
      POIType.royal => Icons.emoji_events,
      POIType.military => Icons.shield,
      POIType.civic => Icons.account_balance,
      POIType.maritime => Icons.anchor,
      POIType.infrastructure => Icons.architecture,
      POIType.landscape => Icons.park,
      POIType.commerce => Icons.storefront,
    };
  }

  /// Legend color — same as [accentColor]. Kept as a separate getter so call
  /// sites in the legend sheet remain readable.
  Color get legendColor => accentColor;

  /// Approximate POI count label for the legend sheet.
  String get poiCount {
    return switch (this) {
      POIType.religious => '~67 POI',
      POIType.royal => '~26 POI',
      POIType.military => '~14 POI',
      POIType.civic => '~28 POI',
      POIType.maritime => '~15 POI',
      POIType.infrastructure => '~18 POI',
      POIType.landscape => '~9 POI',
      POIType.commerce => '~9 POI',
    };
  }
}

// ── POIX extension ────────────────────────────────────────────────────────────

/// Convenience getters on POI — avoids duplicating category→type lookups.
extension POIX on POI {
  /// Resolve the raw [category] string to the typed [POIType] enum.
  /// Handles both legacy 5-value categories and new 8-value types.
  /// Falls back to [POIType.civic] for unknown strings.
  POIType get poiTypeEnum {
    return switch (category) {
      'religious' => POIType.religious,
      'royal' => POIType.royal,
      'military' => POIType.military,
      'civic' => POIType.civic,
      'maritime' => POIType.maritime,
      'infrastructure' => POIType.infrastructure,
      'landscape' => POIType.landscape,
      'commerce' => POIType.commerce,
      // Legacy category mappings for backward compatibility with old JSON
      'power' => POIType.royal,
      'civil' => POIType.civic,
      'residential' => POIType.civic,
      _ => POIType.civic,
    };
  }

  /// Destruction level clamped to 0–100 range for safety.
  int get clampedDestructionLevel => this.destructionLevel.clamp(0, 100);

  /// True when destructionLevel == 0 (fully intact).
  bool get isIntact => this.destructionLevel == 0;
}
