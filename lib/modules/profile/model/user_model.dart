// ignore_for_file: invalid_annotation_target

import 'dart:convert';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

// ─── Converters ──────────────────────────────────────────────────────────────

class _IntConverter implements JsonConverter<int?, dynamic> {
  const _IntConverter();
  @override
  int? fromJson(dynamic v) => v == null ? null : int.tryParse(v.toString());
  @override
  dynamic toJson(int? v) => v;
}

class _DoubleConverter implements JsonConverter<double?, dynamic> {
  const _DoubleConverter();
  @override
  double? fromJson(dynamic v) => v == null ? null : double.tryParse(v.toString());
  @override
  dynamic toJson(double? v) => v;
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

// ─── UserModel ────────────────────────────────────────────────────────────────

@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    @JsonKey(name: 'ResponseCode') @_IntConverter() int? responseCode,
    @JsonKey(name: 'Result') bool? result,
    @JsonKey(name: 'ResponseMsg') String? responseMsg,
    @JsonKey(name: 'currency') String? currency,
    @JsonKey(name: 'UserLogin') UserDataModel? userLogin,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
}

/// Normalises the backend inconsistency where some endpoints return
/// `UserProfile` instead of `UserLogin`.
UserModel userModelFromBackendJson(Map<String, dynamic> json) {
  final map = Map<String, dynamic>.from(json);
  if (map['UserLogin'] == null && map['UserProfile'] != null) {
    map['UserLogin'] = map['UserProfile'];
  }
  return UserModel.fromJson(map);
}

// ─── UserDataModel ────────────────────────────────────────────────────────────

@freezed
class UserDataModel with _$UserDataModel {
  const factory UserDataModel({
    @JsonKey(name: 'id') @_IntConverter() int? id,
    @JsonKey(name: 'name') String? name,
    @JsonKey(name: 'email') String? email,
    @JsonKey(name: 'mobile') String? mobile,
    @JsonKey(name: 'profile_pic') String? profilePic,
    @JsonKey(name: 'gender') String? gender,
    @JsonKey(name: 'dob') String? dob,
    @JsonKey(name: 'bio') String? bio,
    @JsonKey(name: 'latitude') @_DoubleConverter() double? latitude,
    @JsonKey(name: 'longitude') @_DoubleConverter() double? longitude,
    @JsonKey(name: 'country') String? country,
    @JsonKey(name: 'city') String? city,
    @JsonKey(name: 'status') @_IntConverter() int? status,
    @JsonKey(name: 'is_verify') @_IntConverter() int? isVerify,
    @JsonKey(name: 'is_subscribe') @_IntConverter() int? isSubscribe,
    @JsonKey(name: 'is_fake') @_IntConverter() int? isFake,
    @JsonKey(name: 'plan_id') @_IntConverter() int? planId,
    @JsonKey(name: 'plan_start_date') String? planStartDate,
    @JsonKey(name: 'plan_end_date') String? planEndDate,
    @JsonKey(name: 'current_role') String? currentRole,
    @JsonKey(name: 'industry') String? industry,
    @JsonKey(name: 'experience_years') String? experienceYears,
    @JsonKey(name: 'company_type') String? companyType,
    @JsonKey(name: 'company_name') String? companyName,
    @JsonKey(name: 'skills') @_NullableJsonListConverter() List<String>? skills,
    @JsonKey(name: 'looking_for') @_NullableJsonListConverter() List<String>? lookingFor,
    @JsonKey(name: 'interest') @_NullableJsonListConverter() List<String>? interest,
    @JsonKey(name: 'language') @_NullableJsonListConverter() List<String>? language,
    @JsonKey(name: 'religion') String? religion,
    @JsonKey(name: 'relation_goal') String? relationGoal,
    @JsonKey(name: 'search_preference') String? searchPreference,
    @JsonKey(name: 'radius') String? radius,
    @JsonKey(name: 'other_pic') @_NullableJsonListConverter() List<String>? otherPic,
    @JsonKey(name: 'identity_picture') String? identityPicture,
    @JsonKey(name: 'refer_by') String? referBy,
    @JsonKey(name: 'social_id') String? socialId,
    @JsonKey(name: 'login_type') String? loginType,
    @JsonKey(name: 'help_topics') String? helpTopics,
    @JsonKey(name: 'ccode') String? ccode,
    @JsonKey(name: 'password') String? password,
    @JsonKey(name: 'instagram_url') String? instagramUrl,
    @JsonKey(name: 'facebook_url') String? facebookUrl,
    @JsonKey(name: 'linkedin_url') String? linkedinUrl,
    @JsonKey(name: 'nexspaces') @_IntConverter() int? nexspaces,
    @JsonKey(name: 'profile_views') @_IntConverter() int? profileViews,
    @JsonKey(name: 'response_rate') @_DoubleConverter() double? responseRate,
    @JsonKey(name: 'wallet') @_DoubleConverter() double? wallet,
    @JsonKey(name: 'coin') @_IntConverter() int? coin,
    @JsonKey(name: 'show_age') @_IntConverter() int? showAge,
    @JsonKey(name: 'show_distance') @_IntConverter() int? showDistance,
    @JsonKey(name: 'online_status') @_IntConverter() int? onlineStatus,
    @JsonKey(name: 'can_chat') @_IntConverter() int? canChat,
    @JsonKey(name: 'last_seen') String? lastSeen,
    @JsonKey(name: 'created_at') String? createdAt,
    @JsonKey(name: 'updated_at') String? updatedAt,
  }) = _UserDataModel;

  factory UserDataModel.fromJson(Map<String, dynamic> json) => _$UserDataModelFromJson(json);
}
