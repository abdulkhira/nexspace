// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'map_user.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MapResponse {

@JsonKey(name: 'ResponseCode') String? get responseCode;@JsonKey(name: 'Result') String? get result;@JsonKey(name: 'ResponseMsg') String? get responseMsg;@JsonKey(name: 'profilelist') List<MapUser> get profilelist;
/// Create a copy of MapResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapResponseCopyWith<MapResponse> get copyWith => _$MapResponseCopyWithImpl<MapResponse>(this as MapResponse, _$identity);

  /// Serializes this MapResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapResponse&&(identical(other.responseCode, responseCode) || other.responseCode == responseCode)&&(identical(other.result, result) || other.result == result)&&(identical(other.responseMsg, responseMsg) || other.responseMsg == responseMsg)&&const DeepCollectionEquality().equals(other.profilelist, profilelist));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,responseCode,result,responseMsg,const DeepCollectionEquality().hash(profilelist));

@override
String toString() {
  return 'MapResponse(responseCode: $responseCode, result: $result, responseMsg: $responseMsg, profilelist: $profilelist)';
}


}

/// @nodoc
abstract mixin class $MapResponseCopyWith<$Res>  {
  factory $MapResponseCopyWith(MapResponse value, $Res Function(MapResponse) _then) = _$MapResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'ResponseCode') String? responseCode,@JsonKey(name: 'Result') String? result,@JsonKey(name: 'ResponseMsg') String? responseMsg,@JsonKey(name: 'profilelist') List<MapUser> profilelist
});




}
/// @nodoc
class _$MapResponseCopyWithImpl<$Res>
    implements $MapResponseCopyWith<$Res> {
  _$MapResponseCopyWithImpl(this._self, this._then);

  final MapResponse _self;
  final $Res Function(MapResponse) _then;

/// Create a copy of MapResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? responseCode = freezed,Object? result = freezed,Object? responseMsg = freezed,Object? profilelist = null,}) {
  return _then(_self.copyWith(
responseCode: freezed == responseCode ? _self.responseCode : responseCode // ignore: cast_nullable_to_non_nullable
as String?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as String?,responseMsg: freezed == responseMsg ? _self.responseMsg : responseMsg // ignore: cast_nullable_to_non_nullable
as String?,profilelist: null == profilelist ? _self.profilelist : profilelist // ignore: cast_nullable_to_non_nullable
as List<MapUser>,
  ));
}

}


/// Adds pattern-matching-related methods to [MapResponse].
extension MapResponsePatterns on MapResponse {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapResponse() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapResponse value)  $default,){
final _that = this;
switch (_that) {
case _MapResponse():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapResponse value)?  $default,){
final _that = this;
switch (_that) {
case _MapResponse() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'ResponseCode')  String? responseCode, @JsonKey(name: 'Result')  String? result, @JsonKey(name: 'ResponseMsg')  String? responseMsg, @JsonKey(name: 'profilelist')  List<MapUser> profilelist)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapResponse() when $default != null:
return $default(_that.responseCode,_that.result,_that.responseMsg,_that.profilelist);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'ResponseCode')  String? responseCode, @JsonKey(name: 'Result')  String? result, @JsonKey(name: 'ResponseMsg')  String? responseMsg, @JsonKey(name: 'profilelist')  List<MapUser> profilelist)  $default,) {final _that = this;
switch (_that) {
case _MapResponse():
return $default(_that.responseCode,_that.result,_that.responseMsg,_that.profilelist);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'ResponseCode')  String? responseCode, @JsonKey(name: 'Result')  String? result, @JsonKey(name: 'ResponseMsg')  String? responseMsg, @JsonKey(name: 'profilelist')  List<MapUser> profilelist)?  $default,) {final _that = this;
switch (_that) {
case _MapResponse() when $default != null:
return $default(_that.responseCode,_that.result,_that.responseMsg,_that.profilelist);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MapResponse implements MapResponse {
  const _MapResponse({@JsonKey(name: 'ResponseCode') this.responseCode, @JsonKey(name: 'Result') this.result, @JsonKey(name: 'ResponseMsg') this.responseMsg, @JsonKey(name: 'profilelist') final  List<MapUser> profilelist = const []}): _profilelist = profilelist;
  factory _MapResponse.fromJson(Map<String, dynamic> json) => _$MapResponseFromJson(json);

@override@JsonKey(name: 'ResponseCode') final  String? responseCode;
@override@JsonKey(name: 'Result') final  String? result;
@override@JsonKey(name: 'ResponseMsg') final  String? responseMsg;
 final  List<MapUser> _profilelist;
@override@JsonKey(name: 'profilelist') List<MapUser> get profilelist {
  if (_profilelist is EqualUnmodifiableListView) return _profilelist;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_profilelist);
}


/// Create a copy of MapResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapResponseCopyWith<_MapResponse> get copyWith => __$MapResponseCopyWithImpl<_MapResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MapResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapResponse&&(identical(other.responseCode, responseCode) || other.responseCode == responseCode)&&(identical(other.result, result) || other.result == result)&&(identical(other.responseMsg, responseMsg) || other.responseMsg == responseMsg)&&const DeepCollectionEquality().equals(other._profilelist, _profilelist));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,responseCode,result,responseMsg,const DeepCollectionEquality().hash(_profilelist));

@override
String toString() {
  return 'MapResponse(responseCode: $responseCode, result: $result, responseMsg: $responseMsg, profilelist: $profilelist)';
}


}

/// @nodoc
abstract mixin class _$MapResponseCopyWith<$Res> implements $MapResponseCopyWith<$Res> {
  factory _$MapResponseCopyWith(_MapResponse value, $Res Function(_MapResponse) _then) = __$MapResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'ResponseCode') String? responseCode,@JsonKey(name: 'Result') String? result,@JsonKey(name: 'ResponseMsg') String? responseMsg,@JsonKey(name: 'profilelist') List<MapUser> profilelist
});




}
/// @nodoc
class __$MapResponseCopyWithImpl<$Res>
    implements _$MapResponseCopyWith<$Res> {
  __$MapResponseCopyWithImpl(this._self, this._then);

  final _MapResponse _self;
  final $Res Function(_MapResponse) _then;

/// Create a copy of MapResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? responseCode = freezed,Object? result = freezed,Object? responseMsg = freezed,Object? profilelist = null,}) {
  return _then(_MapResponse(
responseCode: freezed == responseCode ? _self.responseCode : responseCode // ignore: cast_nullable_to_non_nullable
as String?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as String?,responseMsg: freezed == responseMsg ? _self.responseMsg : responseMsg // ignore: cast_nullable_to_non_nullable
as String?,profilelist: null == profilelist ? _self._profilelist : profilelist // ignore: cast_nullable_to_non_nullable
as List<MapUser>,
  ));
}


}


