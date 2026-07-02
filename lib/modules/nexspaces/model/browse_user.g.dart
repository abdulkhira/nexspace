// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'browse_user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BrowseUsersModel _$BrowseUsersModelFromJson(Map<String, dynamic> json) =>
    _BrowseUsersModel(
      responseCode: const _IntConverter().fromJson(json['ResponseCode']),
      result: json['Result'] as bool?,
      responseMsg: json['ResponseMsg'] as String?,
      userList:
          (json['UserList'] as List<dynamic>?)
              ?.map((e) => BrowseUser.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$BrowseUsersModelToJson(_BrowseUsersModel instance) =>
    <String, dynamic>{
      'ResponseCode': const _IntConverter().toJson(instance.responseCode),
      'Result': instance.result,
      'ResponseMsg': instance.responseMsg,
      'UserList': instance.userList,
    };

_BrowseUser _$BrowseUserFromJson(Map<String, dynamic> json) => _BrowseUser(
  profileId: const _IntConverter().fromJson(json['profile_id']),
  name: json['name'] as String?,
  profilePic: json['profile_pic'] as String?,
  industry: json['industry'] as String?,
  currentRole: json['current_role'] as String?,
  experienceYears: const _StringConverter().fromJson(json['experience_years']),
  distanceKm: const _DoubleConverter().fromJson(json['distance_km']),
  nexspaces: const _IntConverter().fromJson(json['nexspaces']),
  profileViews: const _IntConverter().fromJson(json['profile_views']),
  responseRate: const _IntConverter().fromJson(json['response_rate']),
  isPremium: const _IntConverter().fromJson(json['is_premium']),
  latitude: const _DoubleConverter().fromJson(json['latitude']),
  longitude: const _DoubleConverter().fromJson(json['longitude']),
  profileBio: json['profile_bio'] as String?,
  note: json['note'] as String?,
  connectionStatus: json['connection_status'] as String?,
  canChat: const _IntConverter().fromJson(json['can_chat']),
);

Map<String, dynamic> _$BrowseUserToJson(
  _BrowseUser instance,
) => <String, dynamic>{
  'profile_id': const _IntConverter().toJson(instance.profileId),
  'name': instance.name,
  'profile_pic': instance.profilePic,
  'industry': instance.industry,
  'current_role': instance.currentRole,
  'experience_years': const _StringConverter().toJson(instance.experienceYears),
  'distance_km': const _DoubleConverter().toJson(instance.distanceKm),
  'nexspaces': const _IntConverter().toJson(instance.nexspaces),
  'profile_views': const _IntConverter().toJson(instance.profileViews),
  'response_rate': const _IntConverter().toJson(instance.responseRate),
  'is_premium': const _IntConverter().toJson(instance.isPremium),
  'latitude': const _DoubleConverter().toJson(instance.latitude),
  'longitude': const _DoubleConverter().toJson(instance.longitude),
  'profile_bio': instance.profileBio,
  'note': instance.note,
  'connection_status': instance.connectionStatus,
  'can_chat': const _IntConverter().toJson(instance.canChat),
};
