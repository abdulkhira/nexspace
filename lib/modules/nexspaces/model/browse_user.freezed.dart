// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'browse_user.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BrowseUsersModel {

@JsonKey(name: 'ResponseCode')@_IntConverter() int? get responseCode;@JsonKey(name: 'Result') bool? get result;@JsonKey(name: 'ResponseMsg') String? get responseMsg;@JsonKey(name: 'UserList') List<BrowseUser> get userList;
/// Create a copy of BrowseUsersModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrowseUsersModelCopyWith<BrowseUsersModel> get copyWith => _$BrowseUsersModelCopyWithImpl<BrowseUsersModel>(this as BrowseUsersModel, _$identity);

  /// Serializes this BrowseUsersModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrowseUsersModel&&(identical(other.responseCode, responseCode) || other.responseCode == responseCode)&&(identical(other.result, result) || other.result == result)&&(identical(other.responseMsg, responseMsg) || other.responseMsg == responseMsg)&&const DeepCollectionEquality().equals(other.userList, userList));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,responseCode,result,responseMsg,const DeepCollectionEquality().hash(userList));

@override
String toString() {
  return 'BrowseUsersModel(responseCode: $responseCode, result: $result, responseMsg: $responseMsg, userList: $userList)';
}


}

/// @nodoc
abstract mixin class $BrowseUsersModelCopyWith<$Res>  {
  factory $BrowseUsersModelCopyWith(BrowseUsersModel value, $Res Function(BrowseUsersModel) _then) = _$BrowseUsersModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'ResponseCode')@_IntConverter() int? responseCode,@JsonKey(name: 'Result') bool? result,@JsonKey(name: 'ResponseMsg') String? responseMsg,@JsonKey(name: 'UserList') List<BrowseUser> userList
});




}
/// @nodoc
class _$BrowseUsersModelCopyWithImpl<$Res>
    implements $BrowseUsersModelCopyWith<$Res> {
  _$BrowseUsersModelCopyWithImpl(this._self, this._then);

  final BrowseUsersModel _self;
  final $Res Function(BrowseUsersModel) _then;

/// Create a copy of BrowseUsersModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? responseCode = freezed,Object? result = freezed,Object? responseMsg = freezed,Object? userList = null,}) {
  return _then(_self.copyWith(
responseCode: freezed == responseCode ? _self.responseCode : responseCode // ignore: cast_nullable_to_non_nullable
as int?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as bool?,responseMsg: freezed == responseMsg ? _self.responseMsg : responseMsg // ignore: cast_nullable_to_non_nullable
as String?,userList: null == userList ? _self.userList : userList // ignore: cast_nullable_to_non_nullable
as List<BrowseUser>,
  ));
}

}