/// @nodoc
mixin _$MapUser {

@JsonKey(name: 'profile_id') String? get profileId;@JsonKey(name: 'profile_name') String? get profileName;@JsonKey(name: 'profile_bio') String? get profileBio;@JsonKey(name: 'profile_age')@_IntConverter() int? get profileAge;@JsonKey(name: 'profile_lat') String? get profileLat;@JsonKey(name: 'profile_longs') String? get profileLongs;@JsonKey(name: 'profile_distance') String? get profileDistance;@JsonKey(name: 'profile_images') List<String> get profileImages;@JsonKey(name: 'match_ratio') num? get matchRatio;
/// Create a copy of MapUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapUserCopyWith<MapUser> get copyWith => _$MapUserCopyWithImpl<MapUser>(this as MapUser, _$identity);

  /// Serializes this MapUser to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapUser&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.profileName, profileName) || other.profileName == profileName)&&(identical(other.profileBio, profileBio) || other.profileBio == profileBio)&&(identical(other.profileAge, profileAge) || other.profileAge == profileAge)&&(identical(other.profileLat, profileLat) || other.profileLat == profileLat)&&(identical(other.profileLongs, profileLongs) || other.profileLongs == profileLongs)&&(identical(other.profileDistance, profileDistance) || other.profileDistance == profileDistance)&&const DeepCollectionEquality().equals(other.profileImages, profileImages)&&(identical(other.matchRatio, matchRatio) || other.matchRatio == matchRatio));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,profileId,profileName,profileBio,profileAge,profileLat,profileLongs,profileDistance,const DeepCollectionEquality().hash(profileImages),matchRatio);

@override
String toString() {
  return 'MapUser(profileId: $profileId, profileName: $profileName, profileBio: $profileBio, profileAge: $profileAge, profileLat: $profileLat, profileLongs: $profileLongs, profileDistance: $profileDistance, profileImages: $profileImages, matchRatio: $matchRatio)';
}


}

