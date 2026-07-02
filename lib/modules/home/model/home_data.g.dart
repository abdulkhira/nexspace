// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_HomeData _$HomeDataFromJson(Map<String, dynamic> json) => _HomeData(
  responseCode: const _IntConverter().fromJson(json['ResponseCode']),
  result: json['Result'] as bool?,
  responseMsg: json['ResponseMsg'] as String?,
  profilelist:
      (json['profilelist'] as List<dynamic>?)
          ?.map((e) => UserProfileData.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  currency: json['currency'] as String?,
  totalliked:
      (json['totalliked'] as List<dynamic>?)
          ?.map((e) => UserProfileData.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  directChat: json['direct_chat'] as String?,
  likeMenu: json['Like_menu'] as String?,
  audioVideo: json['audio_video'] as String?,
  filterInclude: json['filter_include'] as String?,
  chat: json['chat'] as String?,
  planName: json['plan_name'] as String?,
  planId: const _IntConverter().fromJson(json['plan_id']),
  planDescription: json['plan_description'] as String?,
  isSubscribe: const _IntConverter().fromJson(json['is_subscribe']),
  plandata:
      (json['plandata'] as List<dynamic>?)
          ?.map((e) => PlanData.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  isVerify: const _IntConverter().fromJson(json['is_verify']),
  coin: const _IntConverter().fromJson(json['coin']),
  currentPage: (json['current_page'] as num?)?.toInt() ?? 1,
  hasMore: json['has_more'] as bool? ?? false,
);

Map<String, dynamic> _$HomeDataToJson(_HomeData instance) => <String, dynamic>{
  'ResponseCode': const _IntConverter().toJson(instance.responseCode),
  'Result': instance.result,
  'ResponseMsg': instance.responseMsg,
  'profilelist': instance.profilelist,
  'currency': instance.currency,
  'totalliked': instance.totalliked,
  'direct_chat': instance.directChat,
  'Like_menu': instance.likeMenu,
  'audio_video': instance.audioVideo,
  'filter_include': instance.filterInclude,
  'chat': instance.chat,
  'plan_name': instance.planName,
  'plan_id': const _IntConverter().toJson(instance.planId),
  'plan_description': instance.planDescription,
  'is_subscribe': const _IntConverter().toJson(instance.isSubscribe),
  'plandata': instance.plandata,
  'is_verify': const _IntConverter().toJson(instance.isVerify),
  'coin': const _IntConverter().toJson(instance.coin),
  'current_page': instance.currentPage,
  'has_more': instance.hasMore,
};

_UserProfileData _$UserProfileDataFromJson(Map<String, dynamic> json) =>
    _UserProfileData(
      profileId: const _IntConverter().fromJson(json['profile_id']),
      profileName: json['profile_name'] as String?,
      isSubscribe: const _IntConverter().fromJson(json['is_subscribe']),
      currentRole: json['current_role'] as String?,
      profileBio: json['profile_bio'] as String?,
      isVerify: const _IntConverter().fromJson(json['is_verify']),
      profileAge: json['profile_age'] as String?,
      profileDistance: json['profile_distance'] as String?,
      profileImages: const _NullableJsonListConverter().fromJson(
        json['profile_images'],
      ),
      profileInterests: const _NullableJsonListConverter().fromJson(
        json['profileInterests'],
      ),
      lookingFor: const _NullableJsonListConverter().fromJson(
        json['looking_for'],
      ),
      profileOccupation: json['profileOccupation'] as String?,
      profileCompany: json['profileCompany'] as String?,
      profileConnections: const _IntConverter().fromJson(
        json['profileConnections'],
      ),
      matchRatio: const _IntConverter().fromJson(json['match_ratio']),
      profileIndustry: json['profileIndustry'] as String?,
      profileSkills: const _NullableJsonListConverter().fromJson(
        json['profileSkills'],
      ),
      profileLanguages: const _NullableJsonListConverter().fromJson(
        json['profileLanguages'],
      ),
      profileExperience: json['profileExperience'] as String?,
      instagramUrl: json['instagram_url'] as String?,
      linkedinUrl: json['linkedin_url'] as String?,
    );

Map<String, dynamic> _$UserProfileDataToJson(
  _UserProfileData instance,
) => <String, dynamic>{
  'profile_id': const _IntConverter().toJson(instance.profileId),
  'profile_name': instance.profileName,
  'is_subscribe': const _IntConverter().toJson(instance.isSubscribe),
  'current_role': instance.currentRole,
  'profile_bio': instance.profileBio,
  'is_verify': const _IntConverter().toJson(instance.isVerify),
  'profile_age': instance.profileAge,
  'profile_distance': instance.profileDistance,
  'profile_images': const _NullableJsonListConverter().toJson(
    instance.profileImages,
  ),
  'profileInterests': const _NullableJsonListConverter().toJson(
    instance.profileInterests,
  ),
  'looking_for': const _NullableJsonListConverter().toJson(instance.lookingFor),
  'profileOccupation': instance.profileOccupation,
  'profileCompany': instance.profileCompany,
  'profileConnections': const _IntConverter().toJson(
    instance.profileConnections,
  ),
  'match_ratio': const _IntConverter().toJson(instance.matchRatio),
  'profileIndustry': instance.profileIndustry,
  'profileSkills': const _NullableJsonListConverter().toJson(
    instance.profileSkills,
  ),
  'profileLanguages': const _NullableJsonListConverter().toJson(
    instance.profileLanguages,
  ),
  'profileExperience': instance.profileExperience,
  'instagram_url': instance.instagramUrl,
  'linkedin_url': instance.linkedinUrl,
};

_PlanData _$PlanDataFromJson(Map<String, dynamic> json) => _PlanData(
  planTitle: json['plan_title'] as String?,
  planStartDate: json['plan_start_date'] as String?,
  planEndDate: json['plan_end_date'] as String?,
  transId: json['trans_id'] as String?,
  pName: json['p_name'] as String?,
  amount: json['amount'] as String?,
  planDescription: json['plan_description'] as String?,
);

Map<String, dynamic> _$PlanDataToJson(_PlanData instance) => <String, dynamic>{
  'plan_title': instance.planTitle,
  'plan_start_date': instance.planStartDate,
  'plan_end_date': instance.planEndDate,
  'trans_id': instance.transId,
  'p_name': instance.pName,
  'amount': instance.amount,
  'plan_description': instance.planDescription,
};