/// Adds pattern-matching-related methods to [BrowseUsersModel].
extension BrowseUsersModelPatterns on BrowseUsersModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BrowseUsersModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BrowseUsersModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BrowseUsersModel value)  $default,){
final _that = this;
switch (_that) {
case _BrowseUsersModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BrowseUsersModel value)?  $default,){
final _that = this;
switch (_that) {
case _BrowseUsersModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'ResponseCode')@_IntConverter()  int? responseCode, @JsonKey(name: 'Result')  bool? result, @JsonKey(name: 'ResponseMsg')  String? responseMsg, @JsonKey(name: 'UserList')  List<BrowseUser> userList)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BrowseUsersModel() when $default != null:
return $default(_that.responseCode,_that.result,_that.responseMsg,_that.userList);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'ResponseCode')@_IntConverter()  int? responseCode, @JsonKey(name: 'Result')  bool? result, @JsonKey(name: 'ResponseMsg')  String? responseMsg, @JsonKey(name: 'UserList')  List<BrowseUser> userList)  $default,) {final _that = this;
switch (_that) {
case _BrowseUsersModel():
return $default(_that.responseCode,_that.result,_that.responseMsg,_that.userList);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'ResponseCode')@_IntConverter()  int? responseCode, @JsonKey(name: 'Result')  bool? result, @JsonKey(name: 'ResponseMsg')  String? responseMsg, @JsonKey(name: 'UserList')  List<BrowseUser> userList)?  $default,) {final _that = this;
switch (_that) {
case _BrowseUsersModel() when $default != null:
return $default(_that.responseCode,_that.result,_that.responseMsg,_that.userList);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BrowseUsersModel implements BrowseUsersModel {
  const _BrowseUsersModel({@JsonKey(name: 'ResponseCode')@_IntConverter() this.responseCode, @JsonKey(name: 'Result') this.result, @JsonKey(name: 'ResponseMsg') this.responseMsg, @JsonKey(name: 'UserList') final  List<BrowseUser> userList = const []}): _userList = userList;
  factory _BrowseUsersModel.fromJson(Map<String, dynamic> json) => _$BrowseUsersModelFromJson(json);

@override@JsonKey(name: 'ResponseCode')@_IntConverter() final  int? responseCode;
@override@JsonKey(name: 'Result') final  bool? result;
@override@JsonKey(name: 'ResponseMsg') final  String? responseMsg;
 final  List<BrowseUser> _userList;
@override@JsonKey(name: 'UserList') List<BrowseUser> get userList {
  if (_userList is EqualUnmodifiableListView) return _userList;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_userList);
}


/// Create a copy of BrowseUsersModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BrowseUsersModelCopyWith<_BrowseUsersModel> get copyWith => __$BrowseUsersModelCopyWithImpl<_BrowseUsersModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BrowseUsersModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BrowseUsersModel&&(identical(other.responseCode, responseCode) || other.responseCode == responseCode)&&(identical(other.result, result) || other.result == result)&&(identical(other.responseMsg, responseMsg) || other.responseMsg == responseMsg)&&const DeepCollectionEquality().equals(other._userList, _userList));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,responseCode,result,responseMsg,const DeepCollectionEquality().hash(_userList));

@override
String toString() {
  return 'BrowseUsersModel(responseCode: $responseCode, result: $result, responseMsg: $responseMsg, userList: $userList)';
}


}

/// @nodoc
abstract mixin class _$BrowseUsersModelCopyWith<$Res> implements $BrowseUsersModelCopyWith<$Res> {
  factory _$BrowseUsersModelCopyWith(_BrowseUsersModel value, $Res Function(_BrowseUsersModel) _then) = __$BrowseUsersModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'ResponseCode')@_IntConverter() int? responseCode,@JsonKey(name: 'Result') bool? result,@JsonKey(name: 'ResponseMsg') String? responseMsg,@JsonKey(name: 'UserList') List<BrowseUser> userList
});




}
/// @nodoc
class __$BrowseUsersModelCopyWithImpl<$Res>
    implements _$BrowseUsersModelCopyWith<$Res> {
  __$BrowseUsersModelCopyWithImpl(this._self, this._then);

  final _BrowseUsersModel _self;
  final $Res Function(_BrowseUsersModel) _then;

/// Create a copy of BrowseUsersModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? responseCode = freezed,Object? result = freezed,Object? responseMsg = freezed,Object? userList = null,}) {
  return _then(_BrowseUsersModel(
responseCode: freezed == responseCode ? _self.responseCode : responseCode // ignore: cast_nullable_to_non_nullable
as int?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as bool?,responseMsg: freezed == responseMsg ? _self.responseMsg : responseMsg // ignore: cast_nullable_to_non_nullable
as String?,userList: null == userList ? _self._userList : userList // ignore: cast_nullable_to_non_nullable
as List<BrowseUser>,
  ));
}


}


