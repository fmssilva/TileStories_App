// =============================================================================
// POI MODEL — UNIT TESTS
// =============================================================================
//
// Pure unit tests for [POI], [POIX], [POIType], [POITypeX],
// and [kDestructionColors].
// No widgets, no Flutter framework — runs in milliseconds.
//
// Coverage:
//   • POI.fromJson — creates model with correct field values
//   • POI equality — freezed structural equality
//   • POITypeX.accentColor — all 8 vivid T01 values (exact Color)
//   • POITypeX.markerBackground — all 8 deep dark values (exact Color)
//   • POITypeX.iconColor — always parchment 0xEBF0E6CC
//   • POITypeX.iconKey — correct icon string per type
//   • POITypeX.namePt — Portuguese display name
//   • POITypeX.nameEn — English display name
//   • kDestructionColors — 6 stops, correct first/last, all distinct
//   • POIX.poiTypeEnum — legacy + new string → POIType mapping
//
// Run with:
//   flutter test lib/domains/panorama/test/models/poi_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages
// ignore_for_file: no_leading_underscores_for_local_identifiers

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/domains/panorama/models/poi.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';

void main() {
  // ---------------------------------------------------------------------------
  // Test fixtures
  // ---------------------------------------------------------------------------
  const castleName = TranslatableString(
    pt: 'Castelo de São Jorge',
    en: "St. George's Castle",
  );
  const castleDesc = TranslatableString(
    pt: 'Antiga fortaleza moura no topo da colina.',
    en: 'Ancient Moorish fortress on the hilltop.',
  );

  final castleJson = {
    'id': '1',
    'name': {'pt': 'Castelo de São Jorge', 'en': "St. George's Castle"},
    'category': 'power',
    'x': 0.72,
    'y': 0.35,
    'description': {
      'pt': 'Antiga fortaleza moura no topo da colina.',
      'en': 'Ancient Moorish fortress on the hilltop.',
    },
    'survivalStatus': 'intact',
  };

  // ---------------------------------------------------------------------------
  // POI.fromJson
  // ---------------------------------------------------------------------------
  group('POI.fromJson', () {
    late POI poi;

    setUp(() {
      poi = POI.fromJson(castleJson);
    });

    test('parses id correctly', () {
      expect(poi.id, '1');
    });

    test('parses name.pt correctly', () {
      expect(poi.name.pt, 'Castelo de São Jorge');
    });

    test('parses name.en correctly', () {
      expect(poi.name.en, "St. George's Castle");
    });

    test('parses category correctly', () {
      expect(poi.category, 'power');
    });

    test('parses x coordinate correctly', () {
      expect(poi.x, 0.72);
    });

    test('parses y coordinate correctly', () {
      expect(poi.y, 0.35);
    });

    test('parses description.pt correctly', () {
      expect(poi.description.pt, 'Antiga fortaleza moura no topo da colina.');
    });

    test('parses survivalStatus correctly', () {
      expect(poi.survivalStatus, 'intact');
    });

    test('parses survivalStatus = damaged correctly', () {
      final json = Map<String, dynamic>.from(castleJson)
        ..['survivalStatus'] = 'damaged';
      expect(POI.fromJson(json).survivalStatus, 'damaged');
    });

    test('parses survivalStatus = destroyed correctly', () {
      final json = Map<String, dynamic>.from(castleJson)
        ..['survivalStatus'] = 'destroyed';
      expect(POI.fromJson(json).survivalStatus, 'destroyed');
    });
  });

  // ---------------------------------------------------------------------------
  // POI equality (freezed structural equality)
  // ---------------------------------------------------------------------------
  group('POI equality', () {
    test('two identical POIs are equal', () {
      const a = POI(
        id: '1',
        name: castleName,
        category: 'power',
        x: 0.72,
        y: 0.35,
        description: castleDesc,
        survivalStatus: 'intact',
      );
      const b = POI(
        id: '1',
        name: castleName,
        category: 'power',
        x: 0.72,
        y: 0.35,
        description: castleDesc,
        survivalStatus: 'intact',
      );
      expect(a, equals(b));
    });

    test('POIs with different ids are not equal', () {
      const a = POI(
        id: '1',
        name: castleName,
        category: 'power',
        x: 0.72,
        y: 0.35,
        description: castleDesc,
        survivalStatus: 'intact',
      );
      const b = POI(
        id: '2',
        name: castleName,
        category: 'power',
        x: 0.72,
        y: 0.35,
        description: castleDesc,
        survivalStatus: 'intact',
      );
      expect(a, isNot(equals(b)));
    });
  });

  // ---------------------------------------------------------------------------
  // POIX.poiTypeEnum — string → POIType mapping
  // ---------------------------------------------------------------------------
  POI _makePOI(String category) => POI(
    id: '1',
    name: castleName,
    category: category,
    x: 0.5,
    y: 0.5,
    description: castleDesc,
    survivalStatus: 'intact',
  );

  // ---------------------------------------------------------------------------
  // POITypeX.accentColor — vivid T01 values (single source of truth)
  // ---------------------------------------------------------------------------
  group('POITypeX.accentColor', () {
    test('religious → violet-500 0xFF8B5CF6', () {
      expect(POIType.religious.accentColor, const Color(0xFF8B5CF6));
    });
    test('royal → amber-400 0xFFF59E0B', () {
      expect(POIType.royal.accentColor, const Color(0xFFF59E0B));
    });
    test('military → red-500 0xFFEF4444', () {
      expect(POIType.military.accentColor, const Color(0xFFEF4444));
    });
    test('civic → blue-500 0xFF3B82F6', () {
      expect(POIType.civic.accentColor, const Color(0xFF3B82F6));
    });
    test('maritime → cyan-500 0xFF06B6D4', () {
      expect(POIType.maritime.accentColor, const Color(0xFF06B6D4));
    });
    test('infrastructure → slate-400 0xFF94A3B8', () {
      expect(POIType.infrastructure.accentColor, const Color(0xFF94A3B8));
    });
    test('landscape → green-500 0xFF22C55E', () {
      expect(POIType.landscape.accentColor, const Color(0xFF22C55E));
    });
    test('commerce → orange-500 0xFFF97316', () {
      expect(POIType.commerce.accentColor, const Color(0xFFF97316));
    });
    test('all 8 types have distinct accentColors', () {
      final colors = POIType.values.map((t) => t.accentColor).toSet();
      expect(colors.length, 8, reason: 'Each type must have a unique accent');
    });
    test('legendColor == accentColor (same single source)', () {
      for (final type in POIType.values) {
        expect(type.legendColor, type.accentColor);
      }
    });
  });

  // ---------------------------------------------------------------------------
  // POITypeX.markerBackground — deep dark fill values
  // ---------------------------------------------------------------------------
  group('POITypeX.markerBackground', () {
    test('religious → deep violet 0xFF2E1065', () {
      expect(POIType.religious.markerBackground, const Color(0xFF2E1065));
    });
    test('royal → deep amber 0xFF451A03', () {
      expect(POIType.royal.markerBackground, const Color(0xFF451A03));
    });
    test('military → deep crimson 0xFF450A0A', () {
      expect(POIType.military.markerBackground, const Color(0xFF450A0A));
    });
    test('civic → deep cobalt 0xFF172554', () {
      expect(POIType.civic.markerBackground, const Color(0xFF172554));
    });
    test('maritime → deep teal 0xFF083344', () {
      expect(POIType.maritime.markerBackground, const Color(0xFF083344));
    });
    test('infrastructure → deep slate 0xFF0F172A', () {
      expect(POIType.infrastructure.markerBackground, const Color(0xFF0F172A));
    });
    test('landscape → deep forest 0xFF052E16', () {
      expect(POIType.landscape.markerBackground, const Color(0xFF052E16));
    });
    test('commerce → deep orange 0xFF431407', () {
      expect(POIType.commerce.markerBackground, const Color(0xFF431407));
    });
    test('all 8 types have distinct markerBackgrounds', () {
      final colors = POIType.values.map((t) => t.markerBackground).toSet();
      expect(colors.length, 8, reason: 'Each type must have a unique bg');
    });
  });

  // ---------------------------------------------------------------------------
  // POITypeX.iconColor — always parchment (single value, all types)
  // ---------------------------------------------------------------------------
  group('POITypeX.iconColor', () {
    test('all 8 types return parchment 0xEBF0E6CC', () {
      for (final type in POIType.values) {
        expect(
          type.iconColor,
          const Color(0xEBF0E6CC),
          reason: '${type.name} iconColor should be parchment',
        );
      }
    });
  });

  // ---------------------------------------------------------------------------
  // POITypeX.iconKey — correct icon string per type
  // ---------------------------------------------------------------------------
  group('POITypeX.iconKey', () {
    test('religious → "cross"', () {
      expect(POIType.religious.iconKey, 'cross');
    });
    test('royal → "crown"', () {
      expect(POIType.royal.iconKey, 'crown');
    });
    test('military → "shield"', () {
      expect(POIType.military.iconKey, 'shield');
    });
    test('civic → "columns"', () {
      expect(POIType.civic.iconKey, 'columns');
    });
    test('maritime → "anchor"', () {
      expect(POIType.maritime.iconKey, 'anchor');
    });
    test('infrastructure → "arch"', () {
      expect(POIType.infrastructure.iconKey, 'arch');
    });
    test('landscape → "hill"', () {
      expect(POIType.landscape.iconKey, 'hill');
    });
    test('commerce → "scales"', () {
      expect(POIType.commerce.iconKey, 'scales');
    });
    test('all 8 types have non-empty iconKeys', () {
      for (final type in POIType.values) {
        expect(type.iconKey, isNotEmpty);
      }
    });
    test('all 8 iconKeys are distinct', () {
      final keys = POIType.values.map((t) => t.iconKey).toSet();
      expect(keys.length, 8);
    });
  });

  // ---------------------------------------------------------------------------
  // POITypeX.namePt / nameEn — display names
  // ---------------------------------------------------------------------------
  group('POITypeX.namePt', () {
    test('religious → "Religioso"', () {
      expect(POIType.religious.namePt, 'Religioso');
    });
    test('royal → "Real / Nobre"', () {
      expect(POIType.royal.namePt, 'Real / Nobre');
    });
    test('military → "Militar"', () {
      expect(POIType.military.namePt, 'Militar');
    });
    test('civic → "Cívico"', () {
      expect(POIType.civic.namePt, 'Cívico');
    });
    test('maritime → "Marítimo"', () {
      expect(POIType.maritime.namePt, 'Marítimo');
    });
    test('infrastructure → "Infraestrutura"', () {
      expect(POIType.infrastructure.namePt, 'Infraestrutura');
    });
    test('landscape → "Paisagem"', () {
      expect(POIType.landscape.namePt, 'Paisagem');
    });
    test('commerce → "Comércio"', () {
      expect(POIType.commerce.namePt, 'Comércio');
    });
  });

  group('POITypeX.nameEn', () {
    test('religious → "Religious"', () {
      expect(POIType.religious.nameEn, 'Religious');
    });
    test('royal → "Royal / Noble"', () {
      expect(POIType.royal.nameEn, 'Royal / Noble');
    });
    test('military → "Military"', () {
      expect(POIType.military.nameEn, 'Military');
    });
    test('civic → "Civic"', () {
      expect(POIType.civic.nameEn, 'Civic');
    });
    test('maritime → "Maritime"', () {
      expect(POIType.maritime.nameEn, 'Maritime');
    });
    test('infrastructure → "Infrastructure"', () {
      expect(POIType.infrastructure.nameEn, 'Infrastructure');
    });
    test('landscape → "Landscape"', () {
      expect(POIType.landscape.nameEn, 'Landscape');
    });
    test('commerce → "Commerce"', () {
      expect(POIType.commerce.nameEn, 'Commerce');
    });
  });

  // ---------------------------------------------------------------------------
  // kDestructionColors — 6 stops, intact→vanished
  // ---------------------------------------------------------------------------
  group('kDestructionColors', () {
    test('has exactly 6 stops', () {
      expect(kDestructionColors.length, 6);
    });
    test('first stop is intact green 0xFF22C55E', () {
      expect(kDestructionColors.first, const Color(0xFF22C55E));
    });
    test('second stop is lime 0xFF84CC16', () {
      expect(kDestructionColors[1], const Color(0xFF84CC16));
    });
    test('third stop is yellow 0xFFEAB308', () {
      expect(kDestructionColors[2], const Color(0xFFEAB308));
    });
    test('fourth stop is orange 0xFFF97316', () {
      expect(kDestructionColors[3], const Color(0xFFF97316));
    });
    test('fifth stop is red 0xFFEF4444', () {
      expect(kDestructionColors[4], const Color(0xFFEF4444));
    });
    test('last stop is vanished dark red 0xFF991B1B', () {
      expect(kDestructionColors.last, const Color(0xFF991B1B));
    });
    test('all 6 values are distinct', () {
      expect(
        kDestructionColors.toSet().length,
        6,
        reason: 'Each destruction stop must be a unique color',
      );
    });
    test('first (intact) is not same as last (vanished)', () {
      expect(kDestructionColors.first, isNot(kDestructionColors.last));
    });
  });

  // ---------------------------------------------------------------------------
  // POIX.poiTypeEnum — legacy + new string → POIType mapping
  // ---------------------------------------------------------------------------
  group('POIX.poiTypeEnum', () {
    // New 8-value categories
    test('"religious" → POIType.religious', () {
      expect(_makePOI('religious').poiTypeEnum, POIType.religious);
    });
    test('"royal" → POIType.royal', () {
      expect(_makePOI('royal').poiTypeEnum, POIType.royal);
    });
    test('"military" → POIType.military', () {
      expect(_makePOI('military').poiTypeEnum, POIType.military);
    });
    test('"civic" → POIType.civic', () {
      expect(_makePOI('civic').poiTypeEnum, POIType.civic);
    });
    test('"maritime" → POIType.maritime', () {
      expect(_makePOI('maritime').poiTypeEnum, POIType.maritime);
    });
    test('"infrastructure" → POIType.infrastructure', () {
      expect(_makePOI('infrastructure').poiTypeEnum, POIType.infrastructure);
    });
    test('"landscape" → POIType.landscape', () {
      expect(_makePOI('landscape').poiTypeEnum, POIType.landscape);
    });
    test('"commerce" → POIType.commerce', () {
      expect(_makePOI('commerce').poiTypeEnum, POIType.commerce);
    });
    // Legacy category backward-compat
    test('"power" (legacy) → POIType.royal', () {
      expect(_makePOI('power').poiTypeEnum, POIType.royal);
    });
    test('"civil" (legacy) → POIType.civic', () {
      expect(_makePOI('civil').poiTypeEnum, POIType.civic);
    });
    test('"residential" (legacy) → POIType.civic', () {
      expect(_makePOI('residential').poiTypeEnum, POIType.civic);
    });
    test('unknown string falls back to POIType.civic', () {
      expect(_makePOI('unknown_xyz').poiTypeEnum, POIType.civic);
    });
    test('empty string falls back to POIType.civic', () {
      expect(_makePOI('').poiTypeEnum, POIType.civic);
    });
  });
}
