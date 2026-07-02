// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserModel {

@JsonKey(name: 'ResponseCode')@_IntConverter() int? get responseCode;@JsonKey(name: 'Result') bool? get result;@JsonKey(name: 'ResponseMsg') String? get responseMsg;@JsonKey(name: 'currency') String? get currency;@JsonKey(name: 'UserLogin') UserDataModel? get userLogin;
/// Create a copy of UserModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserModelCopyWith<UserModel> get copyWith => _$UserModelCopyWithImpl<UserModel>(this as UserModel, _$identity);

  /// Serializes this UserModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserModel&&(identical(other.responseCode, responseCode) || other.responseCode == responseCode)&&(identical(other.result, result) || other.result == result)&&(identical(other.responseMsg, responseMsg) || other.responseMsg == responseMsg)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.userLogin, userLogin) || other.userLogin == userLogin));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,responseCode,result,responseMsg,currency,userLogin);

@override
String toString() {
  return 'UserModel(responseCode: $responseCode, result: $result, responseMsg: $responseMsg, currency: $currency, userLogin: $userLogin)';
}


}

/// @nodoc
abstract mixin class $UserModelCopyWith<$Res>  {
  factory $UserModelCopyWith(UserModel value, $Res Function(UserModel) _then) = _$UserModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'ResponseCode')@_IntConverter() int? responseCode,@JsonKey(name: 'Result') bool? result,@JsonKey(name: 'ResponseMsg') String? responseMsg,@JsonKey(name: 'currency') String? currency,@JsonKey(name: 'UserLogin') UserDataModel? userLogin
});


$UserDataModelCopyWith<$Res>? get userLogin;

}
/// @nodoc
class _$UserModelCopyWithImpl<$Res>
    implements $UserModelCopyWith<$Res> {
  _$UserModelCopyWithImpl(this._self, this._then);

  final UserModel _self;
  final $Res Function(UserModel) _then;

/// Create a copy of UserModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? responseCode = freezed,Object? result = freezed,Object? responseMsg = freezed,Object? currency = freezed,Object? userLogin = freezed,}) {
  return _then(_self.copyWith(
responseCode: freezed == responseCode ? _self.responseCode : responseCode // ignore: cast_nullable_to_non_nullable
as int?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as bool?,responseMsg: freezed == responseMsg ? _self.responseMsg : responseMsg // ignore: cast_nullable_to_non_nullable
as String?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,userLogin: freezed == userLogin ? _self.userLogin : userLogin // ignore: cast_nullable_to_non_nullable
as UserDataModel?,
  ));
}
/// Create a copy of UserModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserDataModelCopyWith<$Res>? get userLogin {
    if (_self.userLogin == null) {
    return null;
  }

  return $UserDataModelCopyWith<$Res>(_self.userLogin!, (value) {
    return _then(_self.copyWith(userLogin: value));
  });
}
}


/// Adds pattern-matching-related methods to [UserModel].
extension UserModelPatterns on UserModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserModel value)  $default,){
final _that = this;
switch (_that) {
case _UserModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserModel value)?  $default,){
final _that = this;
switch (_that) {
case _UserModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'ResponseCode')@_IntConverter()  int? responseCode, @JsonKey(name: 'Result')  bool? result, @JsonKey(name: 'ResponseMsg')  String? responseMsg, @JsonKey(name: 'currency')  String? currency, @JsonKey(name: 'UserLogin')  UserDataModel? userLogin)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserModel() when $default != null:
return $default(_that.responseCode,_that.result,_that.responseMsg,_that.currency,_that.userLogin);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'ResponseCode')@_IntConverter()  int? responseCode, @JsonKey(name: 'Result')  bool? result, @JsonKey(name: 'ResponseMsg')  String? responseMsg, @JsonKey(name: 'currency')  String? currency, @JsonKey(name: 'UserLogin')  UserDataModel? userLogin)  $default,) {final _that = this;
switch (_that) {
case _UserModel():
return $default(_that.responseCode,_that.result,_that.responseMsg,_that.currency,_that.userLogin);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'ResponseCode')@_IntConverter()  int? responseCode, @JsonKey(name: 'Result')  bool? result, @JsonKey(name: 'ResponseMsg')  String? responseMsg, @JsonKey(name: 'currency')  String? currency, @JsonKey(name: 'UserLogin')  UserDataModel? userLogin)?  $default,) {final _that = this;
switch (_that) {
case _UserModel() when $default != null:
return $default(_that.responseCode,_that.result,_that.responseMsg,_that.currency,_that.userLogin);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserModel implements UserModel {
  const _UserModel({@JsonKey(name: 'ResponseCode')@_IntConverter() this.responseCode, @JsonKey(name: 'Result') this.result, @JsonKey(name: 'ResponseMsg') this.responseMsg, @JsonKey(name: 'currency') this.currency, @JsonKey(name: 'UserLogin') this.userLogin});
  factory _UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);

@override@JsonKey(name: 'ResponseCode')@_IntConverter() final  int? responseCode;
@override@JsonKey(name: 'Result') final  bool? result;
@override@JsonKey(name: 'ResponseMsg') final  String? responseMsg;
@override@JsonKey(name: 'currency') final  String? currency;
@override@JsonKey(name: 'UserLogin') final  UserDataModel? userLogin;

/// Create a copy of UserModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserModelCopyWith<_UserModel> get copyWith => __$UserModelCopyWithImpl<_UserModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserModel&&(identical(other.responseCode, responseCode) || other.responseCode == responseCode)&&(identical(other.result, result) || other.result == result)&&(identical(other.responseMsg, responseMsg) || other.responseMsg == responseMsg)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.userLogin, userLogin) || other.userLogin == userLogin));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,responseCode,result,responseMsg,currency,userLogin);

@override
String toString() {
  return 'UserModel(responseCode: $responseCode, result: $result, responseMsg: $responseMsg, currency: $currency, userLogin: $userLogin)';
}


}

/// @nodoc
abstract mixin class _$UserModelCopyWith<$Res> implements $UserModelCopyWith<$Res> {
  factory _$UserModelCopyWith(_UserModel value, $Res Function(_UserModel) _then) = __$UserModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'ResponseCode')@_IntConverter() int? responseCode,@JsonKey(name: 'Result') bool? result,@JsonKey(name: 'ResponseMsg') String? responseMsg,@JsonKey(name: 'currency') String? currency,@JsonKey(name: 'UserLogin') UserDataModel? userLogin
});


@override $UserDataModelCopyWith<$Res>? get userLogin;

}
/// @nodoc
class __$UserModelCopyWithImpl<$Res>
    implements _$UserModelCopyWith<$Res> {
  __$UserModelCopyWithImpl(this._self, this._then);

  final _UserModel _self;
  final $Res Function(_UserModel) _then;

/// Create a copy of UserModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? responseCode = freezed,Object? result = freezed,Object? responseMsg = freezed,Object? currency = freezed,Object? userLogin = freezed,}) {
  return _then(_UserModel(
responseCode: freezed == responseCode ? _self.responseCode : responseCode // ignore: cast_nullable_to_non_nullable
as int?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as bool?,responseMsg: freezed == responseMsg ? _self.responseMsg : responseMsg // ignore: cast_nullable_to_non_nullable
as String?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,userLogin: freezed == userLogin ? _self.userLogin : userLogin // ignore: cast_nullable_to_non_nullable
as UserDataModel?,
  ));
}

/// Create a copy of UserModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserDataModelCopyWith<$Res>? get userLogin {
    if (_self.userLogin == null) {
    return null;
  }

  return $UserDataModelCopyWith<$Res>(_self.userLogin!, (value) {
    return _then(_self.copyWith(userLogin: value));
  });
}
}