/// @nodoc
mixin _$BrowseUser {

@JsonKey(name: 'profile_id')@_IntConverter() int? get profileId;@JsonKey(name: 'name') String? get name;@JsonKey(name: 'profile_pic') String? get profilePic;@JsonKey(name: 'industry') String? get industry;@JsonKey(name: 'current_role') String? get currentRole;@JsonKey(name: 'experience_years')@_StringConverter() String? get experienceYears;@JsonKey(name: 'distance_km')@_DoubleConverter() double? get distanceKm;@JsonKey(name: 'nexspaces')@_IntConverter() int? get nexspaces;@JsonKey(name: 'profile_views')@_IntConverter() int? get profileViews;@JsonKey(name: 'response_rate')@_IntConverter() int? get responseRate;@JsonKey(name: 'is_premium')@_IntConverter() int? get isPremium;@JsonKey(name: 'latitude')@_DoubleConverter() double? get latitude;@JsonKey(name: 'longitude')@_DoubleConverter() double? get longitude;@JsonKey(name: 'profile_bio') String? get profileBio;@JsonKey(name: 'note') String? get note;@JsonKey(name: 'connection_status') String? get connectionStatus;@JsonKey(name: 'can_chat')@_IntConverter() int? get canChat;
/// Create a copy of BrowseUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BrowseUserCopyWith<BrowseUser> get copyWith => _$BrowseUserCopyWithImpl<BrowseUser>(this as BrowseUser, _$identity);

  /// Serializes this BrowseUser to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BrowseUser&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.name, name) || other.name == name)&&(identical(other.profilePic, profilePic) || other.profilePic == profilePic)&&(identical(other.industry, industry) || other.industry == industry)&&(identical(other.currentRole, currentRole) || other.currentRole == currentRole)&&(identical(other.experienceYears, experienceYears) || other.experienceYears == experienceYears)&&(identical(other.distanceKm, distanceKm) || other.distanceKm == distanceKm)&&(identical(other.nexspaces, nexspaces) || other.nexspaces == nexspaces)&&(identical(other.profileViews, profileViews) || other.profileViews == profileViews)&&(identical(other.responseRate, responseRate) || other.responseRate == responseRate)&&(identical(other.isPremium, isPremium) || other.isPremium == isPremium)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.profileBio, profileBio) || other.profileBio == profileBio)&&(identical(other.note, note) || other.note == note)&&(identical(other.connectionStatus, connectionStatus) || other.connectionStatus == connectionStatus)&&(identical(other.canChat, canChat) || other.canChat == canChat));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,profileId,name,profilePic,industry,currentRole,experienceYears,distanceKm,nexspaces,profileViews,responseRate,isPremium,latitude,longitude,profileBio,note,connectionStatus,canChat);

@override
String toString() {
  return 'BrowseUser(profileId: $profileId, name: $name, profilePic: $profilePic, industry: $industry, currentRole: $currentRole, experienceYears: $experienceYears, distanceKm: $distanceKm, nexspaces: $nexspaces, profileViews: $profileViews, responseRate: $responseRate, isPremium: $isPremium, latitude: $latitude, longitude: $longitude, profileBio: $profileBio, note: $note, connectionStatus: $connectionStatus, canChat: $canChat)';
}


}

