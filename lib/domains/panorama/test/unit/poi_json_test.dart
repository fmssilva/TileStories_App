// =============================================================================
// POI JSON DATA — UNIT TESTS (Layer 1)
// =============================================================================
//
// Validates structural integrity of assets/data/pois.json.
// Uses dart:io to read the file directly (allowed in unit tests).
// Uses POI.fromJson to verify the model contract is respected.
//
// Run with:
//   flutter test lib/domains/panorama/test/unit/poi_json_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/domains/panorama/models/poi.dart';

void main() {
  late List<POI> pois;
  late List<Map<String, dynamic>> rawList;

  setUpAll(() async {
    final file = File('assets/data/pois.json');
    final raw = jsonDecode(await file.readAsString()) as List<dynamic>;
    rawList = raw.cast<Map<String, dynamic>>();
    pois = rawList.map((j) => POI.fromJson(j)).toList();
  });

  // ---------------------------------------------------------------------------
  // 1. Count
  // ---------------------------------------------------------------------------
  test('1. JSON parses to exactly 41 POI objects', () {
    expect(pois.length, 41);
  });

  // ---------------------------------------------------------------------------
  // 2. Unique non-empty IDs
  // ---------------------------------------------------------------------------
  test('2. all 41 have unique non-empty id values', () {
    final ids = pois.map((p) => p.id).toList();
    expect(ids.every((id) => id.isNotEmpty), isTrue);
    expect(ids.toSet().length, 41, reason: 'All ids must be unique');
  });

  // ---------------------------------------------------------------------------
  // 3. Non-empty name.pt and name.en
  // ---------------------------------------------------------------------------
  test('3. all 41 have non-empty name.pt and name.en', () {
    for (final p in pois) {
      expect(
        p.name.pt.isNotEmpty,
        isTrue,
        reason: 'POI ${p.id} missing name.pt',
      );
      expect(
        p.name.en.isNotEmpty,
        isTrue,
        reason: 'POI ${p.id} missing name.en',
      );
    }
  });

  // ---------------------------------------------------------------------------
  // 4. Non-empty description.pt and description.en
  // ---------------------------------------------------------------------------
  test('4. all 41 have non-empty description.pt and description.en', () {
    for (final p in pois) {
      expect(
        p.description.pt.isNotEmpty,
        isTrue,
        reason: 'POI ${p.id} missing description.pt',
      );
      expect(
        p.description.en.isNotEmpty,
        isTrue,
        reason: 'POI ${p.id} missing description.en',
      );
    }
  });

  // ---------------------------------------------------------------------------
  // 5. x in [0.0, 1.0]
  // ---------------------------------------------------------------------------
  test('5. all x values are in [0.0, 1.0]', () {
    for (final p in pois) {
      expect(
        p.x,
        inInclusiveRange(0.0, 1.0),
        reason: 'POI ${p.id} x=${p.x} out of range',
      );
    }
  });

  // ---------------------------------------------------------------------------
  // 6. y in [0.0, 1.0]
  // ---------------------------------------------------------------------------
  test('6. all y values are in [0.0, 1.0]', () {
    for (final p in pois) {
      expect(
        p.y,
        inInclusiveRange(0.0, 1.0),
        reason: 'POI ${p.id} y=${p.y} out of range',
      );
    }
  });

  // ---------------------------------------------------------------------------
  // 7. Valid category values
  // ---------------------------------------------------------------------------
  test('7. all category values are valid', () {
    const valid = {
      // Current 8-type values
      'military', 'royal', 'religious', 'civic',
      'maritime', 'infrastructure', 'landscape', 'commerce',
      // Legacy values (still handled by POIX.poiTypeEnum mapping)
      'power', 'civil', 'residential',
    };
    for (final p in pois) {
      expect(
        valid,
        contains(p.category),
        reason: 'POI ${p.id} has invalid category: ${p.category}',
      );
    }
  });

  // ---------------------------------------------------------------------------
  // 8. Valid survivalStatus values
  // ---------------------------------------------------------------------------
  test('8. all survivalStatus values are valid', () {
    const valid = {'intact', 'damaged', 'destroyed'};
    for (final p in pois) {
      expect(
        valid,
        contains(p.survivalStatus),
        reason: 'POI ${p.id} has invalid survivalStatus: ${p.survivalStatus}',
      );
    }
  });

  // ---------------------------------------------------------------------------
  // 9. At least 1 POI for each survival status
  // ---------------------------------------------------------------------------
  test('9. at least 1 POI for each survival status', () {
    final statuses = pois.map((p) => p.survivalStatus).toSet();
    expect(
      statuses,
      containsAll(['intact', 'damaged', 'destroyed']),
      reason: 'Expected at least one POI per survival status',
    );
  });

  // ---------------------------------------------------------------------------
  // 10. Destroyed POIs have no currentPhotoUrl
  // ---------------------------------------------------------------------------
  test('10. no destroyed POI has a currentPhotoUrl', () {
    final destroyed = pois.where((p) => p.survivalStatus == 'destroyed');
    for (final p in destroyed) {
      expect(
        p.currentPhotoUrl,
        isNull,
        reason: 'Destroyed POI ${p.id} must not have currentPhotoUrl',
      );
    }
  });
}