/// @nodoc
abstract mixin class $MapUserCopyWith<$Res>  {
  factory $MapUserCopyWith(MapUser value, $Res Function(MapUser) _then) = _$MapUserCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'profile_id') String? profileId,@JsonKey(name: 'profile_name') String? profileName,@JsonKey(name: 'profile_bio') String? profileBio,@JsonKey(name: 'profile_age')@_IntConverter() int? profileAge,@JsonKey(name: 'profile_lat') String? profileLat,@JsonKey(name: 'profile_longs') String? profileLongs,@JsonKey(name: 'profile_distance') String? profileDistance,@JsonKey(name: 'profile_images') List<String> profileImages,@JsonKey(name: 'match_ratio') num? matchRatio
});




}
/// @nodoc
class _$MapUserCopyWithImpl<$Res>
    implements $MapUserCopyWith<$Res> {
  _$MapUserCopyWithImpl(this._self, this._then);

  final MapUser _self;
  final $Res Function(MapUser) _then;

/// Create a copy of MapUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? profileId = freezed,Object? profileName = freezed,Object? profileBio = freezed,Object? profileAge = freezed,Object? profileLat = freezed,Object? profileLongs = freezed,Object? profileDistance = freezed,Object? profileImages = null,Object? matchRatio = freezed,}) {
  return _then(_self.copyWith(
profileId: freezed == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String?,profileName: freezed == profileName ? _self.profileName : profileName // ignore: cast_nullable_to_non_nullable
as String?,profileBio: freezed == profileBio ? _self.profileBio : profileBio // ignore: cast_nullable_to_non_nullable
as String?,profileAge: freezed == profileAge ? _self.profileAge : profileAge // ignore: cast_nullable_to_non_nullable
as int?,profileLat: freezed == profileLat ? _self.profileLat : profileLat // ignore: cast_nullable_to_non_nullable
as String?,profileLongs: freezed == profileLongs ? _self.profileLongs : profileLongs // ignore: cast_nullable_to_non_nullable
as String?,profileDistance: freezed == profileDistance ? _self.profileDistance : profileDistance // ignore: cast_nullable_to_non_nullable
as String?,profileImages: null == profileImages ? _self.profileImages : profileImages // ignore: cast_nullable_to_non_nullable
as List<String>,matchRatio: freezed == matchRatio ? _self.matchRatio : matchRatio // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [MapUser].
extension MapUserPatterns on MapUser {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapUser value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapUser() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapUser value)  $default,){
final _that = this;
switch (_that) {
case _MapUser():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapUser value)?  $default,){
final _that = this;
switch (_that) {
case _MapUser() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'profile_id')  String? profileId, @JsonKey(name: 'profile_name')  String? profileName, @JsonKey(name: 'profile_bio')  String? profileBio, @JsonKey(name: 'profile_age')@_IntConverter()  int? profileAge, @JsonKey(name: 'profile_lat')  String? profileLat, @JsonKey(name: 'profile_longs')  String? profileLongs, @JsonKey(name: 'profile_distance')  String? profileDistance, @JsonKey(name: 'profile_images')  List<String> profileImages, @JsonKey(name: 'match_ratio')  num? matchRatio)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapUser() when $default != null:
return $default(_that.profileId,_that.profileName,_that.profileBio,_that.profileAge,_that.profileLat,_that.profileLongs,_that.profileDistance,_that.profileImages,_that.matchRatio);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'profile_id')  String? profileId, @JsonKey(name: 'profile_name')  String? profileName, @JsonKey(name: 'profile_bio')  String? profileBio, @JsonKey(name: 'profile_age')@_IntConverter()  int? profileAge, @JsonKey(name: 'profile_lat')  String? profileLat, @JsonKey(name: 'profile_longs')  String? profileLongs, @JsonKey(name: 'profile_distance')  String? profileDistance, @JsonKey(name: 'profile_images')  List<String> profileImages, @JsonKey(name: 'match_ratio')  num? matchRatio)  $default,) {final _that = this;
switch (_that) {
case _MapUser():
return $default(_that.profileId,_that.profileName,_that.profileBio,_that.profileAge,_that.profileLat,_that.profileLongs,_that.profileDistance,_that.profileImages,_that.matchRatio);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'profile_id')  String? profileId, @JsonKey(name: 'profile_name')  String? profileName, @JsonKey(name: 'profile_bio')  String? profileBio, @JsonKey(name: 'profile_age')@_IntConverter()  int? profileAge, @JsonKey(name: 'profile_lat')  String? profileLat, @JsonKey(name: 'profile_longs')  String? profileLongs, @JsonKey(name: 'profile_distance')  String? profileDistance, @JsonKey(name: 'profile_images')  List<String> profileImages, @JsonKey(name: 'match_ratio')  num? matchRatio)?  $default,) {final _that = this;
switch (_that) {
case _MapUser() when $default != null:
return $default(_that.profileId,_that.profileName,_that.profileBio,_that.profileAge,_that.profileLat,_that.profileLongs,_that.profileDistance,_that.profileImages,_that.matchRatio);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MapUser implements MapUser {
  const _MapUser({@JsonKey(name: 'profile_id') this.profileId, @JsonKey(name: 'profile_name') this.profileName, @JsonKey(name: 'profile_bio') this.profileBio, @JsonKey(name: 'profile_age')@_IntConverter() this.profileAge, @JsonKey(name: 'profile_lat') this.profileLat, @JsonKey(name: 'profile_longs') this.profileLongs, @JsonKey(name: 'profile_distance') this.profileDistance, @JsonKey(name: 'profile_images') final  List<String> profileImages = const [], @JsonKey(name: 'match_ratio') this.matchRatio}): _profileImages = profileImages;
  factory _MapUser.fromJson(Map<String, dynamic> json) => _$MapUserFromJson(json);

@override@JsonKey(name: 'profile_id') final  String? profileId;
@override@JsonKey(name: 'profile_name') final  String? profileName;
@override@JsonKey(name: 'profile_bio') final  String? profileBio;
@override@JsonKey(name: 'profile_age')@_IntConverter() final  int? profileAge;
@override@JsonKey(name: 'profile_lat') final  String? profileLat;
@override@JsonKey(name: 'profile_longs') final  String? profileLongs;
@override@JsonKey(name: 'profile_distance') final  String? profileDistance;
 final  List<String> _profileImages;
@override@JsonKey(name: 'profile_images') List<String> get profileImages {
  if (_profileImages is EqualUnmodifiableListView) return _profileImages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_profileImages);
}

@override@JsonKey(name: 'match_ratio') final  num? matchRatio;

/// Create a copy of MapUser
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapUserCopyWith<_MapUser> get copyWith => __$MapUserCopyWithImpl<_MapUser>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MapUserToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapUser&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.profileName, profileName) || other.profileName == profileName)&&(identical(other.profileBio, profileBio) || other.profileBio == profileBio)&&(identical(other.profileAge, profileAge) || other.profileAge == profileAge)&&(identical(other.profileLat, profileLat) || other.profileLat == profileLat)&&(identical(other.profileLongs, profileLongs) || other.profileLongs == profileLongs)&&(identical(other.profileDistance, profileDistance) || other.profileDistance == profileDistance)&&const DeepCollectionEquality().equals(other._profileImages, _profileImages)&&(identical(other.matchRatio, matchRatio) || other.matchRatio == matchRatio));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,profileId,profileName,profileBio,profileAge,profileLat,profileLongs,profileDistance,const DeepCollectionEquality().hash(_profileImages),matchRatio);