/// @nodoc
abstract mixin class $BrowseUserCopyWith<$Res>  {
  factory $BrowseUserCopyWith(BrowseUser value, $Res Function(BrowseUser) _then) = _$BrowseUserCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'profile_id')@_IntConverter() int? profileId,@JsonKey(name: 'name') String? name,@JsonKey(name: 'profile_pic') String? profilePic,@JsonKey(name: 'industry') String? industry,@JsonKey(name: 'current_role') String? currentRole,@JsonKey(name: 'experience_years')@_StringConverter() String? experienceYears,@JsonKey(name: 'distance_km')@_DoubleConverter() double? distanceKm,@JsonKey(name: 'nexspaces')@_IntConverter() int? nexspaces,@JsonKey(name: 'profile_views')@_IntConverter() int? profileViews,@JsonKey(name: 'response_rate')@_IntConverter() int? responseRate,@JsonKey(name: 'is_premium')@_IntConverter() int? isPremium,@JsonKey(name: 'latitude')@_DoubleConverter() double? latitude,@JsonKey(name: 'longitude')@_DoubleConverter() double? longitude,@JsonKey(name: 'profile_bio') String? profileBio,@JsonKey(name: 'note') String? note,@JsonKey(name: 'connection_status') String? connectionStatus,@JsonKey(name: 'can_chat')@_IntConverter() int? canChat
});




}
/// @nodoc
class _$BrowseUserCopyWithImpl<$Res>
    implements $BrowseUserCopyWith<$Res> {
  _$BrowseUserCopyWithImpl(this._self, this._then);

  final BrowseUser _self;
  final $Res Function(BrowseUser) _then;

/// Create a copy of BrowseUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? profileId = freezed,Object? name = freezed,Object? profilePic = freezed,Object? industry = freezed,Object? currentRole = freezed,Object? experienceYears = freezed,Object? distanceKm = freezed,Object? nexspaces = freezed,Object? profileViews = freezed,Object? responseRate = freezed,Object? isPremium = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? profileBio = freezed,Object? note = freezed,Object? connectionStatus = freezed,Object? canChat = freezed,}) {
  return _then(_self.copyWith(
profileId: freezed == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,profilePic: freezed == profilePic ? _self.profilePic : profilePic // ignore: cast_nullable_to_non_nullable
as String?,industry: freezed == industry ? _self.industry : industry // ignore: cast_nullable_to_non_nullable
as String?,currentRole: freezed == currentRole ? _self.currentRole : currentRole // ignore: cast_nullable_to_non_nullable
as String?,experienceYears: freezed == experienceYears ? _self.experienceYears : experienceYears // ignore: cast_nullable_to_non_nullable
as String?,distanceKm: freezed == distanceKm ? _self.distanceKm : distanceKm // ignore: cast_nullable_to_non_nullable
as double?,nexspaces: freezed == nexspaces ? _self.nexspaces : nexspaces // ignore: cast_nullable_to_non_nullable
as int?,profileViews: freezed == profileViews ? _self.profileViews : profileViews // ignore: cast_nullable_to_non_nullable
as int?,responseRate: freezed == responseRate ? _self.responseRate : responseRate // ignore: cast_nullable_to_non_nullable
as int?,isPremium: freezed == isPremium ? _self.isPremium : isPremium // ignore: cast_nullable_to_non_nullable
as int?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,profileBio: freezed == profileBio ? _self.profileBio : profileBio // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,connectionStatus: freezed == connectionStatus ? _self.connectionStatus : connectionStatus // ignore: cast_nullable_to_non_nullable
as String?,canChat: freezed == canChat ? _self.canChat : canChat // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [BrowseUser].
extension BrowseUserPatterns on BrowseUser {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BrowseUser value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BrowseUser() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BrowseUser value)  $default,){
final _that = this;
switch (_that) {
case _BrowseUser():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BrowseUser value)?  $default,){
final _that = this;
switch (_that) {
case _BrowseUser() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'profile_id')@_IntConverter()  int? profileId, @JsonKey(name: 'name')  String? name, @JsonKey(name: 'profile_pic')  String? profilePic, @JsonKey(name: 'industry')  String? industry, @JsonKey(name: 'current_role')  String? currentRole, @JsonKey(name: 'experience_years')@_StringConverter()  String? experienceYears, @JsonKey(name: 'distance_km')@_DoubleConverter()  double? distanceKm, @JsonKey(name: 'nexspaces')@_IntConverter()  int? nexspaces, @JsonKey(name: 'profile_views')@_IntConverter()  int? profileViews, @JsonKey(name: 'response_rate')@_IntConverter()  int? responseRate, @JsonKey(name: 'is_premium')@_IntConverter()  int? isPremium, @JsonKey(name: 'latitude')@_DoubleConverter()  double? latitude, @JsonKey(name: 'longitude')@_DoubleConverter()  double? longitude, @JsonKey(name: 'profile_bio')  String? profileBio, @JsonKey(name: 'note')  String? note, @JsonKey(name: 'connection_status')  String? connectionStatus, @JsonKey(name: 'can_chat')@_IntConverter()  int? canChat)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BrowseUser() when $default != null:
return $default(_that.profileId,_that.name,_that.profilePic,_that.industry,_that.currentRole,_that.experienceYears,_that.distanceKm,_that.nexspaces,_that.profileViews,_that.responseRate,_that.isPremium,_that.latitude,_that.longitude,_that.profileBio,_that.note,_that.connectionStatus,_that.canChat);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'profile_id')@_IntConverter()  int? profileId, @JsonKey(name: 'name')  String? name, @JsonKey(name: 'profile_pic')  String? profilePic, @JsonKey(name: 'industry')  String? industry, @JsonKey(name: 'current_role')  String? currentRole, @JsonKey(name: 'experience_years')@_StringConverter()  String? experienceYears, @JsonKey(name: 'distance_km')@_DoubleConverter()  double? distanceKm, @JsonKey(name: 'nexspaces')@_IntConverter()  int? nexspaces, @JsonKey(name: 'profile_views')@_IntConverter()  int? profileViews, @JsonKey(name: 'response_rate')@_IntConverter()  int? responseRate, @JsonKey(name: 'is_premium')@_IntConverter()  int? isPremium, @JsonKey(name: 'latitude')@_DoubleConverter()  double? latitude, @JsonKey(name: 'longitude')@_DoubleConverter()  double? longitude, @JsonKey(name: 'profile_bio')  String? profileBio, @JsonKey(name: 'note')  String? note, @JsonKey(name: 'connection_status')  String? connectionStatus, @JsonKey(name: 'can_chat')@_IntConverter()  int? canChat)  $default,) {final _that = this;
switch (_that) {
case _BrowseUser():
return $default(_that.profileId,_that.name,_that.profilePic,_that.industry,_that.currentRole,_that.experienceYears,_that.distanceKm,_that.nexspaces,_that.profileViews,_that.responseRate,_that.isPremium,_that.latitude,_that.longitude,_that.profileBio,_that.note,_that.connectionStatus,_that.canChat);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'profile_id')@_IntConverter()  int? profileId, @JsonKey(name: 'name')  String? name, @JsonKey(name: 'profile_pic')  String? profilePic, @JsonKey(name: 'industry')  String? industry, @JsonKey(name: 'current_role')  String? currentRole, @JsonKey(name: 'experience_years')@_StringConverter()  String? experienceYears, @JsonKey(name: 'distance_km')@_DoubleConverter()  double? distanceKm, @JsonKey(name: 'nexspaces')@_IntConverter()  int? nexspaces, @JsonKey(name: 'profile_views')@_IntConverter()  int? profileViews, @JsonKey(name: 'response_rate')@_IntConverter()  int? responseRate, @JsonKey(name: 'is_premium')@_IntConverter()  int? isPremium, @JsonKey(name: 'latitude')@_DoubleConverter()  double? latitude, @JsonKey(name: 'longitude')@_DoubleConverter()  double? longitude, @JsonKey(name: 'profile_bio')  String? profileBio, @JsonKey(name: 'note')  String? note, @JsonKey(name: 'connection_status')  String? connectionStatus, @JsonKey(name: 'can_chat')@_IntConverter()  int? canChat)?  $default,) {final _that = this;
switch (_that) {
case _BrowseUser() when $default != null:
return $default(_that.profileId,_that.name,_that.profilePic,_that.industry,_that.currentRole,_that.experienceYears,_that.distanceKm,_that.nexspaces,_that.profileViews,_that.responseRate,_that.isPremium,_that.latitude,_that.longitude,_that.profileBio,_that.note,_that.connectionStatus,_that.canChat);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BrowseUser extends BrowseUser {
  const _BrowseUser({@JsonKey(name: 'profile_id')@_IntConverter() this.profileId, @JsonKey(name: 'name') this.name, @JsonKey(name: 'profile_pic') this.profilePic, @JsonKey(name: 'industry') this.industry, @JsonKey(name: 'current_role') this.currentRole, @JsonKey(name: 'experience_years')@_StringConverter() this.experienceYears, @JsonKey(name: 'distance_km')@_DoubleConverter() this.distanceKm, @JsonKey(name: 'nexspaces')@_IntConverter() this.nexspaces, @JsonKey(name: 'profile_views')@_IntConverter() this.profileViews, @JsonKey(name: 'response_rate')@_IntConverter() this.responseRate, @JsonKey(name: 'is_premium')@_IntConverter() this.isPremium, @JsonKey(name: 'latitude')@_DoubleConverter() this.latitude, @JsonKey(name: 'longitude')@_DoubleConverter() this.longitude, @JsonKey(name: 'profile_bio') this.profileBio, @JsonKey(name: 'note') this.note, @JsonKey(name: 'connection_status') this.connectionStatus, @JsonKey(name: 'can_chat')@_IntConverter() this.canChat}): super._();
  factory _BrowseUser.fromJson(Map<String, dynamic> json) => _$BrowseUserFromJson(json);

@override@JsonKey(name: 'profile_id')@_IntConverter() final  int? profileId;
@override@JsonKey(name: 'name') final  String? name;
@override@JsonKey(name: 'profile_pic') final  String? profilePic;
@override@JsonKey(name: 'industry') final  String? industry;
@override@JsonKey(name: 'current_role') final  String? currentRole;
@override@JsonKey(name: 'experience_years')@_StringConverter() final  String? experienceYears;
@override@JsonKey(name: 'distance_km')@_DoubleConverter() final  double? distanceKm;
@override@JsonKey(name: 'nexspaces')@_IntConverter() final  int? nexspaces;
@override@JsonKey(name: 'profile_views')@_IntConverter() final  int? profileViews;
@override@JsonKey(name: 'response_rate')@_IntConverter() final  int? responseRate;
@override@JsonKey(name: 'is_premium')@_IntConverter() final  int? isPremium;
@override@JsonKey(name: 'latitude')@_DoubleConverter() final  double? latitude;
@override@JsonKey(name: 'longitude')@_DoubleConverter() final  double? longitude;
@override@JsonKey(name: 'profile_bio') final  String? profileBio;
@override@JsonKey(name: 'note') final  String? note;
@override@JsonKey(name: 'connection_status') final  String? connectionStatus;
@override@JsonKey(name: 'can_chat')@_IntConverter() final  int? canChat;

/// Create a copy of BrowseUser
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BrowseUserCopyWith<_BrowseUser> get copyWith => __$BrowseUserCopyWithImpl<_BrowseUser>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BrowseUserToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BrowseUser&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.name, name) || other.name == name)&&(identical(other.profilePic, profilePic) || other.profilePic == profilePic)&&(identical(other.industry, industry) || other.industry == industry)&&(identical(other.currentRole, currentRole) || other.currentRole == currentRole)&&(identical(other.experienceYears, experienceYears) || other.experienceYears == experienceYears)&&(identical(other.distanceKm, distanceKm) || other.distanceKm == distanceKm)&&(identical(other.nexspaces, nexspaces) || other.nexspaces == nexspaces)&&(identical(other.profileViews, profileViews) || other.profileViews == profileViews)&&(identical(other.responseRate, responseRate) || other.responseRate == responseRate)&&(identical(other.isPremium, isPremium) || other.isPremium == isPremium)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.profileBio, profileBio) || other.profileBio == profileBio)&&(identical(other.note, note) || other.note == note)&&(identical(other.connectionStatus, connectionStatus) || other.connectionStatus == connectionStatus)&&(identical(other.canChat, canChat) || other.canChat == canChat));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,profileId,name,profilePic,industry,currentRole,experienceYears,distanceKm,nexspaces,profileViews,responseRate,isPremium,latitude,longitude,profileBio,note,connectionStatus,canChat);

