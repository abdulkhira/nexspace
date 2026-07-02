// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'space_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SpaceModel _$SpaceModelFromJson(Map<String, dynamic> json) => SpaceModel(
  spaceId: (json['space_id'] as num?)?.toInt(),
  title: json['title'] as String?,
  description: json['description'] as String?,
  location: json['location'] as String?,
  lat: (json['latitude'] as num?)?.toDouble(),
  lng: (json['longitude'] as num?)?.toDouble(),
  radiusMeters: (json['radius_meters'] as num?)?.toInt(),
  capacity: (json['capacity'] as num?)?.toInt(),
  currentUsersCount: (json['current_users_count'] as num?)?.toInt(),
  status: json['status'] as String?,
  banner: json['banner'] as String?,
  spaceType: json['space_type'] == null
      ? null
      : SpaceTypeModel.fromJson(json['space_type'] as Map<String, dynamic>),
  distanceKm: (json['distance_km'] as num?)?.toDouble(),
  isUserInside: json['is_user_inside'] as bool?,
  canEnter: json['can_enter'] as bool?,
  userDistanceMeters: (json['user_distance_meters'] as num?)?.toInt(),
  startTime: json['start_time'] as String?,
  endTime: json['end_time'] as String?,
  dynamicFields: SpaceModel._dynamicFieldsFromJson(json['dynamic_fields']),
);

Map<String, dynamic> _$SpaceModelToJson(SpaceModel instance) =>
    <String, dynamic>{
      'space_id': instance.spaceId,
      'title': instance.title,
      'description': instance.description,
      'location': instance.location,
      'latitude': instance.lat,
      'longitude': instance.lng,
      'radius_meters': instance.radiusMeters,
      'capacity': instance.capacity,
      'current_users_count': instance.currentUsersCount,
      'status': instance.status,
      'banner': instance.banner,
      'space_type': instance.spaceType,
      'distance_km': instance.distanceKm,
      'is_user_inside': instance.isUserInside,
      'can_enter': instance.canEnter,
      'user_distance_meters': instance.userDistanceMeters,
      'start_time': instance.startTime,
      'end_time': instance.endTime,
      'dynamic_fields': SpaceModel._dynamicFieldsToJson(instance.dynamicFields),
    };

SpaceTypeModel _$SpaceTypeModelFromJson(Map<String, dynamic> json) =>
    SpaceTypeModel(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      icon: json['icon'] as String?,
      description: json['description'] as String?,
    );

Map<String, dynamic> _$SpaceTypeModelToJson(SpaceTypeModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'icon': instance.icon,
      'description': instance.description,
    };

SpaceResponse _$SpaceResponseFromJson(Map<String, dynamic> json) =>
    SpaceResponse(
      responseCode: (json['ResponseCode'] as num?)?.toInt(),
      result: json['Result'] as bool?,
      responseMsg: json['ResponseMsg'] as String?,
      spaceList: (json['SpaceList'] as List<dynamic>?)
          ?.map((e) => SpaceModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      spaceDetails: json['SpaceDetails'] == null
          ? null
          : SpaceModel.fromJson(json['SpaceDetails'] as Map<String, dynamic>),
      total: (json['total'] as num?)?.toInt(),
    );

Map<String, dynamic> _$SpaceResponseToJson(SpaceResponse instance) =>
    <String, dynamic>{
      'ResponseCode': instance.responseCode,
      'Result': instance.result,
      'ResponseMsg': instance.responseMsg,
      'SpaceList': instance.spaceList,
      'SpaceDetails': instance.spaceDetails,
      'total': instance.total,
    };