@override
String toString() {
  return 'MapUser(profileId: $profileId, profileName: $profileName, profileBio: $profileBio, profileAge: $profileAge, profileLat: $profileLat, profileLongs: $profileLongs, profileDistance: $profileDistance, profileImages: $profileImages, matchRatio: $matchRatio)';
}


}

/// @nodoc
abstract mixin class _$MapUserCopyWith<$Res> implements $MapUserCopyWith<$Res> {
  factory _$MapUserCopyWith(_MapUser value, $Res Function(_MapUser) _then) = __$MapUserCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'profile_id') String? profileId,@JsonKey(name: 'profile_name') String? profileName,@JsonKey(name: 'profile_bio') String? profileBio,@JsonKey(name: 'profile_age')@_IntConverter() int? profileAge,@JsonKey(name: 'profile_lat') String? profileLat,@JsonKey(name: 'profile_longs') String? profileLongs,@JsonKey(name: 'profile_distance') String? profileDistance,@JsonKey(name: 'profile_images') List<String> profileImages,@JsonKey(name: 'match_ratio') num? matchRatio
});




}
/// @nodoc
class __$MapUserCopyWithImpl<$Res>
    implements _$MapUserCopyWith<$Res> {
  __$MapUserCopyWithImpl(this._self, this._then);

  final _MapUser _self;
  final $Res Function(_MapUser) _then;

/// Create a copy of MapUser
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? profileId = freezed,Object? profileName = freezed,Object? profileBio = freezed,Object? profileAge = freezed,Object? profileLat = freezed,Object? profileLongs = freezed,Object? profileDistance = freezed,Object? profileImages = null,Object? matchRatio = freezed,}) {
  return _then(_MapUser(
profileId: freezed == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String?,profileName: freezed == profileName ? _self.profileName : profileName // ignore: cast_nullable_to_non_nullable
as String?,profileBio: freezed == profileBio ? _self.profileBio : profileBio // ignore: cast_nullable_to_non_nullable
as String?,profileAge: freezed == profileAge ? _self.profileAge : profileAge // ignore: cast_nullable_to_non_nullable
as int?,profileLat: freezed == profileLat ? _self.profileLat : profileLat // ignore: cast_nullable_to_non_nullable
as String?,profileLongs: freezed == profileLongs ? _self.profileLongs : profileLongs // ignore: cast_nullable_to_non_nullable
as String?,profileDistance: freezed == profileDistance ? _self.profileDistance : profileDistance // ignore: cast_nullable_to_non_nullable
as String?,profileImages: null == profileImages ? _self._profileImages : profileImages // ignore: cast_nullable_to_non_nullable
as List<String>,matchRatio: freezed == matchRatio ? _self.matchRatio : matchRatio // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}

// dart format on
