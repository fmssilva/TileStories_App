import 'dart:convert';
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
    final String jsonString =
        await rootBundle.loadString('assets/data/pois.json');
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

  // Filtrar por categoria
  Future<List<POI>> getPOIsByCategory(String category) async {
    final pois = await loadPOIs();
    return pois.where((poi) => poi.category == category).toList();
  }

  // Filtrar por sobreviventes ao terramoto
  Future<List<POI>> getSurvivedPOIs() async {
    final pois = await loadPOIs();
    return pois.where((poi) => poi.survived1755).toList();
  }

  Future<List<POI>> getDestroyedPOIs() async {
    final pois = await loadPOIs();
    return pois.where((poi) => !poi.survived1755).toList();
  }

  // Buscar POIs por texto
  Future<List<POI>> searchPOIs(String query) async {
    final pois = await loadPOIs();
    final lowerQuery = query.toLowerCase();

    return pois.where((poi) {
      return poi.name.toLowerCase().contains(lowerQuery) ||
          poi.nameEn.toLowerCase().contains(lowerQuery) ||
          poi.description.toLowerCase().contains(lowerQuery) ||
          poi.descriptionEn.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  // Limpar cache (útil para reload)
  void clearCache() {
    _cachedPOIs = null;
  }
}