/// @nodoc
mixin _$UserDataModel {

@JsonKey(name: 'id')@_IntConverter() int? get id;@JsonKey(name: 'name') String? get name;@JsonKey(name: 'email') String? get email;@JsonKey(name: 'mobile') String? get mobile;@JsonKey(name: 'profile_pic') String? get profilePic;@JsonKey(name: 'gender') String? get gender;@JsonKey(name: 'dob') String? get dob;@JsonKey(name: 'bio') String? get bio;@JsonKey(name: 'latitude')@_DoubleConverter() double? get latitude;@JsonKey(name: 'longitude')@_DoubleConverter() double? get longitude;@JsonKey(name: 'country') String? get country;@JsonKey(name: 'city') String? get city;@JsonKey(name: 'status')@_IntConverter() int? get status;@JsonKey(name: 'is_verify')@_IntConverter() int? get isVerify;@JsonKey(name: 'is_subscribe')@_IntConverter() int? get isSubscribe;@JsonKey(name: 'is_fake')@_IntConverter() int? get isFake;@JsonKey(name: 'plan_id')@_IntConverter() int? get planId;@JsonKey(name: 'plan_start_date') String? get planStartDate;@JsonKey(name: 'plan_end_date') String? get planEndDate;@JsonKey(name: 'current_role') String? get currentRole;@JsonKey(name: 'industry') String? get industry;@JsonKey(name: 'experience_years') String? get experienceYears;@JsonKey(name: 'company_type') String? get companyType;@JsonKey(name: 'company_name') String? get companyName;@JsonKey(name: 'skills')@_NullableJsonListConverter() List<String>? get skills;@JsonKey(name: 'looking_for')@_NullableJsonListConverter() List<String>? get lookingFor;@JsonKey(name: 'interest')@_NullableJsonListConverter() List<String>? get interest;@JsonKey(name: 'language')@_NullableJsonListConverter() List<String>? get language;@JsonKey(name: 'religion') String? get religion;@JsonKey(name: 'relation_goal') String? get relationGoal;@JsonKey(name: 'search_preference') String? get searchPreference;@JsonKey(name: 'radius') String? get radius;@JsonKey(name: 'other_pic')@_NullableJsonListConverter() List<String>? get otherPic;@JsonKey(name: 'identity_picture') String? get identityPicture;@JsonKey(name: 'refer_by') String? get referBy;@JsonKey(name: 'social_id') String? get socialId;@JsonKey(name: 'login_type') String? get loginType;@JsonKey(name: 'help_topics') String? get helpTopics;@JsonKey(name: 'ccode') String? get ccode;@JsonKey(name: 'password') String? get password;@JsonKey(name: 'instagram_url') String? get instagramUrl;@JsonKey(name: 'facebook_url') String? get facebookUrl;@JsonKey(name: 'linkedin_url') String? get linkedinUrl;@JsonKey(name: 'nexspaces')@_IntConverter() int? get nexspaces;@JsonKey(name: 'profile_views')@_IntConverter() int? get profileViews;@JsonKey(name: 'response_rate')@_DoubleConverter() double? get responseRate;@JsonKey(name: 'wallet')@_DoubleConverter() double? get wallet;@JsonKey(name: 'coin')@_IntConverter() int? get coin;@JsonKey(name: 'show_age')@_IntConverter() int? get showAge;@JsonKey(name: 'show_distance')@_IntConverter() int? get showDistance;@JsonKey(name: 'online_status')@_IntConverter() int? get onlineStatus;@JsonKey(name: 'can_chat')@_IntConverter() int? get canChat;@JsonKey(name: 'last_seen') String? get lastSeen;@JsonKey(name: 'created_at') String? get createdAt;@JsonKey(name: 'updated_at') String? get updatedAt;
/// Create a copy of UserDataModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserDataModelCopyWith<UserDataModel> get copyWith => _$UserDataModelCopyWithImpl<UserDataModel>(this as UserDataModel, _$identity);

  /// Serializes this UserDataModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserDataModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email)&&(identical(other.mobile, mobile) || other.mobile == mobile)&&(identical(other.profilePic, profilePic) || other.profilePic == profilePic)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.dob, dob) || other.dob == dob)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.country, country) || other.country == country)&&(identical(other.city, city) || other.city == city)&&(identical(other.status, status) || other.status == status)&&(identical(other.isVerify, isVerify) || other.isVerify == isVerify)&&(identical(other.isSubscribe, isSubscribe) || other.isSubscribe == isSubscribe)&&(identical(other.isFake, isFake) || other.isFake == isFake)&&(identical(other.planId, planId) || other.planId == planId)&&(identical(other.planStartDate, planStartDate) || other.planStartDate == planStartDate)&&(identical(other.planEndDate, planEndDate) || other.planEndDate == planEndDate)&&(identical(other.currentRole, currentRole) || other.currentRole == currentRole)&&(identical(other.industry, industry) || other.industry == industry)&&(identical(other.experienceYears, experienceYears) || other.experienceYears == experienceYears)&&(identical(other.companyType, companyType) || other.companyType == companyType)&&(identical(other.companyName, companyName) || other.companyName == companyName)&&const DeepCollectionEquality().equals(other.skills, skills)&&const DeepCollectionEquality().equals(other.lookingFor, lookingFor)&&const DeepCollectionEquality().equals(other.interest, interest)&&const DeepCollectionEquality().equals(other.language, language)&&(identical(other.religion, religion) || other.religion == religion)&&(identical(other.relationGoal, relationGoal) || other.relationGoal == relationGoal)&&(identical(other.searchPreference, searchPreference) || other.searchPreference == searchPreference)&&(identical(other.radius, radius) || other.radius == radius)&&const DeepCollectionEquality().equals(other.otherPic, otherPic)&&(identical(other.identityPicture, identityPicture) || other.identityPicture == identityPicture)&&(identical(other.referBy, referBy) || other.referBy == referBy)&&(identical(other.socialId, socialId) || other.socialId == socialId)&&(identical(other.loginType, loginType) || other.loginType == loginType)&&(identical(other.helpTopics, helpTopics) || other.helpTopics == helpTopics)&&(identical(other.ccode, ccode) || other.ccode == ccode)&&(identical(other.password, password) || other.password == password)&&(identical(other.instagramUrl, instagramUrl) || other.instagramUrl == instagramUrl)&&(identical(other.facebookUrl, facebookUrl) || other.facebookUrl == facebookUrl)&&(identical(other.linkedinUrl, linkedinUrl) || other.linkedinUrl == linkedinUrl)&&(identical(other.nexspaces, nexspaces) || other.nexspaces == nexspaces)&&(identical(other.profileViews, profileViews) || other.profileViews == profileViews)&&(identical(other.responseRate, responseRate) || other.responseRate == responseRate)&&(identical(other.wallet, wallet) || other.wallet == wallet)&&(identical(other.coin, coin) || other.coin == coin)&&(identical(other.showAge, showAge) || other.showAge == showAge)&&(identical(other.showDistance, showDistance) || other.showDistance == showDistance)&&(identical(other.onlineStatus, onlineStatus) || other.onlineStatus == onlineStatus)&&(identical(other.canChat, canChat) || other.canChat == canChat)&&(identical(other.lastSeen, lastSeen) || other.lastSeen == lastSeen)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,name,email,mobile,profilePic,gender,dob,bio,latitude,longitude,country,city,status,isVerify,isSubscribe,isFake,planId,planStartDate,planEndDate,currentRole,industry,experienceYears,companyType,companyName,const DeepCollectionEquality().hash(skills),const DeepCollectionEquality().hash(lookingFor),const DeepCollectionEquality().hash(interest),const DeepCollectionEquality().hash(language),religion,relationGoal,searchPreference,radius,const DeepCollectionEquality().hash(otherPic),identityPicture,referBy,socialId,loginType,helpTopics,ccode,password,instagramUrl,facebookUrl,linkedinUrl,nexspaces,profileViews,responseRate,wallet,coin,showAge,showDistance,onlineStatus,canChat,lastSeen,createdAt,updatedAt]);

@override
String toString() {
  return 'UserDataModel(id: $id, name: $name, email: $email, mobile: $mobile, profilePic: $profilePic, gender: $gender, dob: $dob, bio: $bio, latitude: $latitude, longitude: $longitude, country: $country, city: $city, status: $status, isVerify: $isVerify, isSubscribe: $isSubscribe, isFake: $isFake, planId: $planId, planStartDate: $planStartDate, planEndDate: $planEndDate, currentRole: $currentRole, industry: $industry, experienceYears: $experienceYears, companyType: $companyType, companyName: $companyName, skills: $skills, lookingFor: $lookingFor, interest: $interest, language: $language, religion: $religion, relationGoal: $relationGoal, searchPreference: $searchPreference, radius: $radius, otherPic: $otherPic, identityPicture: $identityPicture, referBy: $referBy, socialId: $socialId, loginType: $loginType, helpTopics: $helpTopics, ccode: $ccode, password: $password, instagramUrl: $instagramUrl, facebookUrl: $facebookUrl, linkedinUrl: $linkedinUrl, nexspaces: $nexspaces, profileViews: $profileViews, responseRate: $responseRate, wallet: $wallet, coin: $coin, showAge: $showAge, showDistance: $showDistance, onlineStatus: $onlineStatus, canChat: $canChat, lastSeen: $lastSeen, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $UserDataModelCopyWith<$Res>  {
  factory $UserDataModelCopyWith(UserDataModel value, $Res Function(UserDataModel) _then) = _$UserDataModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'id')@_IntConverter() int? id,@JsonKey(name: 'name') String? name,@JsonKey(name: 'email') String? email,@JsonKey(name: 'mobile') String? mobile,@JsonKey(name: 'profile_pic') String? profilePic,@JsonKey(name: 'gender') String? gender,@JsonKey(name: 'dob') String? dob,@JsonKey(name: 'bio') String? bio,@JsonKey(name: 'latitude')@_DoubleConverter() double? latitude,@JsonKey(name: 'longitude')@_DoubleConverter() double? longitude,@JsonKey(name: 'country') String? country,@JsonKey(name: 'city') String? city,@JsonKey(name: 'status')@_IntConverter() int? status,@JsonKey(name: 'is_verify')@_IntConverter() int? isVerify,@JsonKey(name: 'is_subscribe')@_IntConverter() int? isSubscribe,@JsonKey(name: 'is_fake')@_IntConverter() int? isFake,@JsonKey(name: 'plan_id')@_IntConverter() int? planId,@JsonKey(name: 'plan_start_date') String? planStartDate,@JsonKey(name: 'plan_end_date') String? planEndDate,@JsonKey(name: 'current_role') String? currentRole,@JsonKey(name: 'industry') String? industry,@JsonKey(name: 'experience_years') String? experienceYears,@JsonKey(name: 'company_type') String? companyType,@JsonKey(name: 'company_name') String? companyName,@JsonKey(name: 'skills')@_NullableJsonListConverter() List<String>? skills,@JsonKey(name: 'looking_for')@_NullableJsonListConverter() List<String>? lookingFor,@JsonKey(name: 'interest')@_NullableJsonListConverter() List<String>? interest,@JsonKey(name: 'language')@_NullableJsonListConverter() List<String>? language,@JsonKey(name: 'religion') String? religion,@JsonKey(name: 'relation_goal') String? relationGoal,@JsonKey(name: 'search_preference') String? searchPreference,@JsonKey(name: 'radius') String? radius,@JsonKey(name: 'other_pic')@_NullableJsonListConverter() List<String>? otherPic,@JsonKey(name: 'identity_picture') String? identityPicture,@JsonKey(name: 'refer_by') String? referBy,@JsonKey(name: 'social_id') String? socialId,@JsonKey(name: 'login_type') String? loginType,@JsonKey(name: 'help_topics') String? helpTopics,@JsonKey(name: 'ccode') String? ccode,@JsonKey(name: 'password') String? password,@JsonKey(name: 'instagram_url') String? instagramUrl,@JsonKey(name: 'facebook_url') String? facebookUrl,@JsonKey(name: 'linkedin_url') String? linkedinUrl,@JsonKey(name: 'nexspaces')@_IntConverter() int? nexspaces,@JsonKey(name: 'profile_views')@_IntConverter() int? profileViews,@JsonKey(name: 'response_rate')@_DoubleConverter() double? responseRate,@JsonKey(name: 'wallet')@_DoubleConverter() double? wallet,@JsonKey(name: 'coin')@_IntConverter() int? coin,@JsonKey(name: 'show_age')@_IntConverter() int? showAge,@JsonKey(name: 'show_distance')@_IntConverter() int? showDistance,@JsonKey(name: 'online_status')@_IntConverter() int? onlineStatus,@JsonKey(name: 'can_chat')@_IntConverter() int? canChat,@JsonKey(name: 'last_seen') String? lastSeen,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt
});




}
/// @nodoc
class _$UserDataModelCopyWithImpl<$Res>
    implements $UserDataModelCopyWith<$Res> {
  _$UserDataModelCopyWithImpl(this._self, this._then);

  final UserDataModel _self;
  final $Res Function(UserDataModel) _then;

/// Create a copy of UserDataModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,Object? email = freezed,Object? mobile = freezed,Object? profilePic = freezed,Object? gender = freezed,Object? dob = freezed,Object? bio = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? country = freezed,Object? city = freezed,Object? status = freezed,Object? isVerify = freezed,Object? isSubscribe = freezed,Object? isFake = freezed,Object? planId = freezed,Object? planStartDate = freezed,Object? planEndDate = freezed,Object? currentRole = freezed,Object? industry = freezed,Object? experienceYears = freezed,Object? companyType = freezed,Object? companyName = freezed,Object? skills = freezed,Object? lookingFor = freezed,Object? interest = freezed,Object? language = freezed,Object? religion = freezed,Object? relationGoal = freezed,Object? searchPreference = freezed,Object? radius = freezed,Object? otherPic = freezed,Object? identityPicture = freezed,Object? referBy = freezed,Object? socialId = freezed,Object? loginType = freezed,Object? helpTopics = freezed,Object? ccode = freezed,Object? password = freezed,Object? instagramUrl = freezed,Object? facebookUrl = freezed,Object? linkedinUrl = freezed,Object? nexspaces = freezed,Object? profileViews = freezed,Object? responseRate = freezed,Object? wallet = freezed,Object? coin = freezed,Object? showAge = freezed,Object? showDistance = freezed,Object? onlineStatus = freezed,Object? canChat = freezed,Object? lastSeen = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,mobile: freezed == mobile ? _self.mobile : mobile // ignore: cast_nullable_to_non_nullable
as String?,profilePic: freezed == profilePic ? _self.profilePic : profilePic // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,dob: freezed == dob ? _self.dob : dob // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as int?,isVerify: freezed == isVerify ? _self.isVerify : isVerify // ignore: cast_nullable_to_non_nullable
as int?,isSubscribe: freezed == isSubscribe ? _self.isSubscribe : isSubscribe // ignore: cast_nullable_to_non_nullable
as int?,isFake: freezed == isFake ? _self.isFake : isFake // ignore: cast_nullable_to_non_nullable
as int?,planId: freezed == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as int?,planStartDate: freezed == planStartDate ? _self.planStartDate : planStartDate // ignore: cast_nullable_to_non_nullable
as String?,planEndDate: freezed == planEndDate ? _self.planEndDate : planEndDate // ignore: cast_nullable_to_non_nullable
as String?,currentRole: freezed == currentRole ? _self.currentRole : currentRole // ignore: cast_nullable_to_non_nullable
as String?,industry: freezed == industry ? _self.industry : industry // ignore: cast_nullable_to_non_nullable
as String?,experienceYears: freezed == experienceYears ? _self.experienceYears : experienceYears // ignore: cast_nullable_to_non_nullable
as String?,companyType: freezed == companyType ? _self.companyType : companyType // ignore: cast_nullable_to_non_nullable
as String?,companyName: freezed == companyName ? _self.companyName : companyName // ignore: cast_nullable_to_non_nullable
as String?,skills: freezed == skills ? _self.skills : skills // ignore: cast_nullable_to_non_nullable
as List<String>?,lookingFor: freezed == lookingFor ? _self.lookingFor : lookingFor // ignore: cast_nullable_to_non_nullable
as List<String>?,interest: freezed == interest ? _self.interest : interest // ignore: cast_nullable_to_non_nullable
as List<String>?,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as List<String>?,religion: freezed == religion ? _self.religion : religion // ignore: cast_nullable_to_non_nullable
as String?,relationGoal: freezed == relationGoal ? _self.relationGoal : relationGoal // ignore: cast_nullable_to_non_nullable
as String?,searchPreference: freezed == searchPreference ? _self.searchPreference : searchPreference // ignore: cast_nullable_to_non_nullable
as String?,radius: freezed == radius ? _self.radius : radius // ignore: cast_nullable_to_non_nullable
as String?,otherPic: freezed == otherPic ? _self.otherPic : otherPic // ignore: cast_nullable_to_non_nullable
as List<String>?,identityPicture: freezed == identityPicture ? _self.identityPicture : identityPicture // ignore: cast_nullable_to_non_nullable
as String?,referBy: freezed == referBy ? _self.referBy : referBy // ignore: cast_nullable_to_non_nullable
as String?,socialId: freezed == socialId ? _self.socialId : socialId // ignore: cast_nullable_to_non_nullable
as String?,loginType: freezed == loginType ? _self.loginType : loginType // ignore: cast_nullable_to_non_nullable
as String?,helpTopics: freezed == helpTopics ? _self.helpTopics : helpTopics // ignore: cast_nullable_to_non_nullable
as String?,ccode: freezed == ccode ? _self.ccode : ccode // ignore: cast_nullable_to_non_nullable
as String?,password: freezed == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String?,instagramUrl: freezed == instagramUrl ? _self.instagramUrl : instagramUrl // ignore: cast_nullable_to_non_nullable
as String?,facebookUrl: freezed == facebookUrl ? _self.facebookUrl : facebookUrl // ignore: cast_nullable_to_non_nullable
as String?,linkedinUrl: freezed == linkedinUrl ? _self.linkedinUrl : linkedinUrl // ignore: cast_nullable_to_non_nullable
as String?,nexspaces: freezed == nexspaces ? _self.nexspaces : nexspaces // ignore: cast_nullable_to_non_nullable
as int?,profileViews: freezed == profileViews ? _self.profileViews : profileViews // ignore: cast_nullable_to_non_nullable
as int?,responseRate: freezed == responseRate ? _self.responseRate : responseRate // ignore: cast_nullable_to_non_nullable
as double?,wallet: freezed == wallet ? _self.wallet : wallet // ignore: cast_nullable_to_non_nullable
as double?,coin: freezed == coin ? _self.coin : coin // ignore: cast_nullable_to_non_nullable
as int?,showAge: freezed == showAge ? _self.showAge : showAge // ignore: cast_nullable_to_non_nullable
as int?,showDistance: freezed == showDistance ? _self.showDistance : showDistance // ignore: cast_nullable_to_non_nullable
as int?,onlineStatus: freezed == onlineStatus ? _self.onlineStatus : onlineStatus // ignore: cast_nullable_to_non_nullable
as int?,canChat: freezed == canChat ? _self.canChat : canChat // ignore: cast_nullable_to_non_nullable
as int?,lastSeen: freezed == lastSeen ? _self.lastSeen : lastSeen // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UserDataModel].
extension UserDataModelPatterns on UserDataModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserDataModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserDataModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserDataModel value)  $default,){
final _that = this;
switch (_that) {
case _UserDataModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserDataModel value)?  $default,){
final _that = this;
switch (_that) {
case _UserDataModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')@_IntConverter()  int? id, @JsonKey(name: 'name')  String? name, @JsonKey(name: 'email')  String? email, @JsonKey(name: 'mobile')  String? mobile, @JsonKey(name: 'profile_pic')  String? profilePic, @JsonKey(name: 'gender')  String? gender, @JsonKey(name: 'dob')  String? dob, @JsonKey(name: 'bio')  String? bio, @JsonKey(name: 'latitude')@_DoubleConverter()  double? latitude, @JsonKey(name: 'longitude')@_DoubleConverter()  double? longitude, @JsonKey(name: 'country')  String? country, @JsonKey(name: 'city')  String? city, @JsonKey(name: 'status')@_IntConverter()  int? status, @JsonKey(name: 'is_verify')@_IntConverter()  int? isVerify, @JsonKey(name: 'is_subscribe')@_IntConverter()  int? isSubscribe, @JsonKey(name: 'is_fake')@_IntConverter()  int? isFake, @JsonKey(name: 'plan_id')@_IntConverter()  int? planId, @JsonKey(name: 'plan_start_date')  String? planStartDate, @JsonKey(name: 'plan_end_date')  String? planEndDate, @JsonKey(name: 'current_role')  String? currentRole, @JsonKey(name: 'industry')  String? industry, @JsonKey(name: 'experience_years')  String? experienceYears, @JsonKey(name: 'company_type')  String? companyType, @JsonKey(name: 'company_name')  String? companyName, @JsonKey(name: 'skills')@_NullableJsonListConverter()  List<String>? skills, @JsonKey(name: 'looking_for')@_NullableJsonListConverter()  List<String>? lookingFor, @JsonKey(name: 'interest')@_NullableJsonListConverter()  List<String>? interest, @JsonKey(name: 'language')@_NullableJsonListConverter()  List<String>? language, @JsonKey(name: 'religion')  String? religion, @JsonKey(name: 'relation_goal')  String? relationGoal, @JsonKey(name: 'search_preference')  String? searchPreference, @JsonKey(name: 'radius')  String? radius, @JsonKey(name: 'other_pic')@_NullableJsonListConverter()  List<String>? otherPic, @JsonKey(name: 'identity_picture')  String? identityPicture, @JsonKey(name: 'refer_by')  String? referBy, @JsonKey(name: 'social_id')  String? socialId, @JsonKey(name: 'login_type')  String? loginType, @JsonKey(name: 'help_topics')  String? helpTopics, @JsonKey(name: 'ccode')  String? ccode, @JsonKey(name: 'password')  String? password, @JsonKey(name: 'instagram_url')  String? instagramUrl, @JsonKey(name: 'facebook_url')  String? facebookUrl, @JsonKey(name: 'linkedin_url')  String? linkedinUrl, @JsonKey(name: 'nexspaces')@_IntConverter()  int? nexspaces, @JsonKey(name: 'profile_views')@_IntConverter()  int? profileViews, @JsonKey(name: 'response_rate')@_DoubleConverter()  double? responseRate, @JsonKey(name: 'wallet')@_DoubleConverter()  double? wallet, @JsonKey(name: 'coin')@_IntConverter()  int? coin, @JsonKey(name: 'show_age')@_IntConverter()  int? showAge, @JsonKey(name: 'show_distance')@_IntConverter()  int? showDistance, @JsonKey(name: 'online_status')@_IntConverter()  int? onlineStatus, @JsonKey(name: 'can_chat')@_IntConverter()  int? canChat, @JsonKey(name: 'last_seen')  String? lastSeen, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserDataModel() when $default != null:
return $default(_that.id,_that.name,_that.email,_that.mobile,_that.profilePic,_that.gender,_that.dob,_that.bio,_that.latitude,_that.longitude,_that.country,_that.city,_that.status,_that.isVerify,_that.isSubscribe,_that.isFake,_that.planId,_that.planStartDate,_that.planEndDate,_that.currentRole,_that.industry,_that.experienceYears,_that.companyType,_that.companyName,_that.skills,_that.lookingFor,_that.interest,_that.language,_that.religion,_that.relationGoal,_that.searchPreference,_that.radius,_that.otherPic,_that.identityPicture,_that.referBy,_that.socialId,_that.loginType,_that.helpTopics,_that.ccode,_that.password,_that.instagramUrl,_that.facebookUrl,_that.linkedinUrl,_that.nexspaces,_that.profileViews,_that.responseRate,_that.wallet,_that.coin,_that.showAge,_that.showDistance,_that.onlineStatus,_that.canChat,_that.lastSeen,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'id')@_IntConverter()  int? id, @JsonKey(name: 'name')  String? name, @JsonKey(name: 'email')  String? email, @JsonKey(name: 'mobile')  String? mobile, @JsonKey(name: 'profile_pic')  String? profilePic, @JsonKey(name: 'gender')  String? gender, @JsonKey(name: 'dob')  String? dob, @JsonKey(name: 'bio')  String? bio, @JsonKey(name: 'latitude')@_DoubleConverter()  double? latitude, @JsonKey(name: 'longitude')@_DoubleConverter()  double? longitude, @JsonKey(name: 'country')  String? country, @JsonKey(name: 'city')  String? city, @JsonKey(name: 'status')@_IntConverter()  int? status, @JsonKey(name: 'is_verify')@_IntConverter()  int? isVerify, @JsonKey(name: 'is_subscribe')@_IntConverter()  int? isSubscribe, @JsonKey(name: 'is_fake')@_IntConverter()  int? isFake, @JsonKey(name: 'plan_id')@_IntConverter()  int? planId, @JsonKey(name: 'plan_start_date')  String? planStartDate, @JsonKey(name: 'plan_end_date')  String? planEndDate, @JsonKey(name: 'current_role')  String? currentRole, @JsonKey(name: 'industry')  String? industry, @JsonKey(name: 'experience_years')  String? experienceYears, @JsonKey(name: 'company_type')  String? companyType, @JsonKey(name: 'company_name')  String? companyName, @JsonKey(name: 'skills')@_NullableJsonListConverter()  List<String>? skills, @JsonKey(name: 'looking_for')@_NullableJsonListConverter()  List<String>? lookingFor, @JsonKey(name: 'interest')@_NullableJsonListConverter()  List<String>? interest, @JsonKey(name: 'language')@_NullableJsonListConverter()  List<String>? language, @JsonKey(name: 'religion')  String? religion, @JsonKey(name: 'relation_goal')  String? relationGoal, @JsonKey(name: 'search_preference')  String? searchPreference, @JsonKey(name: 'radius')  String? radius, @JsonKey(name: 'other_pic')@_NullableJsonListConverter()  List<String>? otherPic, @JsonKey(name: 'identity_picture')  String? identityPicture, @JsonKey(name: 'refer_by')  String? referBy, @JsonKey(name: 'social_id')  String? socialId, @JsonKey(name: 'login_type')  String? loginType, @JsonKey(name: 'help_topics')  String? helpTopics, @JsonKey(name: 'ccode')  String? ccode, @JsonKey(name: 'password')  String? password, @JsonKey(name: 'instagram_url')  String? instagramUrl, @JsonKey(name: 'facebook_url')  String? facebookUrl, @JsonKey(name: 'linkedin_url')  String? linkedinUrl, @JsonKey(name: 'nexspaces')@_IntConverter()  int? nexspaces, @JsonKey(name: 'profile_views')@_IntConverter()  int? profileViews, @JsonKey(name: 'response_rate')@_DoubleConverter()  double? responseRate, @JsonKey(name: 'wallet')@_DoubleConverter()  double? wallet, @JsonKey(name: 'coin')@_IntConverter()  int? coin, @JsonKey(name: 'show_age')@_IntConverter()  int? showAge, @JsonKey(name: 'show_distance')@_IntConverter()  int? showDistance, @JsonKey(name: 'online_status')@_IntConverter()  int? onlineStatus, @JsonKey(name: 'can_chat')@_IntConverter()  int? canChat, @JsonKey(name: 'last_seen')  String? lastSeen, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _UserDataModel():
return $default(_that.id,_that.name,_that.email,_that.mobile,_that.profilePic,_that.gender,_that.dob,_that.bio,_that.latitude,_that.longitude,_that.country,_that.city,_that.status,_that.isVerify,_that.isSubscribe,_that.isFake,_that.planId,_that.planStartDate,_that.planEndDate,_that.currentRole,_that.industry,_that.experienceYears,_that.companyType,_that.companyName,_that.skills,_that.lookingFor,_that.interest,_that.language,_that.religion,_that.relationGoal,_that.searchPreference,_that.radius,_that.otherPic,_that.identityPicture,_that.referBy,_that.socialId,_that.loginType,_that.helpTopics,_that.ccode,_that.password,_that.instagramUrl,_that.facebookUrl,_that.linkedinUrl,_that.nexspaces,_that.profileViews,_that.responseRate,_that.wallet,_that.coin,_that.showAge,_that.showDistance,_that.onlineStatus,_that.canChat,_that.lastSeen,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'id')@_IntConverter()  int? id, @JsonKey(name: 'name')  String? name, @JsonKey(name: 'email')  String? email, @JsonKey(name: 'mobile')  String? mobile, @JsonKey(name: 'profile_pic')  String? profilePic, @JsonKey(name: 'gender')  String? gender, @JsonKey(name: 'dob')  String? dob, @JsonKey(name: 'bio')  String? bio, @JsonKey(name: 'latitude')@_DoubleConverter()  double? latitude, @JsonKey(name: 'longitude')@_DoubleConverter()  double? longitude, @JsonKey(name: 'country')  String? country, @JsonKey(name: 'city')  String? city, @JsonKey(name: 'status')@_IntConverter()  int? status, @JsonKey(name: 'is_verify')@_IntConverter()  int? isVerify, @JsonKey(name: 'is_subscribe')@_IntConverter()  int? isSubscribe, @JsonKey(name: 'is_fake')@_IntConverter()  int? isFake, @JsonKey(name: 'plan_id')@_IntConverter()  int? planId, @JsonKey(name: 'plan_start_date')  String? planStartDate, @JsonKey(name: 'plan_end_date')  String? planEndDate, @JsonKey(name: 'current_role')  String? currentRole, @JsonKey(name: 'industry')  String? industry, @JsonKey(name: 'experience_years')  String? experienceYears, @JsonKey(name: 'company_type')  String? companyType, @JsonKey(name: 'company_name')  String? companyName, @JsonKey(name: 'skills')@_NullableJsonListConverter()  List<String>? skills, @JsonKey(name: 'looking_for')@_NullableJsonListConverter()  List<String>? lookingFor, @JsonKey(name: 'interest')@_NullableJsonListConverter()  List<String>? interest, @JsonKey(name: 'language')@_NullableJsonListConverter()  List<String>? language, @JsonKey(name: 'religion')  String? religion, @JsonKey(name: 'relation_goal')  String? relationGoal, @JsonKey(name: 'search_preference')  String? searchPreference, @JsonKey(name: 'radius')  String? radius, @JsonKey(name: 'other_pic')@_NullableJsonListConverter()  List<String>? otherPic, @JsonKey(name: 'identity_picture')  String? identityPicture, @JsonKey(name: 'refer_by')  String? referBy, @JsonKey(name: 'social_id')  String? socialId, @JsonKey(name: 'login_type')  String? loginType, @JsonKey(name: 'help_topics')  String? helpTopics, @JsonKey(name: 'ccode')  String? ccode, @JsonKey(name: 'password')  String? password, @JsonKey(name: 'instagram_url')  String? instagramUrl, @JsonKey(name: 'facebook_url')  String? facebookUrl, @JsonKey(name: 'linkedin_url')  String? linkedinUrl, @JsonKey(name: 'nexspaces')@_IntConverter()  int? nexspaces, @JsonKey(name: 'profile_views')@_IntConverter()  int? profileViews, @JsonKey(name: 'response_rate')@_DoubleConverter()  double? responseRate, @JsonKey(name: 'wallet')@_DoubleConverter()  double? wallet, @JsonKey(name: 'coin')@_IntConverter()  int? coin, @JsonKey(name: 'show_age')@_IntConverter()  int? showAge, @JsonKey(name: 'show_distance')@_IntConverter()  int? showDistance, @JsonKey(name: 'online_status')@_IntConverter()  int? onlineStatus, @JsonKey(name: 'can_chat')@_IntConverter()  int? canChat, @JsonKey(name: 'last_seen')  String? lastSeen, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _UserDataModel() when $default != null:
return $default(_that.id,_that.name,_that.email,_that.mobile,_that.profilePic,_that.gender,_that.dob,_that.bio,_that.latitude,_that.longitude,_that.country,_that.city,_that.status,_that.isVerify,_that.isSubscribe,_that.isFake,_that.planId,_that.planStartDate,_that.planEndDate,_that.currentRole,_that.industry,_that.experienceYears,_that.companyType,_that.companyName,_that.skills,_that.lookingFor,_that.interest,_that.language,_that.religion,_that.relationGoal,_that.searchPreference,_that.radius,_that.otherPic,_that.identityPicture,_that.referBy,_that.socialId,_that.loginType,_that.helpTopics,_that.ccode,_that.password,_that.instagramUrl,_that.facebookUrl,_that.linkedinUrl,_that.nexspaces,_that.profileViews,_that.responseRate,_that.wallet,_that.coin,_that.showAge,_that.showDistance,_that.onlineStatus,_that.canChat,_that.lastSeen,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserDataModel implements UserDataModel {
  const _UserDataModel({@JsonKey(name: 'id')@_IntConverter() this.id, @JsonKey(name: 'name') this.name, @JsonKey(name: 'email') this.email, @JsonKey(name: 'mobile') this.mobile, @JsonKey(name: 'profile_pic') this.profilePic, @JsonKey(name: 'gender') this.gender, @JsonKey(name: 'dob') this.dob, @JsonKey(name: 'bio') this.bio, @JsonKey(name: 'latitude')@_DoubleConverter() this.latitude, @JsonKey(name: 'longitude')@_DoubleConverter() this.longitude, @JsonKey(name: 'country') this.country, @JsonKey(name: 'city') this.city, @JsonKey(name: 'status')@_IntConverter() this.status, @JsonKey(name: 'is_verify')@_IntConverter() this.isVerify, @JsonKey(name: 'is_subscribe')@_IntConverter() this.isSubscribe, @JsonKey(name: 'is_fake')@_IntConverter() this.isFake, @JsonKey(name: 'plan_id')@_IntConverter() this.planId, @JsonKey(name: 'plan_start_date') this.planStartDate, @JsonKey(name: 'plan_end_date') this.planEndDate, @JsonKey(name: 'current_role') this.currentRole, @JsonKey(name: 'industry') this.industry, @JsonKey(name: 'experience_years') this.experienceYears, @JsonKey(name: 'company_type') this.companyType, @JsonKey(name: 'company_name') this.companyName, @JsonKey(name: 'skills')@_NullableJsonListConverter() final  List<String>? skills, @JsonKey(name: 'looking_for')@_NullableJsonListConverter() final  List<String>? lookingFor, @JsonKey(name: 'interest')@_NullableJsonListConverter() final  List<String>? interest, @JsonKey(name: 'language')@_NullableJsonListConverter() final  List<String>? language, @JsonKey(name: 'religion') this.religion, @JsonKey(name: 'relation_goal') this.relationGoal, @JsonKey(name: 'search_preference') this.searchPreference, @JsonKey(name: 'radius') this.radius, @JsonKey(name: 'other_pic')@_NullableJsonListConverter() final  List<String>? otherPic, @JsonKey(name: 'identity_picture') this.identityPicture, @JsonKey(name: 'refer_by') this.referBy, @JsonKey(name: 'social_id') this.socialId, @JsonKey(name: 'login_type') this.loginType, @JsonKey(name: 'help_topics') this.helpTopics, @JsonKey(name: 'ccode') this.ccode, @JsonKey(name: 'password') this.password, @JsonKey(name: 'instagram_url') this.instagramUrl, @JsonKey(name: 'facebook_url') this.facebookUrl, @JsonKey(name: 'linkedin_url') this.linkedinUrl, @JsonKey(name: 'nexspaces')@_IntConverter() this.nexspaces, @JsonKey(name: 'profile_views')@_IntConverter() this.profileViews, @JsonKey(name: 'response_rate')@_DoubleConverter() this.responseRate, @JsonKey(name: 'wallet')@_DoubleConverter() this.wallet, @JsonKey(name: 'coin')@_IntConverter() this.coin, @JsonKey(name: 'show_age')@_IntConverter() this.showAge, @JsonKey(name: 'show_distance')@_IntConverter() this.showDistance, @JsonKey(name: 'online_status')@_IntConverter() this.onlineStatus, @JsonKey(name: 'can_chat')@_IntConverter() this.canChat, @JsonKey(name: 'last_seen') this.lastSeen, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt}): _skills = skills,_lookingFor = lookingFor,_interest = interest,_language = language,_otherPic = otherPic;
  factory _UserDataModel.fromJson(Map<String, dynamic> json) => _$UserDataModelFromJson(json);

@override@JsonKey(name: 'id')@_IntConverter() final  int? id;
@override@JsonKey(name: 'name') final  String? name;
@override@JsonKey(name: 'email') final  String? email;
@override@JsonKey(name: 'mobile') final  String? mobile;
@override@JsonKey(name: 'profile_pic') final  String? profilePic;
@override@JsonKey(name: 'gender') final  String? gender;
@override@JsonKey(name: 'dob') final  String? dob;
@override@JsonKey(name: 'bio') final  String? bio;
@override@JsonKey(name: 'latitude')@_DoubleConverter() final  double? latitude;
@override@JsonKey(name: 'longitude')@_DoubleConverter() final  double? longitude;
@override@JsonKey(name: 'country') final  String? country;
@override@JsonKey(name: 'city') final  String? city;
@override@JsonKey(name: 'status')@_IntConverter() final  int? status;
@override@JsonKey(name: 'is_verify')@_IntConverter() final  int? isVerify;
@override@JsonKey(name: 'is_subscribe')@_IntConverter() final  int? isSubscribe;
@override@JsonKey(name: 'is_fake')@_IntConverter() final  int? isFake;
@override@JsonKey(name: 'plan_id')@_IntConverter() final  int? planId;
@override@JsonKey(name: 'plan_start_date') final  String? planStartDate;
@override@JsonKey(name: 'plan_end_date') final  String? planEndDate;
@override@JsonKey(name: 'current_role') final  String? currentRole;
@override@JsonKey(name: 'industry') final  String? industry;
@override@JsonKey(name: 'experience_years') final  String? experienceYears;
@override@JsonKey(name: 'company_type') final  String? companyType;
@override@JsonKey(name: 'company_name') final  String? companyName;
 final  List<String>? _skills;
@override@JsonKey(name: 'skills')@_NullableJsonListConverter() List<String>? get skills {
  final value = _skills;
  if (value == null) return null;
  if (_skills is EqualUnmodifiableListView) return _skills;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<String>? _lookingFor;
@override@JsonKey(name: 'looking_for')@_NullableJsonListConverter() List<String>? get lookingFor {
  final value = _lookingFor;
  if (value == null) return null;
  if (_lookingFor is EqualUnmodifiableListView) return _lookingFor;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<String>? _interest;
@override@JsonKey(name: 'interest')@_NullableJsonListConverter() List<String>? get interest {
  final value = _interest;
  if (value == null) return null;
  if (_interest is EqualUnmodifiableListView) return _interest;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<String>? _language;
@override@JsonKey(name: 'language')@_NullableJsonListConverter() List<String>? get language {
  final value = _language;
  if (value == null) return null;
  if (_language is EqualUnmodifiableListView) return _language;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'religion') final  String? religion;
@override@JsonKey(name: 'relation_goal') final  String? relationGoal;
@override@JsonKey(name: 'search_preference') final  String? searchPreference;
@override@JsonKey(name: 'radius') final  String? radius;
 final  List<String>? _otherPic;
@override@JsonKey(name: 'other_pic')@_NullableJsonListConverter() List<String>? get otherPic {
  final value = _otherPic;
  if (value == null) return null;
  if (_otherPic is EqualUnmodifiableListView) return _otherPic;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'identity_picture') final  String? identityPicture;
@override@JsonKey(name: 'refer_by') final  String? referBy;
@override@JsonKey(name: 'social_id') final  String? socialId;
@override@JsonKey(name: 'login_type') final  String? loginType;
@override@JsonKey(name: 'help_topics') final  String? helpTopics;
@override@JsonKey(name: 'ccode') final  String? ccode;
@override@JsonKey(name: 'password') final  String? password;
@override@JsonKey(name: 'instagram_url') final  String? instagramUrl;
@override@JsonKey(name: 'facebook_url') final  String? facebookUrl;
@override@JsonKey(name: 'linkedin_url') final  String? linkedinUrl;
@override@JsonKey(name: 'nexspaces')@_IntConverter() final  int? nexspaces;
@override@JsonKey(name: 'profile_views')@_IntConverter() final  int? profileViews;
@override@JsonKey(name: 'response_rate')@_DoubleConverter() final  double? responseRate;
@override@JsonKey(name: 'wallet')@_DoubleConverter() final  double? wallet;
@override@JsonKey(name: 'coin')@_IntConverter() final  int? coin;
@override@JsonKey(name: 'show_age')@_IntConverter() final  int? showAge;
@override@JsonKey(name: 'show_distance')@_IntConverter() final  int? showDistance;
@override@JsonKey(name: 'online_status')@_IntConverter() final  int? onlineStatus;
@override@JsonKey(name: 'can_chat')@_IntConverter() final  int? canChat;
@override@JsonKey(name: 'last_seen') final  String? lastSeen;
@override@JsonKey(name: 'created_at') final  String? createdAt;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;

/// Create a copy of UserDataModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserDataModelCopyWith<_UserDataModel> get copyWith => __$UserDataModelCopyWithImpl<_UserDataModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserDataModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserDataModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email)&&(identical(other.mobile, mobile) || other.mobile == mobile)&&(identical(other.profilePic, profilePic) || other.profilePic == profilePic)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.dob, dob) || other.dob == dob)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.country, country) || other.country == country)&&(identical(other.city, city) || other.city == city)&&(identical(other.status, status) || other.status == status)&&(identical(other.isVerify, isVerify) || other.isVerify == isVerify)&&(identical(other.isSubscribe, isSubscribe) || other.isSubscribe == isSubscribe)&&(identical(other.isFake, isFake) || other.isFake == isFake)&&(identical(other.planId, planId) || other.planId == planId)&&(identical(other.planStartDate, planStartDate) || other.planStartDate == planStartDate)&&(identical(other.planEndDate, planEndDate) || other.planEndDate == planEndDate)&&(identical(other.currentRole, currentRole) || other.currentRole == currentRole)&&(identical(other.industry, industry) || other.industry == industry)&&(identical(other.experienceYears, experienceYears) || other.experienceYears == experienceYears)&&(identical(other.companyType, companyType) || other.companyType == companyType)&&(identical(other.companyName, companyName) || other.companyName == companyName)&&const DeepCollectionEquality().equals(other._skills, _skills)&&const DeepCollectionEquality().equals(other._lookingFor, _lookingFor)&&const DeepCollectionEquality().equals(other._interest, _interest)&&const DeepCollectionEquality().equals(other._language, _language)&&(identical(other.religion, religion) || other.religion == religion)&&(identical(other.relationGoal, relationGoal) || other.relationGoal == relationGoal)&&(identical(other.searchPreference, searchPreference) || other.searchPreference == searchPreference)&&(identical(other.radius, radius) || other.radius == radius)&&const DeepCollectionEquality().equals(other._otherPic, _otherPic)&&(identical(other.identityPicture, identityPicture) || other.identityPicture == identityPicture)&&(identical(other.referBy, referBy) || other.referBy == referBy)&&(identical(other.socialId, socialId) || other.socialId == socialId)&&(identical(other.loginType, loginType) || other.loginType == loginType)&&(identical(other.helpTopics, helpTopics) || other.helpTopics == helpTopics)&&(identical(other.ccode, ccode) || other.ccode == ccode)&&(identical(other.password, password) || other.password == password)&&(identical(other.instagramUrl, instagramUrl) || other.instagramUrl == instagramUrl)&&(identical(other.facebookUrl, facebookUrl) || other.facebookUrl == facebookUrl)&&(identical(other.linkedinUrl, linkedinUrl) || other.linkedinUrl == linkedinUrl)&&(identical(other.nexspaces, nexspaces) || other.nexspaces == nexspaces)&&(identical(other.profileViews, profileViews) || other.profileViews == profileViews)&&(identical(other.responseRate, responseRate) || other.responseRate == responseRate)&&(identical(other.wallet, wallet) || other.wallet == wallet)&&(identical(other.coin, coin) || other.coin == coin)&&(identical(other.showAge, showAge) || other.showAge == showAge)&&(identical(other.showDistance, showDistance) || other.showDistance == showDistance)&&(identical(other.onlineStatus, onlineStatus) || other.onlineStatus == onlineStatus)&&(identical(other.canChat, canChat) || other.canChat == canChat)&&(identical(other.lastSeen, lastSeen) || other.lastSeen == lastSeen)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,name,email,mobile,profilePic,gender,dob,bio,latitude,longitude,country,city,status,isVerify,isSubscribe,isFake,planId,planStartDate,planEndDate,currentRole,industry,experienceYears,companyType,companyName,const DeepCollectionEquality().hash(_skills),const DeepCollectionEquality().hash(_lookingFor),const DeepCollectionEquality().hash(_interest),const DeepCollectionEquality().hash(_language),religion,relationGoal,searchPreference,radius,const DeepCollectionEquality().hash(_otherPic),identityPicture,referBy,socialId,loginType,helpTopics,ccode,password,instagramUrl,facebookUrl,linkedinUrl,nexspaces,profileViews,responseRate,wallet,coin,showAge,showDistance,onlineStatus,canChat,lastSeen,createdAt,updatedAt]);

@override
String toString() {
  return 'UserDataModel(id: $id, name: $name, email: $email, mobile: $mobile, profilePic: $profilePic, gender: $gender, dob: $dob, bio: $bio, latitude: $latitude, longitude: $longitude, country: $country, city: $city, status: $status, isVerify: $isVerify, isSubscribe: $isSubscribe, isFake: $isFake, planId: $planId, planStartDate: $planStartDate, planEndDate: $planEndDate, currentRole: $currentRole, industry: $industry, experienceYears: $experienceYears, companyType: $companyType, companyName: $companyName, skills: $skills, lookingFor: $lookingFor, interest: $interest, language: $language, religion: $religion, relationGoal: $relationGoal, searchPreference: $searchPreference, radius: $radius, otherPic: $otherPic, identityPicture: $identityPicture, referBy: $referBy, socialId: $socialId, loginType: $loginType, helpTopics: $helpTopics, ccode: $ccode, password: $password, instagramUrl: $instagramUrl, facebookUrl: $facebookUrl, linkedinUrl: $linkedinUrl, nexspaces: $nexspaces, profileViews: $profileViews, responseRate: $responseRate, wallet: $wallet, coin: $coin, showAge: $showAge, showDistance: $showDistance, onlineStatus: $onlineStatus, canChat: $canChat, lastSeen: $lastSeen, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$UserDataModelCopyWith<$Res> implements $UserDataModelCopyWith<$Res> {
  factory _$UserDataModelCopyWith(_UserDataModel value, $Res Function(_UserDataModel) _then) = __$UserDataModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'id')@_IntConverter() int? id,@JsonKey(name: 'name') String? name,@JsonKey(name: 'email') String? email,@JsonKey(name: 'mobile') String? mobile,@JsonKey(name: 'profile_pic') String? profilePic,@JsonKey(name: 'gender') String? gender,@JsonKey(name: 'dob') String? dob,@JsonKey(name: 'bio') String? bio,@JsonKey(name: 'latitude')@_DoubleConverter() double? latitude,@JsonKey(name: 'longitude')@_DoubleConverter() double? longitude,@JsonKey(name: 'country') String? country,@JsonKey(name: 'city') String? city,@JsonKey(name: 'status')@_IntConverter() int? status,@JsonKey(name: 'is_verify')@_IntConverter() int? isVerify,@JsonKey(name: 'is_subscribe')@_IntConverter() int? isSubscribe,@JsonKey(name: 'is_fake')@_IntConverter() int? isFake,@JsonKey(name: 'plan_id')@_IntConverter() int? planId,@JsonKey(name: 'plan_start_date') String? planStartDate,@JsonKey(name: 'plan_end_date') String? planEndDate,@JsonKey(name: 'current_role') String? currentRole,@JsonKey(name: 'industry') String? industry,@JsonKey(name: 'experience_years') String? experienceYears,@JsonKey(name: 'company_type') String? companyType,@JsonKey(name: 'company_name') String? companyName,@JsonKey(name: 'skills')@_NullableJsonListConverter() List<String>? skills,@JsonKey(name: 'looking_for')@_NullableJsonListConverter() List<String>? lookingFor,@JsonKey(name: 'interest')@_NullableJsonListConverter() List<String>? interest,@JsonKey(name: 'language')@_NullableJsonListConverter() List<String>? language,@JsonKey(name: 'religion') String? religion,@JsonKey(name: 'relation_goal') String? relationGoal,@JsonKey(name: 'search_preference') String? searchPreference,@JsonKey(name: 'radius') String? radius,@JsonKey(name: 'other_pic')@_NullableJsonListConverter() List<String>? otherPic,@JsonKey(name: 'identity_picture') String? identityPicture,@JsonKey(name: 'refer_by') String? referBy,@JsonKey(name: 'social_id') String? socialId,@JsonKey(name: 'login_type') String? loginType,@JsonKey(name: 'help_topics') String? helpTopics,@JsonKey(name: 'ccode') String? ccode,@JsonKey(name: 'password') String? password,@JsonKey(name: 'instagram_url') String? instagramUrl,@JsonKey(name: 'facebook_url') String? facebookUrl,@JsonKey(name: 'linkedin_url') String? linkedinUrl,@JsonKey(name: 'nexspaces')@_IntConverter() int? nexspaces,@JsonKey(name: 'profile_views')@_IntConverter() int? profileViews,@JsonKey(name: 'response_rate')@_DoubleConverter() double? responseRate,@JsonKey(name: 'wallet')@_DoubleConverter() double? wallet,@JsonKey(name: 'coin')@_IntConverter() int? coin,@JsonKey(name: 'show_age')@_IntConverter() int? showAge,@JsonKey(name: 'show_distance')@_IntConverter() int? showDistance,@JsonKey(name: 'online_status')@_IntConverter() int? onlineStatus,@JsonKey(name: 'can_chat')@_IntConverter() int? canChat,@JsonKey(name: 'last_seen') String? lastSeen,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt
});




}
/// @nodoc
class __$UserDataModelCopyWithImpl<$Res>
    implements _$UserDataModelCopyWith<$Res> {
  __$UserDataModelCopyWithImpl(this._self, this._then);

  final _UserDataModel _self;
  final $Res Function(_UserDataModel) _then;

/// Create a copy of UserDataModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,Object? email = freezed,Object? mobile = freezed,Object? profilePic = freezed,Object? gender = freezed,Object? dob = freezed,Object? bio = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? country = freezed,Object? city = freezed,Object? status = freezed,Object? isVerify = freezed,Object? isSubscribe = freezed,Object? isFake = freezed,Object? planId = freezed,Object? planStartDate = freezed,Object? planEndDate = freezed,Object? currentRole = freezed,Object? industry = freezed,Object? experienceYears = freezed,Object? companyType = freezed,Object? companyName = freezed,Object? skills = freezed,Object? lookingFor = freezed,Object? interest = freezed,Object? language = freezed,Object? religion = freezed,Object? relationGoal = freezed,Object? searchPreference = freezed,Object? radius = freezed,Object? otherPic = freezed,Object? identityPicture = freezed,Object? referBy = freezed,Object? socialId = freezed,Object? loginType = freezed,Object? helpTopics = freezed,Object? ccode = freezed,Object? password = freezed,Object? instagramUrl = freezed,Object? facebookUrl = freezed,Object? linkedinUrl = freezed,Object? nexspaces = freezed,Object? profileViews = freezed,Object? responseRate = freezed,Object? wallet = freezed,Object? coin = freezed,Object? showAge = freezed,Object? showDistance = freezed,Object? onlineStatus = freezed,Object? canChat = freezed,Object? lastSeen = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_UserDataModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,mobile: freezed == mobile ? _self.mobile : mobile // ignore: cast_nullable_to_non_nullable
as String?,profilePic: freezed == profilePic ? _self.profilePic : profilePic // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,dob: freezed == dob ? _self.dob : dob // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as int?,isVerify: freezed == isVerify ? _self.isVerify : isVerify // ignore: cast_nullable_to_non_nullable
as int?,isSubscribe: freezed == isSubscribe ? _self.isSubscribe : isSubscribe // ignore: cast_nullable_to_non_nullable
as int?,isFake: freezed == isFake ? _self.isFake : isFake // ignore: cast_nullable_to_non_nullable
as int?,planId: freezed == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as int?,planStartDate: freezed == planStartDate ? _self.planStartDate : planStartDate // ignore: cast_nullable_to_non_nullable
as String?,planEndDate: freezed == planEndDate ? _self.planEndDate : planEndDate // ignore: cast_nullable_to_non_nullable
as String?,currentRole: freezed == currentRole ? _self.currentRole : currentRole // ignore: cast_nullable_to_non_nullable
as String?,industry: freezed == industry ? _self.industry : industry // ignore: cast_nullable_to_non_nullable
as String?,experienceYears: freezed == experienceYears ? _self.experienceYears : experienceYears // ignore: cast_nullable_to_non_nullable
as String?,companyType: freezed == companyType ? _self.companyType : companyType // ignore: cast_nullable_to_non_nullable
as String?,companyName: freezed == companyName ? _self.companyName : companyName // ignore: cast_nullable_to_non_nullable
as String?,skills: freezed == skills ? _self._skills : skills // ignore: cast_nullable_to_non_nullable
as List<String>?,lookingFor: freezed == lookingFor ? _self._lookingFor : lookingFor // ignore: cast_nullable_to_non_nullable
as List<String>?,interest: freezed == interest ? _self._interest : interest // ignore: cast_nullable_to_non_nullable
as List<String>?,language: freezed == language ? _self._language : language // ignore: cast_nullable_to_non_nullable
as List<String>?,religion: freezed == religion ? _self.religion : religion // ignore: cast_nullable_to_non_nullable
as String?,relationGoal: freezed == relationGoal ? _self.relationGoal : relationGoal // ignore: cast_nullable_to_non_nullable
as String?,searchPreference: freezed == searchPreference ? _self.searchPreference : searchPreference // ignore: cast_nullable_to_non_nullable
as String?,radius: freezed == radius ? _self.radius : radius // ignore: cast_nullable_to_non_nullable
as String?,otherPic: freezed == otherPic ? _self._otherPic : otherPic // ignore: cast_nullable_to_non_nullable
as List<String>?,identityPicture: freezed == identityPicture ? _self.identityPicture : identityPicture // ignore: cast_nullable_to_non_nullable
as String?,referBy: freezed == referBy ? _self.referBy : referBy // ignore: cast_nullable_to_non_nullable
as String?,socialId: freezed == socialId ? _self.socialId : socialId // ignore: cast_nullable_to_non_nullable
as String?,loginType: freezed == loginType ? _self.loginType : loginType // ignore: cast_nullable_to_non_nullable
as String?,helpTopics: freezed == helpTopics ? _self.helpTopics : helpTopics // ignore: cast_nullable_to_non_nullable
as String?,ccode: freezed == ccode ? _self.ccode : ccode // ignore: cast_nullable_to_non_nullable
as String?,password: freezed == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String?,instagramUrl: freezed == instagramUrl ? _self.instagramUrl : instagramUrl // ignore: cast_nullable_to_non_nullable
as String?,facebookUrl: freezed == facebookUrl ? _self.facebookUrl : facebookUrl // ignore: cast_nullable_to_non_nullable
as String?,linkedinUrl: freezed == linkedinUrl ? _self.linkedinUrl : linkedinUrl // ignore: cast_nullable_to_non_nullable
as String?,nexspaces: freezed == nexspaces ? _self.nexspaces : nexspaces // ignore: cast_nullable_to_non_nullable
as int?,profileViews: freezed == profileViews ? _self.profileViews : profileViews // ignore: cast_nullable_to_non_nullable
as int?,responseRate: freezed == responseRate ? _self.responseRate : responseRate // ignore: cast_nullable_to_non_nullable
as double?,wallet: freezed == wallet ? _self.wallet : wallet // ignore: cast_nullable_to_non_nullable
as double?,coin: freezed == coin ? _self.coin : coin // ignore: cast_nullable_to_non_nullable
as int?,showAge: freezed == showAge ? _self.showAge : showAge // ignore: cast_nullable_to_non_nullable
as int?,showDistance: freezed == showDistance ? _self.showDistance : showDistance // ignore: cast_nullable_to_non_nullable
as int?,onlineStatus: freezed == onlineStatus ? _self.onlineStatus : onlineStatus // ignore: cast_nullable_to_non_nullable
as int?,canChat: freezed == canChat ? _self.canChat : canChat // ignore: cast_nullable_to_non_nullable
as int?,lastSeen: freezed == lastSeen ? _self.lastSeen : lastSeen // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
