import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/poi.dart';

/// @index-repository panorama-pois
/// @layer domains/panorama
/// @description Repository for loading and filtering POIs from JSON assets
/// @caching In-memory cache (_cachedPOIs) - loads once, reuses multiple times
/// @methods loadPOIs(), getPOIById(), getPOIsByCategory(), getSurvivedPOIs(), getDestroyedPOIs(), searchPOIs(), clearCache()
/// @depends-on domains/panorama/models/poi
/// @data-source assets/data/pois.json
/// @domain-usage Used by panorama_providers to feed POI state to UI
///
/// Repository pattern: Separates data access from business logic
/// Loads POI data from JSON and provides filtering/search methods
class POIsRepository {
  // In-memory cache - loaded once, reused multiple times
  List<POI>? _cachedPOIs;

  /// Loads all POIs from JSON file (with caching)
  /// First call: reads from assets, subsequent calls: returns cached data
  Future<List<POI>> loadPOIs() async {
    debugPrint('[POI] loading...');

    // Return cached data if already loaded
    if (_cachedPOIs != null) {
      debugPrint('[POI] cached: ${_cachedPOIs!.length}');
      return _cachedPOIs!;
    }

    try {
      debugPrint('[POI] reading JSON...');

      // Load and parse JSON file
      final String jsonString = await rootBundle.loadString(
        'assets/data/pois.json',
      );
      final List<dynamic> jsonList = json.decode(jsonString);

      debugPrint('[POI] found ${jsonList.length} in JSON');

      // Convert JSON to POI objects using Freezed's fromJson
      _cachedPOIs = jsonList
          .map((json) => POI.fromJson(json as Map<String, dynamic>))
          .toList();

      debugPrint('[POI] loaded ${_cachedPOIs!.length}');

      // Log first POI to verify translation structure
      if (_cachedPOIs!.isNotEmpty) {
        final firstPOI = _cachedPOIs!.first;
        debugPrint(
          '[POI] first: id=${firstPOI.id} pt=${firstPOI.name.pt} en=${firstPOI.name.en}',
        );
      }

      return _cachedPOIs!;
    } catch (e, stackTrace) {
      debugPrint('[POI] ERROR loading: $e');
      debugPrint('[POI] stackTrace: $stackTrace');
      rethrow;
    }
  }

  /// Find POI by unique ID (e.g., "1", "2")
  /// Returns null if not found
  Future<POI?> getPOIById(String id) async {
    final pois = await loadPOIs();
    try {
      return pois.firstWhere((poi) => poi.id == id);
    } catch (e) {
      return null; // Not found
    }
  }

  /// Filter POIs by category: "power", "religious", "civil", "maritime"
  Future<List<POI>> getPOIsByCategory(String category) async {
    final pois = await loadPOIs();
    return pois.where((poi) => poi.category == category).toList();
  }

  /// Get only buildings that survived the 1755 earthquake
  Future<List<POI>> getSurvivedPOIs() async {
    final pois = await loadPOIs();
    return pois.where((poi) => poi.survived1755).toList();
  }

  /// Get only buildings destroyed in the 1755 earthquake
  Future<List<POI>> getDestroyedPOIs() async {
    final pois = await loadPOIs();
    return pois.where((poi) => !poi.survived1755).toList();
  }

  /// Search in names and descriptions (both PT and EN)
  /// Case-insensitive search
  Future<List<POI>> searchPOIs(String query) async {
    final pois = await loadPOIs();
    final lowerQuery = query.toLowerCase();

    return pois.where((poi) {
      // Search in both Portuguese and English name
      final nameMatch =
          poi.name.pt.toLowerCase().contains(lowerQuery) ||
          poi.name.en.toLowerCase().contains(lowerQuery);

      // Search in both Portuguese and English description
      final descMatch =
          poi.description.pt.toLowerCase().contains(lowerQuery) ||
          poi.description.en.toLowerCase().contains(lowerQuery);

      return nameMatch || descMatch;
    }).toList();
  }

  /// Clears cache - next loadPOIs() will re-read JSON
  /// Useful for testing or data refresh
  void clearCache() {
    _cachedPOIs = null;
  }
}