@override
String toString() {
  return 'BrowseUser(profileId: $profileId, name: $name, profilePic: $profilePic, industry: $industry, currentRole: $currentRole, experienceYears: $experienceYears, distanceKm: $distanceKm, nexspaces: $nexspaces, profileViews: $profileViews, responseRate: $responseRate, isPremium: $isPremium, latitude: $latitude, longitude: $longitude, profileBio: $profileBio, note: $note, connectionStatus: $connectionStatus, canChat: $canChat)';
}


}

/// @nodoc
abstract mixin class _$BrowseUserCopyWith<$Res> implements $BrowseUserCopyWith<$Res> {
  factory _$BrowseUserCopyWith(_BrowseUser value, $Res Function(_BrowseUser) _then) = __$BrowseUserCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'profile_id')@_IntConverter() int? profileId,@JsonKey(name: 'name') String? name,@JsonKey(name: 'profile_pic') String? profilePic,@JsonKey(name: 'industry') String? industry,@JsonKey(name: 'current_role') String? currentRole,@JsonKey(name: 'experience_years')@_StringConverter() String? experienceYears,@JsonKey(name: 'distance_km')@_DoubleConverter() double? distanceKm,@JsonKey(name: 'nexspaces')@_IntConverter() int? nexspaces,@JsonKey(name: 'profile_views')@_IntConverter() int? profileViews,@JsonKey(name: 'response_rate')@_IntConverter() int? responseRate,@JsonKey(name: 'is_premium')@_IntConverter() int? isPremium,@JsonKey(name: 'latitude')@_DoubleConverter() double? latitude,@JsonKey(name: 'longitude')@_DoubleConverter() double? longitude,@JsonKey(name: 'profile_bio') String? profileBio,@JsonKey(name: 'note') String? note,@JsonKey(name: 'connection_status') String? connectionStatus,@JsonKey(name: 'can_chat')@_IntConverter() int? canChat
});




}
/// @nodoc
class __$BrowseUserCopyWithImpl<$Res>
    implements _$BrowseUserCopyWith<$Res> {
  __$BrowseUserCopyWithImpl(this._self, this._then);

  final _BrowseUser _self;
  final $Res Function(_BrowseUser) _then;

/// Create a copy of BrowseUser
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? profileId = freezed,Object? name = freezed,Object? profilePic = freezed,Object? industry = freezed,Object? currentRole = freezed,Object? experienceYears = freezed,Object? distanceKm = freezed,Object? nexspaces = freezed,Object? profileViews = freezed,Object? responseRate = freezed,Object? isPremium = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? profileBio = freezed,Object? note = freezed,Object? connectionStatus = freezed,Object? canChat = freezed,}) {
  return _then(_BrowseUser(
profileId: freezed == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,profilePic: freezed == profilePic ? _self.profilePic : profilePic // ignore: cast_nullable_to_non_nullable
as String?,industry: freezed == industry ? _self.industry : industry // ignore: cast_nullable_to_non_nullable
as String?,currentRole: freezed == currentRole ? _self.currentRole : currentRole // ignore: cast_nullable_to_non_nullable
as String?,experienceYears: freezed == experienceYears ? _self.experienceYears : experienceYears // ignore: cast_nullable_to_non_nullable
as String?,distanceKm: freezed == distanceKm ? _self.distanceKm : distanceKm // ignore: cast_nullable_to_non_nullable
as double?,nexspaces: freezed == nexspaces ? _self.nexspaces : nexspaces // ignore: cast_nullable_to_non_nullable
as int?,profileViews: freezed == profileViews ? _self.profileViews : profileViews // ignore: cast_nullable_to_non_nullable
as int?,responseRate: freezed == responseRate ? _self.responseRate : responseRate // ignore: cast_nullable_to_non_nullable
as int?,isPremium: freezed == isPremium ? _self.isPremium : isPremium // ignore: cast_nullable_to_non_nullable
as int?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,profileBio: freezed == profileBio ? _self.profileBio : profileBio // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,connectionStatus: freezed == connectionStatus ? _self.connectionStatus : connectionStatus // ignore: cast_nullable_to_non_nullable
as String?,canChat: freezed == canChat ? _self.canChat : canChat // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
