import 'package:freezed_annotation/freezed_annotation.dart';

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

// Categorias como enum
enum POICategory {
  @JsonValue('power')
  power,
  @JsonValue('religious')
  religious,
  @JsonValue('civil')
  civil,
  @JsonValue('maritime')
  maritime,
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
