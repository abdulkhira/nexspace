// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'map_user.freezed.dart';
part 'map_user.g.dart';

class _IntConverter implements JsonConverter<int?, dynamic> {
  const _IntConverter();
  @override
  int? fromJson(dynamic v) => v == null ? null : int.tryParse(v.toString());
  @override
  dynamic toJson(int? v) => v;
}

@freezed
class MapResponse with _$MapResponse {
  const factory MapResponse({
    @JsonKey(name: 'ResponseCode') String? responseCode,
    @JsonKey(name: 'Result') String? result,
    @JsonKey(name: 'ResponseMsg') String? responseMsg,
    @JsonKey(name: 'profilelist') @Default([]) List<MapUser> profilelist,
  }) = _MapResponse;

  factory MapResponse.fromJson(Map<String, dynamic> json) =>
      _$MapResponseFromJson(json);
}

@freezed
class MapUser with _$MapUser {
  const factory MapUser({
    @JsonKey(name: 'profile_id') String? profileId,
    @JsonKey(name: 'profile_name') String? profileName,
    @JsonKey(name: 'profile_bio') String? profileBio,
    @JsonKey(name: 'profile_age') @_IntConverter() int? profileAge,
    @JsonKey(name: 'profile_lat') String? profileLat,
    @JsonKey(name: 'profile_longs') String? profileLongs,
    @JsonKey(name: 'profile_distance') String? profileDistance,
    @JsonKey(name: 'profile_images') @Default([]) List<String> profileImages,
    @JsonKey(name: 'match_ratio') num? matchRatio,
  }) = _MapUser;

  factory MapUser.fromJson(Map<String, dynamic> json) =>
      _$MapUserFromJson(json);
}
