// ignore_for_file: invalid_annotation_target

import 'dart:convert';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'home_data.freezed.dart';
part 'home_data.g.dart';

// ─── Converters ──────────────────────────────────────────────────────────────

class _IntConverter implements JsonConverter<int?, dynamic> {
  const _IntConverter();
  @override
  int? fromJson(dynamic v) => v == null ? null : int.tryParse(v.toString());
  @override
  dynamic toJson(int? v) => v;
}

class _NullableJsonListConverter implements JsonConverter<List<String>?, dynamic> {
  const _NullableJsonListConverter();
  @override
  List<String>? fromJson(dynamic v) {
    if (v == null) return null;
    if (v is List) return List<String>.from(v);
    if (v is String && v.isNotEmpty) {
      try {
        final d = jsonDecode(v);
        if (d is List) return List<String>.from(d);
      } catch (_) {}
      return v.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    }
    return null;
  }

  @override
  dynamic toJson(List<String>? v) => v;
}

// ─── HomeData ─────────────────────────────────────────────────────────────────

@freezed
class HomeData with _$HomeData {
  const factory HomeData({
    @JsonKey(name: 'ResponseCode') @_IntConverter() int? responseCode,
    @JsonKey(name: 'Result') bool? result,
    @JsonKey(name: 'ResponseMsg') String? responseMsg,
    @JsonKey(name: 'profilelist') @Default([]) List<UserProfileData> profilelist,
    @JsonKey(name: 'currency') String? currency,
    @JsonKey(name: 'totalliked') @Default([]) List<UserProfileData> totalliked,
    @JsonKey(name: 'direct_chat') String? directChat,
    @JsonKey(name: 'Like_menu') String? likeMenu,
    @JsonKey(name: 'audio_video') String? audioVideo,
    @JsonKey(name: 'filter_include') String? filterInclude,
    @JsonKey(name: 'chat') String? chat,
    @JsonKey(name: 'plan_name') String? planName,
    @JsonKey(name: 'plan_id') @_IntConverter() int? planId,
    @JsonKey(name: 'plan_description') String? planDescription,
    @JsonKey(name: 'is_subscribe') @_IntConverter() int? isSubscribe,
    @JsonKey(name: 'plandata') @Default([]) List<PlanData> plandata,
    @JsonKey(name: 'is_verify') @_IntConverter() int? isVerify,
    @JsonKey(name: 'coin') @_IntConverter() int? coin,
    @JsonKey(name: 'current_page') @_IntConverter() @Default(1) int currentPage,
    @JsonKey(name: 'has_more') @Default(false) bool hasMore,
  }) = _HomeData;

  factory HomeData.fromJson(Map<String, dynamic> json) => _$HomeDataFromJson(json);
}

// ─── UserProfileData ──────────────────────────────────────────────────────────

@freezed
class UserProfileData with _$UserProfileData {
  const factory UserProfileData({
    @JsonKey(name: 'profile_id') @_IntConverter() int? profileId,
    @JsonKey(name: 'profile_name') String? profileName,
    @JsonKey(name: 'is_subscribe') @_IntConverter() int? isSubscribe,
    @JsonKey(name: 'current_role') String? currentRole,
    @JsonKey(name: 'profile_bio') String? profileBio,
    @JsonKey(name: 'is_verify') @_IntConverter() int? isVerify,
    @JsonKey(name: 'profile_age') String? profileAge,
    @JsonKey(name: 'profile_distance') String? profileDistance,
    @JsonKey(name: 'profile_images') @_NullableJsonListConverter() List<String>? profileImages,
    @JsonKey(name: 'profileInterests') @_NullableJsonListConverter() List<String>? profileInterests,
    @JsonKey(name: 'looking_for') @_NullableJsonListConverter() List<String>? lookingFor,
    @JsonKey(name: 'profileOccupation') String? profileOccupation,
    @JsonKey(name: 'profileCompany') String? profileCompany,
    @JsonKey(name: 'profileConnections') @_IntConverter() int? profileConnections,
    @JsonKey(name: 'match_ratio') @_IntConverter() int? matchRatio,
    @JsonKey(name: 'profileIndustry') String? profileIndustry,
    @JsonKey(name: 'profileSkills') @_NullableJsonListConverter() List<String>? profileSkills,
    @JsonKey(name: 'profileLanguages') @_NullableJsonListConverter() List<String>? profileLanguages,
    @JsonKey(name: 'profileExperience') String? profileExperience,
    @JsonKey(name: 'instagram_url') String? instagramUrl,
    @JsonKey(name: 'linkedin_url') String? linkedinUrl,
  }) = _UserProfileData;

  factory UserProfileData.fromJson(Map<String, dynamic> json) => _$UserProfileDataFromJson(json);
}

// ─── PlanData ─────────────────────────────────────────────────────────────────

@freezed
class PlanData with _$PlanData {
  const factory PlanData({
    @JsonKey(name: 'plan_title') String? planTitle,
    @JsonKey(name: 'plan_start_date') String? planStartDate,
    @JsonKey(name: 'plan_end_date') String? planEndDate,
    @JsonKey(name: 'trans_id') String? transId,
    @JsonKey(name: 'p_name') String? pName,
    @JsonKey(name: 'amount') String? amount,
    @JsonKey(name: 'plan_description') String? planDescription,
  }) = _PlanData;

  factory PlanData.fromJson(Map<String, dynamic> json) => _$PlanDataFromJson(json);
}
