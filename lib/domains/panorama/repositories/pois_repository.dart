import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/poi.dart';

/// @index-repository panorama-pois
/// @layer domains/panorama
/// @description Repository for loading and filtering POIs from JSON assets
/// @caching In-memory cache (_cachedPOIs) - loads once, reuses multiple times
/// @methods loadPOIs(), getPOIById(), getPOIsByCategory(), getPOIsByStatus(), searchPOIs(), clearCache()
/// @depends-on domains/panorama/models/poi
/// @data-source assets/data/pois.json
/// @domain-usage Used by panorama_providers to feed POI state to UI
///
/// Repository pattern: separates data access from business logic.
/// Loads POI data from JSON and provides filtering/search methods.
class POIsRepository {
  // In-memory cache — loaded once, reused multiple times.
  List<POI>? _cachedPOIs;

  /// Loads all POIs from JSON file (with caching).
  /// First call: reads from assets; subsequent calls: returns cached data.
  Future<List<POI>> loadPOIs() async {
    if (kDebugMode) debugPrint('[POI] loading...');

    if (_cachedPOIs != null) {
      if (kDebugMode) debugPrint('[POI] cached: ${_cachedPOIs!.length}');
      return _cachedPOIs!;
    }

    try {
      if (kDebugMode) debugPrint('[POI] reading JSON...');
      final String jsonString = await rootBundle.loadString(
        'assets/data/pois.json',
      );
      final List<dynamic> jsonList = json.decode(jsonString);

      if (kDebugMode) debugPrint('[POI] found ${jsonList.length} in JSON');

      _cachedPOIs = jsonList
          .map((j) => POI.fromJson(j as Map<String, dynamic>))
          .toList();

      if (kDebugMode) debugPrint('[POI] loaded ${_cachedPOIs!.length}');
      if (kDebugMode && _cachedPOIs!.isNotEmpty) {
        final first = _cachedPOIs!.first;
        debugPrint('[POI] first: id=${first.id} pt=${first.name.pt}');
      }

      return _cachedPOIs!;
    } catch (e, st) {
      if (kDebugMode) debugPrint('[POI] ERROR loading: $e');
      if (kDebugMode) debugPrint('[POI] stackTrace: $st');
      rethrow;
    }
  }

  /// Find POI by unique ID. Returns null if not found.
  Future<POI?> getPOIById(String id) async {
    final pois = await loadPOIs();
    try {
      return pois.firstWhere((poi) => poi.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Filter POIs by category string: "power", "religious", "civil", "maritime", "residential".
  Future<List<POI>> getPOIsByCategory(String category) async {
    final pois = await loadPOIs();
    return pois.where((poi) => poi.category == category).toList();
  }

  /// Filter POIs by 3-state earthquake survival status.
  /// [status]: "intact" | "damaged" | "destroyed"
  Future<List<POI>> getPOIsByStatus(String status) async {
    final pois = await loadPOIs();
    return pois.where((poi) => poi.survivalStatus == status).toList();
  }

  /// Search in names and descriptions (PT and EN). Case-insensitive.
  Future<List<POI>> searchPOIs(String query) async {
    final pois = await loadPOIs();
    final q = query.toLowerCase();
    return pois.where((poi) {
      final nameMatch =
          poi.name.pt.toLowerCase().contains(q) ||
          poi.name.en.toLowerCase().contains(q) ||
          (poi.name.es?.toLowerCase().contains(q) ?? false);
      final descMatch =
          poi.description.pt.toLowerCase().contains(q) ||
          poi.description.en.toLowerCase().contains(q) ||
          (poi.description.es?.toLowerCase().contains(q) ?? false);
      return nameMatch || descMatch;
    }).toList();
  }

  /// Clears cache — next [loadPOIs] will re-read the JSON asset.
  void clearCache() => _cachedPOIs = null;
}
