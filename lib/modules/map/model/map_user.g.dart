// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'map_user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MapResponse _$MapResponseFromJson(Map<String, dynamic> json) => _MapResponse(
  responseCode: json['ResponseCode'] as String?,
  result: json['Result'] as String?,
  responseMsg: json['ResponseMsg'] as String?,
  profilelist:
      (json['profilelist'] as List<dynamic>?)
          ?.map((e) => MapUser.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$MapResponseToJson(_MapResponse instance) =>
    <String, dynamic>{
      'ResponseCode': instance.responseCode,
      'Result': instance.result,
      'ResponseMsg': instance.responseMsg,
      'profilelist': instance.profilelist,
    };

_MapUser _$MapUserFromJson(Map<String, dynamic> json) => _MapUser(
  profileId: json['profile_id'] as String?,
  profileName: json['profile_name'] as String?,
  profileBio: json['profile_bio'] as String?,
  profileAge: const _IntConverter().fromJson(json['profile_age']),
  profileLat: json['profile_lat'] as String?,
  profileLongs: json['profile_longs'] as String?,
  profileDistance: json['profile_distance'] as String?,
  profileImages:
      (json['profile_images'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  matchRatio: json['match_ratio'] as num?,
);

Map<String, dynamic> _$MapUserToJson(_MapUser instance) => <String, dynamic>{
  'profile_id': instance.profileId,
  'profile_name': instance.profileName,
  'profile_bio': instance.profileBio,
  'profile_age': const _IntConverter().toJson(instance.profileAge),
  'profile_lat': instance.profileLat,
  'profile_longs': instance.profileLongs,
  'profile_distance': instance.profileDistance,
  'profile_images': instance.profileImages,
  'match_ratio': instance.matchRatio,
};
