import 'package:json_annotation/json_annotation.dart';

part 'space_model.g.dart';

@JsonSerializable()
class SpaceModel {
  @JsonKey(name: 'space_id')
  final int? spaceId;
  
  final String? title;
  final String? description;
  final String? location;
  
  @JsonKey(name: 'latitude')
  final double? lat;
  
  @JsonKey(name: 'longitude')
  final double? lng;
  
  @JsonKey(name: 'radius_meters')
  final int? radiusMeters;
  
  final int? capacity;
  
  @JsonKey(name: 'current_users_count')
  final int? currentUsersCount;
  
  final String? status;
  final String? banner;
  
  @JsonKey(name: 'space_type')
  final SpaceTypeModel? spaceType;
  
  @JsonKey(name: 'distance_km')
  final double? distanceKm;
  
  @JsonKey(name: 'is_user_inside')
  final bool? isUserInside;
  
  @JsonKey(name: 'can_enter')
  final bool? canEnter;
  
  @JsonKey(name: 'user_distance_meters')
  final int? userDistanceMeters;
  
  @JsonKey(name: 'start_time')
  final String? startTime;
  
  @JsonKey(name: 'end_time')
  final String? endTime;
  
  @JsonKey(name: 'dynamic_fields', fromJson: _dynamicFieldsFromJson, toJson: _dynamicFieldsToJson)
  final Map<String, dynamic>? dynamicFields;

  double? get radiusKm => radiusMeters != null ? radiusMeters! / 1000.0 : null;

  SpaceModel({
    this.spaceId,
    this.title,
    this.description,
    this.location,
    this.lat,
    this.lng,
    this.radiusMeters,
    this.capacity,
    this.currentUsersCount,
    this.status,
    this.banner,
    this.spaceType,
    this.distanceKm,
    this.isUserInside,
    this.canEnter,
    this.userDistanceMeters,
    this.startTime,
    this.endTime,
    this.dynamicFields,
  });

  factory SpaceModel.fromJson(Map<String, dynamic> json) =>
      _$SpaceModelFromJson(json);

  Map<String, dynamic> toJson() => _$SpaceModelToJson(this);

  static Map<String, dynamic>? _dynamicFieldsFromJson(dynamic json) {
    if (json == null) return null;
    if (json is Map<String, dynamic>) return json;
    if (json is List) {
      // Convert list to map with index keys, or return empty map
      if (json.isEmpty) return {};
      return {for (var i = 0; i < json.length; i++) 'field_$i': json[i]};
    }
    return null;
  }

  static Map<String, dynamic>? _dynamicFieldsToJson(Map<String, dynamic>? fields) {
    return fields;
  }
}

@JsonSerializable()
class SpaceTypeModel {
  final int? id;
  final String? name;
  final String? icon;
  final String? description;

  SpaceTypeModel({
    this.id,
    this.name,
    this.icon,
    this.description,
  });

  factory SpaceTypeModel.fromJson(Map<String, dynamic> json) =>
      _$SpaceTypeModelFromJson(json);

  Map<String, dynamic> toJson() => _$SpaceTypeModelToJson(this);
}

@JsonSerializable()
class SpaceResponse {
  @JsonKey(name: 'ResponseCode')
  final int? responseCode;
  
  @JsonKey(name: 'Result')
  final bool? result;
  
  @JsonKey(name: 'ResponseMsg')
  final String? responseMsg;
  
  @JsonKey(name: 'SpaceList')
  final List<SpaceModel>? spaceList;
  
  @JsonKey(name: 'SpaceDetails')
  final SpaceModel? spaceDetails;
  
  final int? total;

  SpaceResponse({
    this.responseCode,
    this.result,
    this.responseMsg,
    this.spaceList,
    this.spaceDetails,
    this.total,
  });

  factory SpaceResponse.fromJson(Map<String, dynamic> json) =>
      _$SpaceResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SpaceResponseToJson(this);
}
