// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:google_maps_cluster_manager_2/google_maps_cluster_manager_2.dart';
import 'package:google_maps_flutter_platform_interface/src/types/location.dart';
import 'package:nexspace/modules/home/model/home_data.dart';

part 'browse_user.freezed.dart';
part 'browse_user.g.dart';

// ─── Converters ──────────────────────────────────────────────────────────────

class _IntConverter implements JsonConverter<int?, dynamic> {
  const _IntConverter();
  @override
  int? fromJson(dynamic v) => v == null ? null : int.tryParse(v.toString());
  @override
  dynamic toJson(int? v) => v;
}

class _StringConverter implements JsonConverter<String?, dynamic> {
  const _StringConverter();
  @override
  String? fromJson(dynamic v) => v?.toString();
  @override
  dynamic toJson(String? v) => v;
}

class _DoubleConverter implements JsonConverter<double?, dynamic> {
  const _DoubleConverter();
  @override
  double? fromJson(dynamic v) => v == null ? null : double.tryParse(v.toString());
  @override
  dynamic toJson(double? v) => v;
}

// ─── BrowseUsersModel ─────────────────────────────────────────────────────────

@freezed
class BrowseUsersModel with _$BrowseUsersModel {
  const factory BrowseUsersModel({
    @JsonKey(name: 'ResponseCode') @_IntConverter() int? responseCode,
    @JsonKey(name: 'Result') bool? result,
    @JsonKey(name: 'ResponseMsg') String? responseMsg,
    @JsonKey(name: 'UserList') @Default([]) List<BrowseUser> userList,
  }) = _BrowseUsersModel;

  factory BrowseUsersModel.fromJson(Map<String, dynamic> json) =>
      _$BrowseUsersModelFromJson(json);
}

// ─── BrowseUser ───────────────────────────────────────────────────────────────
// Private const constructor allows custom getters needed by ClusterItem.

@freezed
class BrowseUser with _$BrowseUser implements ClusterItem {
  const BrowseUser._();

  const factory BrowseUser({
    @JsonKey(name: 'profile_id') @_IntConverter() int? profileId,
    @JsonKey(name: 'name') String? name,
    @JsonKey(name: 'profile_pic') String? profilePic,
    @JsonKey(name: 'industry') String? industry,
    @JsonKey(name: 'current_role') String? currentRole,
    @JsonKey(name: 'experience_years') @_StringConverter() String? experienceYears,
    @JsonKey(name: 'distance_km') @_DoubleConverter() double? distanceKm,
    @JsonKey(name: 'nexspaces') @_IntConverter() int? nexspaces,
    @JsonKey(name: 'profile_views') @_IntConverter() int? profileViews,
    @JsonKey(name: 'response_rate') @_IntConverter() int? responseRate,
    @JsonKey(name: 'is_premium') @_IntConverter() int? isPremium,
    @JsonKey(name: 'latitude') @_DoubleConverter() double? latitude,
    @JsonKey(name: 'longitude') @_DoubleConverter() double? longitude,
    @JsonKey(name: 'profile_bio') String? profileBio,
    @JsonKey(name: 'note') String? note,
    @JsonKey(name: 'connection_status') String? connectionStatus,
    @JsonKey(name: 'can_chat') @_IntConverter() int? canChat,
  }) = _BrowseUser;

  factory BrowseUser.fromJson(Map<String, dynamic> json) =>
      _$BrowseUserFromJson(json);

  // ClusterItem interface
  @override
  String get geohash => '';

  @override
  LatLng get location => LatLng(latitude ?? 0, longitude ?? 0);

  UserProfileData toUserProfileData() => UserProfileData(
        profileId: profileId,
        profileName: name,
        profileBio: profileBio,
        profileDistance: distanceKm?.toString(),
        profileOccupation: currentRole,
        profileConnections: profileViews,
        matchRatio: responseRate,
        profileImages: profilePic != null ? [profilePic!] : null,
      );
}
