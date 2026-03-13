// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'poi.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_POI _$POIFromJson(Map<String, dynamic> json) => _POI(
  id: json['id'] as String,
  name: TranslatableString.fromJson(json['name'] as Map<String, dynamic>),
  category: json['category'] as String,
  x: (json['x'] as num).toDouble(),
  y: (json['y'] as num).toDouble(),
  description: TranslatableString.fromJson(
    json['description'] as Map<String, dynamic>,
  ),
  survivalStatus: json['survivalStatus'] as String,
  destructionLevel: (json['destructionLevel'] as num?)?.toInt() ?? 0,
  currentPhotoUrl: json['currentPhotoUrl'] as String?,
  priority: (json['priority'] as num?)?.toInt() ?? 5,
);

Map<String, dynamic> _$POIToJson(_POI instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'category': instance.category,
  'x': instance.x,
  'y': instance.y,
  'description': instance.description,
  'survivalStatus': instance.survivalStatus,
  'destructionLevel': instance.destructionLevel,
  'currentPhotoUrl': instance.currentPhotoUrl,
  'priority': instance.priority,
};
