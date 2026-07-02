// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HomeData {

@JsonKey(name: 'ResponseCode')@_IntConverter() int? get responseCode;@JsonKey(name: 'Result') bool? get result;@JsonKey(name: 'ResponseMsg') String? get responseMsg;@JsonKey(name: 'profilelist') List<UserProfileData> get profilelist;@JsonKey(name: 'currency') String? get currency;@JsonKey(name: 'totalliked') List<UserProfileData> get totalliked;@JsonKey(name: 'direct_chat') String? get directChat;@JsonKey(name: 'Like_menu') String? get likeMenu;@JsonKey(name: 'audio_video') String? get audioVideo;@JsonKey(name: 'filter_include') String? get filterInclude;@JsonKey(name: 'chat') String? get chat;@JsonKey(name: 'plan_name') String? get planName;@JsonKey(name: 'plan_id')@_IntConverter() int? get planId;@JsonKey(name: 'plan_description') String? get planDescription;@JsonKey(name: 'is_subscribe')@_IntConverter() int? get isSubscribe;@JsonKey(name: 'plandata') List<PlanData> get plandata;@JsonKey(name: 'is_verify')@_IntConverter() int? get isVerify;@JsonKey(name: 'coin')@_IntConverter() int? get coin;@JsonKey(name: 'current_page')@_IntConverter() int get currentPage;@JsonKey(name: 'has_more') bool get hasMore;
/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeDataCopyWith<HomeData> get copyWith => _$HomeDataCopyWithImpl<HomeData>(this as HomeData, _$identity);

  /// Serializes this HomeData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeData&&(identical(other.responseCode, responseCode) || other.responseCode == responseCode)&&(identical(other.result, result) || other.result == result)&&(identical(other.responseMsg, responseMsg) || other.responseMsg == responseMsg)&&const DeepCollectionEquality().equals(other.profilelist, profilelist)&&(identical(other.currency, currency) || other.currency == currency)&&const DeepCollectionEquality().equals(other.totalliked, totalliked)&&(identical(other.directChat, directChat) || other.directChat == directChat)&&(identical(other.likeMenu, likeMenu) || other.likeMenu == likeMenu)&&(identical(other.audioVideo, audioVideo) || other.audioVideo == audioVideo)&&(identical(other.filterInclude, filterInclude) || other.filterInclude == filterInclude)&&(identical(other.chat, chat) || other.chat == chat)&&(identical(other.planName, planName) || other.planName == planName)&&(identical(other.planId, planId) || other.planId == planId)&&(identical(other.planDescription, planDescription) || other.planDescription == planDescription)&&(identical(other.isSubscribe, isSubscribe) || other.isSubscribe == isSubscribe)&&const DeepCollectionEquality().equals(other.plandata, plandata)&&(identical(other.isVerify, isVerify) || other.isVerify == isVerify)&&(identical(other.coin, coin) || other.coin == coin)&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,responseCode,result,responseMsg,const DeepCollectionEquality().hash(profilelist),currency,const DeepCollectionEquality().hash(totalliked),directChat,likeMenu,audioVideo,filterInclude,chat,planName,planId,planDescription,isSubscribe,const DeepCollectionEquality().hash(plandata),isVerify,coin,currentPage,hasMore]);

@override
String toString() {
  return 'HomeData(responseCode: $responseCode, result: $result, responseMsg: $responseMsg, profilelist: $profilelist, currency: $currency, totalliked: $totalliked, directChat: $directChat, likeMenu: $likeMenu, audioVideo: $audioVideo, filterInclude: $filterInclude, chat: $chat, planName: $planName, planId: $planId, planDescription: $planDescription, isSubscribe: $isSubscribe, plandata: $plandata, isVerify: $isVerify, coin: $coin, currentPage: $currentPage, hasMore: $hasMore)';
}


}

/// @nodoc
abstract mixin class $HomeDataCopyWith<$Res>  {
  factory $HomeDataCopyWith(HomeData value, $Res Function(HomeData) _then) = _$HomeDataCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'ResponseCode')@_IntConverter() int? responseCode,@JsonKey(name: 'Result') bool? result,@JsonKey(name: 'ResponseMsg') String? responseMsg,@JsonKey(name: 'profilelist') List<UserProfileData> profilelist,@JsonKey(name: 'currency') String? currency,@JsonKey(name: 'totalliked') List<UserProfileData> totalliked,@JsonKey(name: 'direct_chat') String? directChat,@JsonKey(name: 'Like_menu') String? likeMenu,@JsonKey(name: 'audio_video') String? audioVideo,@JsonKey(name: 'filter_include') String? filterInclude,@JsonKey(name: 'chat') String? chat,@JsonKey(name: 'plan_name') String? planName,@JsonKey(name: 'plan_id')@_IntConverter() int? planId,@JsonKey(name: 'plan_description') String? planDescription,@JsonKey(name: 'is_subscribe')@_IntConverter() int? isSubscribe,@JsonKey(name: 'plandata') List<PlanData> plandata,@JsonKey(name: 'is_verify')@_IntConverter() int? isVerify,@JsonKey(name: 'coin')@_IntConverter() int? coin,@JsonKey(name: 'current_page')@_IntConverter() int currentPage,@JsonKey(name: 'has_more') bool hasMore
});




}
/// @nodoc
class _$HomeDataCopyWithImpl<$Res>
    implements $HomeDataCopyWith<$Res> {
  _$HomeDataCopyWithImpl(this._self, this._then);

  final HomeData _self;
  final $Res Function(HomeData) _then;

/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? responseCode = freezed,Object? result = freezed,Object? responseMsg = freezed,Object? profilelist = null,Object? currency = freezed,Object? totalliked = null,Object? directChat = freezed,Object? likeMenu = freezed,Object? audioVideo = freezed,Object? filterInclude = freezed,Object? chat = freezed,Object? planName = freezed,Object? planId = freezed,Object? planDescription = freezed,Object? isSubscribe = freezed,Object? plandata = null,Object? isVerify = freezed,Object? coin = freezed,Object? currentPage = null,Object? hasMore = null,}) {
  return _then(_self.copyWith(
responseCode: freezed == responseCode ? _self.responseCode : responseCode // ignore: cast_nullable_to_non_nullable
as int?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as bool?,responseMsg: freezed == responseMsg ? _self.responseMsg : responseMsg // ignore: cast_nullable_to_non_nullable
as String?,profilelist: null == profilelist ? _self.profilelist : profilelist // ignore: cast_nullable_to_non_nullable
as List<UserProfileData>,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,totalliked: null == totalliked ? _self.totalliked : totalliked // ignore: cast_nullable_to_non_nullable
as List<UserProfileData>,directChat: freezed == directChat ? _self.directChat : directChat // ignore: cast_nullable_to_non_nullable
as String?,likeMenu: freezed == likeMenu ? _self.likeMenu : likeMenu // ignore: cast_nullable_to_non_nullable
as String?,audioVideo: freezed == audioVideo ? _self.audioVideo : audioVideo // ignore: cast_nullable_to_non_nullable
as String?,filterInclude: freezed == filterInclude ? _self.filterInclude : filterInclude // ignore: cast_nullable_to_non_nullable
as String?,chat: freezed == chat ? _self.chat : chat // ignore: cast_nullable_to_non_nullable
as String?,planName: freezed == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String?,planId: freezed == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as int?,planDescription: freezed == planDescription ? _self.planDescription : planDescription // ignore: cast_nullable_to_non_nullable
as String?,isSubscribe: freezed == isSubscribe ? _self.isSubscribe : isSubscribe // ignore: cast_nullable_to_non_nullable
as int?,plandata: null == plandata ? _self.plandata : plandata // ignore: cast_nullable_to_non_nullable
as List<PlanData>,isVerify: freezed == isVerify ? _self.isVerify : isVerify // ignore: cast_nullable_to_non_nullable
as int?,coin: freezed == coin ? _self.coin : coin // ignore: cast_nullable_to_non_nullable
as int?,currentPage: null == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [HomeData].
extension HomeDataPatterns on HomeData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeData value)  $default,){
final _that = this;
switch (_that) {
case _HomeData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeData value)?  $default,){
final _that = this;
switch (_that) {
case _HomeData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'ResponseCode')@_IntConverter()  int? responseCode, @JsonKey(name: 'Result')  bool? result, @JsonKey(name: 'ResponseMsg')  String? responseMsg, @JsonKey(name: 'profilelist')  List<UserProfileData> profilelist, @JsonKey(name: 'currency')  String? currency, @JsonKey(name: 'totalliked')  List<UserProfileData> totalliked, @JsonKey(name: 'direct_chat')  String? directChat, @JsonKey(name: 'Like_menu')  String? likeMenu, @JsonKey(name: 'audio_video')  String? audioVideo, @JsonKey(name: 'filter_include')  String? filterInclude, @JsonKey(name: 'chat')  String? chat, @JsonKey(name: 'plan_name')  String? planName, @JsonKey(name: 'plan_id')@_IntConverter()  int? planId, @JsonKey(name: 'plan_description')  String? planDescription, @JsonKey(name: 'is_subscribe')@_IntConverter()  int? isSubscribe, @JsonKey(name: 'plandata')  List<PlanData> plandata, @JsonKey(name: 'is_verify')@_IntConverter()  int? isVerify, @JsonKey(name: 'coin')@_IntConverter()  int? coin, @JsonKey(name: 'current_page')@_IntConverter()  int currentPage, @JsonKey(name: 'has_more')  bool hasMore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeData() when $default != null:
return $default(_that.responseCode,_that.result,_that.responseMsg,_that.profilelist,_that.currency,_that.totalliked,_that.directChat,_that.likeMenu,_that.audioVideo,_that.filterInclude,_that.chat,_that.planName,_that.planId,_that.planDescription,_that.isSubscribe,_that.plandata,_that.isVerify,_that.coin,_that.currentPage,_that.hasMore);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'ResponseCode')@_IntConverter()  int? responseCode, @JsonKey(name: 'Result')  bool? result, @JsonKey(name: 'ResponseMsg')  String? responseMsg, @JsonKey(name: 'profilelist')  List<UserProfileData> profilelist, @JsonKey(name: 'currency')  String? currency, @JsonKey(name: 'totalliked')  List<UserProfileData> totalliked, @JsonKey(name: 'direct_chat')  String? directChat, @JsonKey(name: 'Like_menu')  String? likeMenu, @JsonKey(name: 'audio_video')  String? audioVideo, @JsonKey(name: 'filter_include')  String? filterInclude, @JsonKey(name: 'chat')  String? chat, @JsonKey(name: 'plan_name')  String? planName, @JsonKey(name: 'plan_id')@_IntConverter()  int? planId, @JsonKey(name: 'plan_description')  String? planDescription, @JsonKey(name: 'is_subscribe')@_IntConverter()  int? isSubscribe, @JsonKey(name: 'plandata')  List<PlanData> plandata, @JsonKey(name: 'is_verify')@_IntConverter()  int? isVerify, @JsonKey(name: 'coin')@_IntConverter()  int? coin, @JsonKey(name: 'current_page')@_IntConverter()  int currentPage, @JsonKey(name: 'has_more')  bool hasMore)  $default,) {final _that = this;
switch (_that) {
case _HomeData():
return $default(_that.responseCode,_that.result,_that.responseMsg,_that.profilelist,_that.currency,_that.totalliked,_that.directChat,_that.likeMenu,_that.audioVideo,_that.filterInclude,_that.chat,_that.planName,_that.planId,_that.planDescription,_that.isSubscribe,_that.plandata,_that.isVerify,_that.coin,_that.currentPage,_that.hasMore);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'ResponseCode')@_IntConverter()  int? responseCode, @JsonKey(name: 'Result')  bool? result, @JsonKey(name: 'ResponseMsg')  String? responseMsg, @JsonKey(name: 'profilelist')  List<UserProfileData> profilelist, @JsonKey(name: 'currency')  String? currency, @JsonKey(name: 'totalliked')  List<UserProfileData> totalliked, @JsonKey(name: 'direct_chat')  String? directChat, @JsonKey(name: 'Like_menu')  String? likeMenu, @JsonKey(name: 'audio_video')  String? audioVideo, @JsonKey(name: 'filter_include')  String? filterInclude, @JsonKey(name: 'chat')  String? chat, @JsonKey(name: 'plan_name')  String? planName, @JsonKey(name: 'plan_id')@_IntConverter()  int? planId, @JsonKey(name: 'plan_description')  String? planDescription, @JsonKey(name: 'is_subscribe')@_IntConverter()  int? isSubscribe, @JsonKey(name: 'plandata')  List<PlanData> plandata, @JsonKey(name: 'is_verify')@_IntConverter()  int? isVerify, @JsonKey(name: 'coin')@_IntConverter()  int? coin, @JsonKey(name: 'current_page')@_IntConverter()  int currentPage, @JsonKey(name: 'has_more')  bool hasMore)?  $default,) {final _that = this;
switch (_that) {
case _HomeData() when $default != null:
return $default(_that.responseCode,_that.result,_that.responseMsg,_that.profilelist,_that.currency,_that.totalliked,_that.directChat,_that.likeMenu,_that.audioVideo,_that.filterInclude,_that.chat,_that.planName,_that.planId,_that.planDescription,_that.isSubscribe,_that.plandata,_that.isVerify,_that.coin,_that.currentPage,_that.hasMore);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HomeData implements HomeData {
  const _HomeData({@JsonKey(name: 'ResponseCode')@_IntConverter() this.responseCode, @JsonKey(name: 'Result') this.result, @JsonKey(name: 'ResponseMsg') this.responseMsg, @JsonKey(name: 'profilelist') final  List<UserProfileData> profilelist = const [], @JsonKey(name: 'currency') this.currency, @JsonKey(name: 'totalliked') final  List<UserProfileData> totalliked = const [], @JsonKey(name: 'direct_chat') this.directChat, @JsonKey(name: 'Like_menu') this.likeMenu, @JsonKey(name: 'audio_video') this.audioVideo, @JsonKey(name: 'filter_include') this.filterInclude, @JsonKey(name: 'chat') this.chat, @JsonKey(name: 'plan_name') this.planName, @JsonKey(name: 'plan_id')@_IntConverter() this.planId, @JsonKey(name: 'plan_description') this.planDescription, @JsonKey(name: 'is_subscribe')@_IntConverter() this.isSubscribe, @JsonKey(name: 'plandata') final  List<PlanData> plandata = const [], @JsonKey(name: 'is_verify')@_IntConverter() this.isVerify, @JsonKey(name: 'coin')@_IntConverter() this.coin, @JsonKey(name: 'current_page')@_IntConverter() this.currentPage = 1, @JsonKey(name: 'has_more') this.hasMore = false}): _profilelist = profilelist,_totalliked = totalliked,_plandata = plandata;
  factory _HomeData.fromJson(Map<String, dynamic> json) => _$HomeDataFromJson(json);

@override@JsonKey(name: 'ResponseCode')@_IntConverter() final  int? responseCode;
@override@JsonKey(name: 'Result') final  bool? result;
@override@JsonKey(name: 'ResponseMsg') final  String? responseMsg;
 final  List<UserProfileData> _profilelist;
@override@JsonKey(name: 'profilelist') List<UserProfileData> get profilelist {
  if (_profilelist is EqualUnmodifiableListView) return _profilelist;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_profilelist);
}

@override@JsonKey(name: 'currency') final  String? currency;
 final  List<UserProfileData> _totalliked;
@override@JsonKey(name: 'totalliked') List<UserProfileData> get totalliked {
  if (_totalliked is EqualUnmodifiableListView) return _totalliked;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_totalliked);
}

@override@JsonKey(name: 'direct_chat') final  String? directChat;
@override@JsonKey(name: 'Like_menu') final  String? likeMenu;
@override@JsonKey(name: 'audio_video') final  String? audioVideo;
@override@JsonKey(name: 'filter_include') final  String? filterInclude;
@override@JsonKey(name: 'chat') final  String? chat;
@override@JsonKey(name: 'plan_name') final  String? planName;
@override@JsonKey(name: 'plan_id')@_IntConverter() final  int? planId;
@override@JsonKey(name: 'plan_description') final  String? planDescription;
@override@JsonKey(name: 'is_subscribe')@_IntConverter() final  int? isSubscribe;
 final  List<PlanData> _plandata;
@override@JsonKey(name: 'plandata') List<PlanData> get plandata {
  if (_plandata is EqualUnmodifiableListView) return _plandata;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_plandata);
}

@override@JsonKey(name: 'is_verify')@_IntConverter() final  int? isVerify;
@override@JsonKey(name: 'coin')@_IntConverter() final  int? coin;
@override@JsonKey(name: 'current_page')@_IntConverter() final  int currentPage;
@override@JsonKey(name: 'has_more') final  bool hasMore;

/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeDataCopyWith<_HomeData> get copyWith => __$HomeDataCopyWithImpl<_HomeData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HomeDataToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeData&&(identical(other.responseCode, responseCode) || other.responseCode == responseCode)&&(identical(other.result, result) || other.result == result)&&(identical(other.responseMsg, responseMsg) || other.responseMsg == responseMsg)&&const DeepCollectionEquality().equals(other._profilelist, _profilelist)&&(identical(other.currency, currency) || other.currency == currency)&&const DeepCollectionEquality().equals(other._totalliked, _totalliked)&&(identical(other.directChat, directChat) || other.directChat == directChat)&&(identical(other.likeMenu, likeMenu) || other.likeMenu == likeMenu)&&(identical(other.audioVideo, audioVideo) || other.audioVideo == audioVideo)&&(identical(other.filterInclude, filterInclude) || other.filterInclude == filterInclude)&&(identical(other.chat, chat) || other.chat == chat)&&(identical(other.planName, planName) || other.planName == planName)&&(identical(other.planId, planId) || other.planId == planId)&&(identical(other.planDescription, planDescription) || other.planDescription == planDescription)&&(identical(other.isSubscribe, isSubscribe) || other.isSubscribe == isSubscribe)&&const DeepCollectionEquality().equals(other._plandata, _plandata)&&(identical(other.isVerify, isVerify) || other.isVerify == isVerify)&&(identical(other.coin, coin) || other.coin == coin)&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,responseCode,result,responseMsg,const DeepCollectionEquality().hash(_profilelist),currency,const DeepCollectionEquality().hash(_totalliked),directChat,likeMenu,audioVideo,filterInclude,chat,planName,planId,planDescription,isSubscribe,const DeepCollectionEquality().hash(_plandata),isVerify,coin,currentPage,hasMore]);

@override
String toString() {
  return 'HomeData(responseCode: $responseCode, result: $result, responseMsg: $responseMsg, profilelist: $profilelist, currency: $currency, totalliked: $totalliked, directChat: $directChat, likeMenu: $likeMenu, audioVideo: $audioVideo, filterInclude: $filterInclude, chat: $chat, planName: $planName, planId: $planId, planDescription: $planDescription, isSubscribe: $isSubscribe, plandata: $plandata, isVerify: $isVerify, coin: $coin, currentPage: $currentPage, hasMore: $hasMore)';
}


}

/// @nodoc
abstract mixin class _$HomeDataCopyWith<$Res> implements $HomeDataCopyWith<$Res> {
  factory _$HomeDataCopyWith(_HomeData value, $Res Function(_HomeData) _then) = __$HomeDataCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'ResponseCode')@_IntConverter() int? responseCode,@JsonKey(name: 'Result') bool? result,@JsonKey(name: 'ResponseMsg') String? responseMsg,@JsonKey(name: 'profilelist') List<UserProfileData> profilelist,@JsonKey(name: 'currency') String? currency,@JsonKey(name: 'totalliked') List<UserProfileData> totalliked,@JsonKey(name: 'direct_chat') String? directChat,@JsonKey(name: 'Like_menu') String? likeMenu,@JsonKey(name: 'audio_video') String? audioVideo,@JsonKey(name: 'filter_include') String? filterInclude,@JsonKey(name: 'chat') String? chat,@JsonKey(name: 'plan_name') String? planName,@JsonKey(name: 'plan_id')@_IntConverter() int? planId,@JsonKey(name: 'plan_description') String? planDescription,@JsonKey(name: 'is_subscribe')@_IntConverter() int? isSubscribe,@JsonKey(name: 'plandata') List<PlanData> plandata,@JsonKey(name: 'is_verify')@_IntConverter() int? isVerify,@JsonKey(name: 'coin')@_IntConverter() int? coin,@JsonKey(name: 'current_page')@_IntConverter() int currentPage,@JsonKey(name: 'has_more') bool hasMore
});




}
/// @nodoc
class __$HomeDataCopyWithImpl<$Res>
    implements _$HomeDataCopyWith<$Res> {
  __$HomeDataCopyWithImpl(this._self, this._then);

  final _HomeData _self;
  final $Res Function(_HomeData) _then;

/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? responseCode = freezed,Object? result = freezed,Object? responseMsg = freezed,Object? profilelist = null,Object? currency = freezed,Object? totalliked = null,Object? directChat = freezed,Object? likeMenu = freezed,Object? audioVideo = freezed,Object? filterInclude = freezed,Object? chat = freezed,Object? planName = freezed,Object? planId = freezed,Object? planDescription = freezed,Object? isSubscribe = freezed,Object? plandata = null,Object? isVerify = freezed,Object? coin = freezed,Object? currentPage = null,Object? hasMore = null,}) {
  return _then(_HomeData(
responseCode: freezed == responseCode ? _self.responseCode : responseCode // ignore: cast_nullable_to_non_nullable
as int?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as bool?,responseMsg: freezed == responseMsg ? _self.responseMsg : responseMsg // ignore: cast_nullable_to_non_nullable
as String?,profilelist: null == profilelist ? _self._profilelist : profilelist // ignore: cast_nullable_to_non_nullable
as List<UserProfileData>,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,totalliked: null == totalliked ? _self._totalliked : totalliked // ignore: cast_nullable_to_non_nullable
as List<UserProfileData>,directChat: freezed == directChat ? _self.directChat : directChat // ignore: cast_nullable_to_non_nullable
as String?,likeMenu: freezed == likeMenu ? _self.likeMenu : likeMenu // ignore: cast_nullable_to_non_nullable
as String?,audioVideo: freezed == audioVideo ? _self.audioVideo : audioVideo // ignore: cast_nullable_to_non_nullable
as String?,filterInclude: freezed == filterInclude ? _self.filterInclude : filterInclude // ignore: cast_nullable_to_non_nullable
as String?,chat: freezed == chat ? _self.chat : chat // ignore: cast_nullable_to_non_nullable
as String?,planName: freezed == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String?,planId: freezed == planId ? _self.planId : planId // ignore: cast_nullable_to_non_nullable
as int?,planDescription: freezed == planDescription ? _self.planDescription : planDescription // ignore: cast_nullable_to_non_nullable
as String?,isSubscribe: freezed == isSubscribe ? _self.isSubscribe : isSubscribe // ignore: cast_nullable_to_non_nullable
as int?,plandata: null == plandata ? _self._plandata : plandata // ignore: cast_nullable_to_non_nullable
as List<PlanData>,isVerify: freezed == isVerify ? _self.isVerify : isVerify // ignore: cast_nullable_to_non_nullable
as int?,coin: freezed == coin ? _self.coin : coin // ignore: cast_nullable_to_non_nullable
as int?,currentPage: null == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$UserProfileData {

@JsonKey(name: 'profile_id')@_IntConverter() int? get profileId;@JsonKey(name: 'profile_name') String? get profileName;@JsonKey(name: 'is_subscribe')@_IntConverter() int? get isSubscribe;@JsonKey(name: 'current_role') String? get currentRole;@JsonKey(name: 'profile_bio') String? get profileBio;@JsonKey(name: 'is_verify')@_IntConverter() int? get isVerify;@JsonKey(name: 'profile_age') String? get profileAge;@JsonKey(name: 'profile_distance') String? get profileDistance;@JsonKey(name: 'profile_images')@_NullableJsonListConverter() List<String>? get profileImages;@JsonKey(name: 'profileInterests')@_NullableJsonListConverter() List<String>? get profileInterests;@JsonKey(name: 'looking_for')@_NullableJsonListConverter() List<String>? get lookingFor;@JsonKey(name: 'profileOccupation') String? get profileOccupation;@JsonKey(name: 'profileCompany') String? get profileCompany;@JsonKey(name: 'profileConnections')@_IntConverter() int? get profileConnections;@JsonKey(name: 'match_ratio')@_IntConverter() int? get matchRatio;@JsonKey(name: 'profileIndustry') String? get profileIndustry;@JsonKey(name: 'profileSkills')@_NullableJsonListConverter() List<String>? get profileSkills;@JsonKey(name: 'profileLanguages')@_NullableJsonListConverter() List<String>? get profileLanguages;@JsonKey(name: 'profileExperience') String? get profileExperience;@JsonKey(name: 'instagram_url') String? get instagramUrl;@JsonKey(name: 'linkedin_url') String? get linkedinUrl;
/// Create a copy of UserProfileData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserProfileDataCopyWith<UserProfileData> get copyWith => _$UserProfileDataCopyWithImpl<UserProfileData>(this as UserProfileData, _$identity);

  /// Serializes this UserProfileData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserProfileData&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.profileName, profileName) || other.profileName == profileName)&&(identical(other.isSubscribe, isSubscribe) || other.isSubscribe == isSubscribe)&&(identical(other.currentRole, currentRole) || other.currentRole == currentRole)&&(identical(other.profileBio, profileBio) || other.profileBio == profileBio)&&(identical(other.isVerify, isVerify) || other.isVerify == isVerify)&&(identical(other.profileAge, profileAge) || other.profileAge == profileAge)&&(identical(other.profileDistance, profileDistance) || other.profileDistance == profileDistance)&&const DeepCollectionEquality().equals(other.profileImages, profileImages)&&const DeepCollectionEquality().equals(other.profileInterests, profileInterests)&&const DeepCollectionEquality().equals(other.lookingFor, lookingFor)&&(identical(other.profileOccupation, profileOccupation) || other.profileOccupation == profileOccupation)&&(identical(other.profileCompany, profileCompany) || other.profileCompany == profileCompany)&&(identical(other.profileConnections, profileConnections) || other.profileConnections == profileConnections)&&(identical(other.matchRatio, matchRatio) || other.matchRatio == matchRatio)&&(identical(other.profileIndustry, profileIndustry) || other.profileIndustry == profileIndustry)&&const DeepCollectionEquality().equals(other.profileSkills, profileSkills)&&const DeepCollectionEquality().equals(other.profileLanguages, profileLanguages)&&(identical(other.profileExperience, profileExperience) || other.profileExperience == profileExperience)&&(identical(other.instagramUrl, instagramUrl) || other.instagramUrl == instagramUrl)&&(identical(other.linkedinUrl, linkedinUrl) || other.linkedinUrl == linkedinUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,profileId,profileName,isSubscribe,currentRole,profileBio,isVerify,profileAge,profileDistance,const DeepCollectionEquality().hash(profileImages),const DeepCollectionEquality().hash(profileInterests),const DeepCollectionEquality().hash(lookingFor),profileOccupation,profileCompany,profileConnections,matchRatio,profileIndustry,const DeepCollectionEquality().hash(profileSkills),const DeepCollectionEquality().hash(profileLanguages),profileExperience,instagramUrl,linkedinUrl]);

@override
String toString() {
  return 'UserProfileData(profileId: $profileId, profileName: $profileName, isSubscribe: $isSubscribe, currentRole: $currentRole, profileBio: $profileBio, isVerify: $isVerify, profileAge: $profileAge, profileDistance: $profileDistance, profileImages: $profileImages, profileInterests: $profileInterests, lookingFor: $lookingFor, profileOccupation: $profileOccupation, profileCompany: $profileCompany, profileConnections: $profileConnections, matchRatio: $matchRatio, profileIndustry: $profileIndustry, profileSkills: $profileSkills, profileLanguages: $profileLanguages, profileExperience: $profileExperience, instagramUrl: $instagramUrl, linkedinUrl: $linkedinUrl)';
}


}

/// @nodoc
abstract mixin class $UserProfileDataCopyWith<$Res>  {
  factory $UserProfileDataCopyWith(UserProfileData value, $Res Function(UserProfileData) _then) = _$UserProfileDataCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'profile_id')@_IntConverter() int? profileId,@JsonKey(name: 'profile_name') String? profileName,@JsonKey(name: 'is_subscribe')@_IntConverter() int? isSubscribe,@JsonKey(name: 'current_role') String? currentRole,@JsonKey(name: 'profile_bio') String? profileBio,@JsonKey(name: 'is_verify')@_IntConverter() int? isVerify,@JsonKey(name: 'profile_age') String? profileAge,@JsonKey(name: 'profile_distance') String? profileDistance,@JsonKey(name: 'profile_images')@_NullableJsonListConverter() List<String>? profileImages,@JsonKey(name: 'profileInterests')@_NullableJsonListConverter() List<String>? profileInterests,@JsonKey(name: 'looking_for')@_NullableJsonListConverter() List<String>? lookingFor,@JsonKey(name: 'profileOccupation') String? profileOccupation,@JsonKey(name: 'profileCompany') String? profileCompany,@JsonKey(name: 'profileConnections')@_IntConverter() int? profileConnections,@JsonKey(name: 'match_ratio')@_IntConverter() int? matchRatio,@JsonKey(name: 'profileIndustry') String? profileIndustry,@JsonKey(name: 'profileSkills')@_NullableJsonListConverter() List<String>? profileSkills,@JsonKey(name: 'profileLanguages')@_NullableJsonListConverter() List<String>? profileLanguages,@JsonKey(name: 'profileExperience') String? profileExperience,@JsonKey(name: 'instagram_url') String? instagramUrl,@JsonKey(name: 'linkedin_url') String? linkedinUrl
});




}
/// @nodoc
class _$UserProfileDataCopyWithImpl<$Res>
    implements $UserProfileDataCopyWith<$Res> {
  _$UserProfileDataCopyWithImpl(this._self, this._then);

  final UserProfileData _self;
  final $Res Function(UserProfileData) _then;

/// Create a copy of UserProfileData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? profileId = freezed,Object? profileName = freezed,Object? isSubscribe = freezed,Object? currentRole = freezed,Object? profileBio = freezed,Object? isVerify = freezed,Object? profileAge = freezed,Object? profileDistance = freezed,Object? profileImages = freezed,Object? profileInterests = freezed,Object? lookingFor = freezed,Object? profileOccupation = freezed,Object? profileCompany = freezed,Object? profileConnections = freezed,Object? matchRatio = freezed,Object? profileIndustry = freezed,Object? profileSkills = freezed,Object? profileLanguages = freezed,Object? profileExperience = freezed,Object? instagramUrl = freezed,Object? linkedinUrl = freezed,}) {
  return _then(_self.copyWith(
profileId: freezed == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as int?,profileName: freezed == profileName ? _self.profileName : profileName // ignore: cast_nullable_to_non_nullable
as String?,isSubscribe: freezed == isSubscribe ? _self.isSubscribe : isSubscribe // ignore: cast_nullable_to_non_nullable
as int?,currentRole: freezed == currentRole ? _self.currentRole : currentRole // ignore: cast_nullable_to_non_nullable
as String?,profileBio: freezed == profileBio ? _self.profileBio : profileBio // ignore: cast_nullable_to_non_nullable
as String?,isVerify: freezed == isVerify ? _self.isVerify : isVerify // ignore: cast_nullable_to_non_nullable
as int?,profileAge: freezed == profileAge ? _self.profileAge : profileAge // ignore: cast_nullable_to_non_nullable
as String?,profileDistance: freezed == profileDistance ? _self.profileDistance : profileDistance // ignore: cast_nullable_to_non_nullable
as String?,profileImages: freezed == profileImages ? _self.profileImages : profileImages // ignore: cast_nullable_to_non_nullable
as List<String>?,profileInterests: freezed == profileInterests ? _self.profileInterests : profileInterests // ignore: cast_nullable_to_non_nullable
as List<String>?,lookingFor: freezed == lookingFor ? _self.lookingFor : lookingFor // ignore: cast_nullable_to_non_nullable
as List<String>?,profileOccupation: freezed == profileOccupation ? _self.profileOccupation : profileOccupation // ignore: cast_nullable_to_non_nullable
as String?,profileCompany: freezed == profileCompany ? _self.profileCompany : profileCompany // ignore: cast_nullable_to_non_nullable
as String?,profileConnections: freezed == profileConnections ? _self.profileConnections : profileConnections // ignore: cast_nullable_to_non_nullable
as int?,matchRatio: freezed == matchRatio ? _self.matchRatio : matchRatio // ignore: cast_nullable_to_non_nullable
as int?,profileIndustry: freezed == profileIndustry ? _self.profileIndustry : profileIndustry // ignore: cast_nullable_to_non_nullable
as String?,profileSkills: freezed == profileSkills ? _self.profileSkills : profileSkills // ignore: cast_nullable_to_non_nullable
as List<String>?,profileLanguages: freezed == profileLanguages ? _self.profileLanguages : profileLanguages // ignore: cast_nullable_to_non_nullable
as List<String>?,profileExperience: freezed == profileExperience ? _self.profileExperience : profileExperience // ignore: cast_nullable_to_non_nullable
as String?,instagramUrl: freezed == instagramUrl ? _self.instagramUrl : instagramUrl // ignore: cast_nullable_to_non_nullable
as String?,linkedinUrl: freezed == linkedinUrl ? _self.linkedinUrl : linkedinUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UserProfileData].
extension UserProfileDataPatterns on UserProfileData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserProfileData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserProfileData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserProfileData value)  $default,){
final _that = this;
switch (_that) {
case _UserProfileData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserProfileData value)?  $default,){
final _that = this;
switch (_that) {
case _UserProfileData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'profile_id')@_IntConverter()  int? profileId, @JsonKey(name: 'profile_name')  String? profileName, @JsonKey(name: 'is_subscribe')@_IntConverter()  int? isSubscribe, @JsonKey(name: 'current_role')  String? currentRole, @JsonKey(name: 'profile_bio')  String? profileBio, @JsonKey(name: 'is_verify')@_IntConverter()  int? isVerify, @JsonKey(name: 'profile_age')  String? profileAge, @JsonKey(name: 'profile_distance')  String? profileDistance, @JsonKey(name: 'profile_images')@_NullableJsonListConverter()  List<String>? profileImages, @JsonKey(name: 'profileInterests')@_NullableJsonListConverter()  List<String>? profileInterests, @JsonKey(name: 'looking_for')@_NullableJsonListConverter()  List<String>? lookingFor, @JsonKey(name: 'profileOccupation')  String? profileOccupation, @JsonKey(name: 'profileCompany')  String? profileCompany, @JsonKey(name: 'profileConnections')@_IntConverter()  int? profileConnections, @JsonKey(name: 'match_ratio')@_IntConverter()  int? matchRatio, @JsonKey(name: 'profileIndustry')  String? profileIndustry, @JsonKey(name: 'profileSkills')@_NullableJsonListConverter()  List<String>? profileSkills, @JsonKey(name: 'profileLanguages')@_NullableJsonListConverter()  List<String>? profileLanguages, @JsonKey(name: 'profileExperience')  String? profileExperience, @JsonKey(name: 'instagram_url')  String? instagramUrl, @JsonKey(name: 'linkedin_url')  String? linkedinUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserProfileData() when $default != null:
return $default(_that.profileId,_that.profileName,_that.isSubscribe,_that.currentRole,_that.profileBio,_that.isVerify,_that.profileAge,_that.profileDistance,_that.profileImages,_that.profileInterests,_that.lookingFor,_that.profileOccupation,_that.profileCompany,_that.profileConnections,_that.matchRatio,_that.profileIndustry,_that.profileSkills,_that.profileLanguages,_that.profileExperience,_that.instagramUrl,_that.linkedinUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'profile_id')@_IntConverter()  int? profileId, @JsonKey(name: 'profile_name')  String? profileName, @JsonKey(name: 'is_subscribe')@_IntConverter()  int? isSubscribe, @JsonKey(name: 'current_role')  String? currentRole, @JsonKey(name: 'profile_bio')  String? profileBio, @JsonKey(name: 'is_verify')@_IntConverter()  int? isVerify, @JsonKey(name: 'profile_age')  String? profileAge, @JsonKey(name: 'profile_distance')  String? profileDistance, @JsonKey(name: 'profile_images')@_NullableJsonListConverter()  List<String>? profileImages, @JsonKey(name: 'profileInterests')@_NullableJsonListConverter()  List<String>? profileInterests, @JsonKey(name: 'looking_for')@_NullableJsonListConverter()  List<String>? lookingFor, @JsonKey(name: 'profileOccupation')  String? profileOccupation, @JsonKey(name: 'profileCompany')  String? profileCompany, @JsonKey(name: 'profileConnections')@_IntConverter()  int? profileConnections, @JsonKey(name: 'match_ratio')@_IntConverter()  int? matchRatio, @JsonKey(name: 'profileIndustry')  String? profileIndustry, @JsonKey(name: 'profileSkills')@_NullableJsonListConverter()  List<String>? profileSkills, @JsonKey(name: 'profileLanguages')@_NullableJsonListConverter()  List<String>? profileLanguages, @JsonKey(name: 'profileExperience')  String? profileExperience, @JsonKey(name: 'instagram_url')  String? instagramUrl, @JsonKey(name: 'linkedin_url')  String? linkedinUrl)  $default,) {final _that = this;
switch (_that) {
case _UserProfileData():
return $default(_that.profileId,_that.profileName,_that.isSubscribe,_that.currentRole,_that.profileBio,_that.isVerify,_that.profileAge,_that.profileDistance,_that.profileImages,_that.profileInterests,_that.lookingFor,_that.profileOccupation,_that.profileCompany,_that.profileConnections,_that.matchRatio,_that.profileIndustry,_that.profileSkills,_that.profileLanguages,_that.profileExperience,_that.instagramUrl,_that.linkedinUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'profile_id')@_IntConverter()  int? profileId, @JsonKey(name: 'profile_name')  String? profileName, @JsonKey(name: 'is_subscribe')@_IntConverter()  int? isSubscribe, @JsonKey(name: 'current_role')  String? currentRole, @JsonKey(name: 'profile_bio')  String? profileBio, @JsonKey(name: 'is_verify')@_IntConverter()  int? isVerify, @JsonKey(name: 'profile_age')  String? profileAge, @JsonKey(name: 'profile_distance')  String? profileDistance, @JsonKey(name: 'profile_images')@_NullableJsonListConverter()  List<String>? profileImages, @JsonKey(name: 'profileInterests')@_NullableJsonListConverter()  List<String>? profileInterests, @JsonKey(name: 'looking_for')@_NullableJsonListConverter()  List<String>? lookingFor, @JsonKey(name: 'profileOccupation')  String? profileOccupation, @JsonKey(name: 'profileCompany')  String? profileCompany, @JsonKey(name: 'profileConnections')@_IntConverter()  int? profileConnections, @JsonKey(name: 'match_ratio')@_IntConverter()  int? matchRatio, @JsonKey(name: 'profileIndustry')  String? profileIndustry, @JsonKey(name: 'profileSkills')@_NullableJsonListConverter()  List<String>? profileSkills, @JsonKey(name: 'profileLanguages')@_NullableJsonListConverter()  List<String>? profileLanguages, @JsonKey(name: 'profileExperience')  String? profileExperience, @JsonKey(name: 'instagram_url')  String? instagramUrl, @JsonKey(name: 'linkedin_url')  String? linkedinUrl)?  $default,) {final _that = this;
switch (_that) {
case _UserProfileData() when $default != null:
return $default(_that.profileId,_that.profileName,_that.isSubscribe,_that.currentRole,_that.profileBio,_that.isVerify,_that.profileAge,_that.profileDistance,_that.profileImages,_that.profileInterests,_that.lookingFor,_that.profileOccupation,_that.profileCompany,_that.profileConnections,_that.matchRatio,_that.profileIndustry,_that.profileSkills,_that.profileLanguages,_that.profileExperience,_that.instagramUrl,_that.linkedinUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserProfileData implements UserProfileData {
  const _UserProfileData({@JsonKey(name: 'profile_id')@_IntConverter() this.profileId, @JsonKey(name: 'profile_name') this.profileName, @JsonKey(name: 'is_subscribe')@_IntConverter() this.isSubscribe, @JsonKey(name: 'current_role') this.currentRole, @JsonKey(name: 'profile_bio') this.profileBio, @JsonKey(name: 'is_verify')@_IntConverter() this.isVerify, @JsonKey(name: 'profile_age') this.profileAge, @JsonKey(name: 'profile_distance') this.profileDistance, @JsonKey(name: 'profile_images')@_NullableJsonListConverter() final  List<String>? profileImages, @JsonKey(name: 'profileInterests')@_NullableJsonListConverter() final  List<String>? profileInterests, @JsonKey(name: 'looking_for')@_NullableJsonListConverter() final  List<String>? lookingFor, @JsonKey(name: 'profileOccupation') this.profileOccupation, @JsonKey(name: 'profileCompany') this.profileCompany, @JsonKey(name: 'profileConnections')@_IntConverter() this.profileConnections, @JsonKey(name: 'match_ratio')@_IntConverter() this.matchRatio, @JsonKey(name: 'profileIndustry') this.profileIndustry, @JsonKey(name: 'profileSkills')@_NullableJsonListConverter() final  List<String>? profileSkills, @JsonKey(name: 'profileLanguages')@_NullableJsonListConverter() final  List<String>? profileLanguages, @JsonKey(name: 'profileExperience') this.profileExperience, @JsonKey(name: 'instagram_url') this.instagramUrl, @JsonKey(name: 'linkedin_url') this.linkedinUrl}): _profileImages = profileImages,_profileInterests = profileInterests,_lookingFor = lookingFor,_profileSkills = profileSkills,_profileLanguages = profileLanguages;
  factory _UserProfileData.fromJson(Map<String, dynamic> json) => _$UserProfileDataFromJson(json);

@override@JsonKey(name: 'profile_id')@_IntConverter() final  int? profileId;
@override@JsonKey(name: 'profile_name') final  String? profileName;
@override@JsonKey(name: 'is_subscribe')@_IntConverter() final  int? isSubscribe;
@override@JsonKey(name: 'current_role') final  String? currentRole;
@override@JsonKey(name: 'profile_bio') final  String? profileBio;
@override@JsonKey(name: 'is_verify')@_IntConverter() final  int? isVerify;
@override@JsonKey(name: 'profile_age') final  String? profileAge;
@override@JsonKey(name: 'profile_distance') final  String? profileDistance;
 final  List<String>? _profileImages;
@override@JsonKey(name: 'profile_images')@_NullableJsonListConverter() List<String>? get profileImages {
  final value = _profileImages;
  if (value == null) return null;
  if (_profileImages is EqualUnmodifiableListView) return _profileImages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<String>? _profileInterests;
@override@JsonKey(name: 'profileInterests')@_NullableJsonListConverter() List<String>? get profileInterests {
  final value = _profileInterests;
  if (value == null) return null;
  if (_profileInterests is EqualUnmodifiableListView) return _profileInterests;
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

@override@JsonKey(name: 'profileOccupation') final  String? profileOccupation;
@override@JsonKey(name: 'profileCompany') final  String? profileCompany;
@override@JsonKey(name: 'profileConnections')@_IntConverter() final  int? profileConnections;
@override@JsonKey(name: 'match_ratio')@_IntConverter() final  int? matchRatio;
@override@JsonKey(name: 'profileIndustry') final  String? profileIndustry;
 final  List<String>? _profileSkills;
@override@JsonKey(name: 'profileSkills')@_NullableJsonListConverter() List<String>? get profileSkills {
  final value = _profileSkills;
  if (value == null) return null;
  if (_profileSkills is EqualUnmodifiableListView) return _profileSkills;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<String>? _profileLanguages;
@override@JsonKey(name: 'profileLanguages')@_NullableJsonListConverter() List<String>? get profileLanguages {
  final value = _profileLanguages;
  if (value == null) return null;
  if (_profileLanguages is EqualUnmodifiableListView) return _profileLanguages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'profileExperience') final  String? profileExperience;
@override@JsonKey(name: 'instagram_url') final  String? instagramUrl;
@override@JsonKey(name: 'linkedin_url') final  String? linkedinUrl;

/// Create a copy of UserProfileData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserProfileDataCopyWith<_UserProfileData> get copyWith => __$UserProfileDataCopyWithImpl<_UserProfileData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserProfileDataToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserProfileData&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.profileName, profileName) || other.profileName == profileName)&&(identical(other.isSubscribe, isSubscribe) || other.isSubscribe == isSubscribe)&&(identical(other.currentRole, currentRole) || other.currentRole == currentRole)&&(identical(other.profileBio, profileBio) || other.profileBio == profileBio)&&(identical(other.isVerify, isVerify) || other.isVerify == isVerify)&&(identical(other.profileAge, profileAge) || other.profileAge == profileAge)&&(identical(other.profileDistance, profileDistance) || other.profileDistance == profileDistance)&&const DeepCollectionEquality().equals(other._profileImages, _profileImages)&&const DeepCollectionEquality().equals(other._profileInterests, _profileInterests)&&const DeepCollectionEquality().equals(other._lookingFor, _lookingFor)&&(identical(other.profileOccupation, profileOccupation) || other.profileOccupation == profileOccupation)&&(identical(other.profileCompany, profileCompany) || other.profileCompany == profileCompany)&&(identical(other.profileConnections, profileConnections) || other.profileConnections == profileConnections)&&(identical(other.matchRatio, matchRatio) || other.matchRatio == matchRatio)&&(identical(other.profileIndustry, profileIndustry) || other.profileIndustry == profileIndustry)&&const DeepCollectionEquality().equals(other._profileSkills, _profileSkills)&&const DeepCollectionEquality().equals(other._profileLanguages, _profileLanguages)&&(identical(other.profileExperience, profileExperience) || other.profileExperience == profileExperience)&&(identical(other.instagramUrl, instagramUrl) || other.instagramUrl == instagramUrl)&&(identical(other.linkedinUrl, linkedinUrl) || other.linkedinUrl == linkedinUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,profileId,profileName,isSubscribe,currentRole,profileBio,isVerify,profileAge,profileDistance,const DeepCollectionEquality().hash(_profileImages),const DeepCollectionEquality().hash(_profileInterests),const DeepCollectionEquality().hash(_lookingFor),profileOccupation,profileCompany,profileConnections,matchRatio,profileIndustry,const DeepCollectionEquality().hash(_profileSkills),const DeepCollectionEquality().hash(_profileLanguages),profileExperience,instagramUrl,linkedinUrl]);

@override
String toString() {
  return 'UserProfileData(profileId: $profileId, profileName: $profileName, isSubscribe: $isSubscribe, currentRole: $currentRole, profileBio: $profileBio, isVerify: $isVerify, profileAge: $profileAge, profileDistance: $profileDistance, profileImages: $profileImages, profileInterests: $profileInterests, lookingFor: $lookingFor, profileOccupation: $profileOccupation, profileCompany: $profileCompany, profileConnections: $profileConnections, matchRatio: $matchRatio, profileIndustry: $profileIndustry, profileSkills: $profileSkills, profileLanguages: $profileLanguages, profileExperience: $profileExperience, instagramUrl: $instagramUrl, linkedinUrl: $linkedinUrl)';
}


}

/// @nodoc
abstract mixin class _$UserProfileDataCopyWith<$Res> implements $UserProfileDataCopyWith<$Res> {
  factory _$UserProfileDataCopyWith(_UserProfileData value, $Res Function(_UserProfileData) _then) = __$UserProfileDataCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'profile_id')@_IntConverter() int? profileId,@JsonKey(name: 'profile_name') String? profileName,@JsonKey(name: 'is_subscribe')@_IntConverter() int? isSubscribe,@JsonKey(name: 'current_role') String? currentRole,@JsonKey(name: 'profile_bio') String? profileBio,@JsonKey(name: 'is_verify')@_IntConverter() int? isVerify,@JsonKey(name: 'profile_age') String? profileAge,@JsonKey(name: 'profile_distance') String? profileDistance,@JsonKey(name: 'profile_images')@_NullableJsonListConverter() List<String>? profileImages,@JsonKey(name: 'profileInterests')@_NullableJsonListConverter() List<String>? profileInterests,@JsonKey(name: 'looking_for')@_NullableJsonListConverter() List<String>? lookingFor,@JsonKey(name: 'profileOccupation') String? profileOccupation,@JsonKey(name: 'profileCompany') String? profileCompany,@JsonKey(name: 'profileConnections')@_IntConverter() int? profileConnections,@JsonKey(name: 'match_ratio')@_IntConverter() int? matchRatio,@JsonKey(name: 'profileIndustry') String? profileIndustry,@JsonKey(name: 'profileSkills')@_NullableJsonListConverter() List<String>? profileSkills,@JsonKey(name: 'profileLanguages')@_NullableJsonListConverter() List<String>? profileLanguages,@JsonKey(name: 'profileExperience') String? profileExperience,@JsonKey(name: 'instagram_url') String? instagramUrl,@JsonKey(name: 'linkedin_url') String? linkedinUrl
});




}
/// @nodoc
class __$UserProfileDataCopyWithImpl<$Res>
    implements _$UserProfileDataCopyWith<$Res> {
  __$UserProfileDataCopyWithImpl(this._self, this._then);

  final _UserProfileData _self;
  final $Res Function(_UserProfileData) _then;

/// Create a copy of UserProfileData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? profileId = freezed,Object? profileName = freezed,Object? isSubscribe = freezed,Object? currentRole = freezed,Object? profileBio = freezed,Object? isVerify = freezed,Object? profileAge = freezed,Object? profileDistance = freezed,Object? profileImages = freezed,Object? profileInterests = freezed,Object? lookingFor = freezed,Object? profileOccupation = freezed,Object? profileCompany = freezed,Object? profileConnections = freezed,Object? matchRatio = freezed,Object? profileIndustry = freezed,Object? profileSkills = freezed,Object? profileLanguages = freezed,Object? profileExperience = freezed,Object? instagramUrl = freezed,Object? linkedinUrl = freezed,}) {
  return _then(_UserProfileData(
profileId: freezed == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as int?,profileName: freezed == profileName ? _self.profileName : profileName // ignore: cast_nullable_to_non_nullable
as String?,isSubscribe: freezed == isSubscribe ? _self.isSubscribe : isSubscribe // ignore: cast_nullable_to_non_nullable
as int?,currentRole: freezed == currentRole ? _self.currentRole : currentRole // ignore: cast_nullable_to_non_nullable
as String?,profileBio: freezed == profileBio ? _self.profileBio : profileBio // ignore: cast_nullable_to_non_nullable
as String?,isVerify: freezed == isVerify ? _self.isVerify : isVerify // ignore: cast_nullable_to_non_nullable
as int?,profileAge: freezed == profileAge ? _self.profileAge : profileAge // ignore: cast_nullable_to_non_nullable
as String?,profileDistance: freezed == profileDistance ? _self.profileDistance : profileDistance // ignore: cast_nullable_to_non_nullable
as String?,profileImages: freezed == profileImages ? _self._profileImages : profileImages // ignore: cast_nullable_to_non_nullable
as List<String>?,profileInterests: freezed == profileInterests ? _self._profileInterests : profileInterests // ignore: cast_nullable_to_non_nullable
as List<String>?,lookingFor: freezed == lookingFor ? _self._lookingFor : lookingFor // ignore: cast_nullable_to_non_nullable
as List<String>?,profileOccupation: freezed == profileOccupation ? _self.profileOccupation : profileOccupation // ignore: cast_nullable_to_non_nullable
as String?,profileCompany: freezed == profileCompany ? _self.profileCompany : profileCompany // ignore: cast_nullable_to_non_nullable
as String?,profileConnections: freezed == profileConnections ? _self.profileConnections : profileConnections // ignore: cast_nullable_to_non_nullable
as int?,matchRatio: freezed == matchRatio ? _self.matchRatio : matchRatio // ignore: cast_nullable_to_non_nullable
as int?,profileIndustry: freezed == profileIndustry ? _self.profileIndustry : profileIndustry // ignore: cast_nullable_to_non_nullable
as String?,profileSkills: freezed == profileSkills ? _self._profileSkills : profileSkills // ignore: cast_nullable_to_non_nullable
as List<String>?,profileLanguages: freezed == profileLanguages ? _self._profileLanguages : profileLanguages // ignore: cast_nullable_to_non_nullable
as List<String>?,profileExperience: freezed == profileExperience ? _self.profileExperience : profileExperience // ignore: cast_nullable_to_non_nullable
as String?,instagramUrl: freezed == instagramUrl ? _self.instagramUrl : instagramUrl // ignore: cast_nullable_to_non_nullable
as String?,linkedinUrl: freezed == linkedinUrl ? _self.linkedinUrl : linkedinUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PlanData {

@JsonKey(name: 'plan_title') String? get planTitle;@JsonKey(name: 'plan_start_date') String? get planStartDate;@JsonKey(name: 'plan_end_date') String? get planEndDate;@JsonKey(name: 'trans_id') String? get transId;@JsonKey(name: 'p_name') String? get pName;@JsonKey(name: 'amount') String? get amount;@JsonKey(name: 'plan_description') String? get planDescription;
/// Create a copy of PlanData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlanDataCopyWith<PlanData> get copyWith => _$PlanDataCopyWithImpl<PlanData>(this as PlanData, _$identity);

  /// Serializes this PlanData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlanData&&(identical(other.planTitle, planTitle) || other.planTitle == planTitle)&&(identical(other.planStartDate, planStartDate) || other.planStartDate == planStartDate)&&(identical(other.planEndDate, planEndDate) || other.planEndDate == planEndDate)&&(identical(other.transId, transId) || other.transId == transId)&&(identical(other.pName, pName) || other.pName == pName)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.planDescription, planDescription) || other.planDescription == planDescription));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,planTitle,planStartDate,planEndDate,transId,pName,amount,planDescription);

@override
String toString() {
  return 'PlanData(planTitle: $planTitle, planStartDate: $planStartDate, planEndDate: $planEndDate, transId: $transId, pName: $pName, amount: $amount, planDescription: $planDescription)';
}


}

/// @nodoc
abstract mixin class $PlanDataCopyWith<$Res>  {
  factory $PlanDataCopyWith(PlanData value, $Res Function(PlanData) _then) = _$PlanDataCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'plan_title') String? planTitle,@JsonKey(name: 'plan_start_date') String? planStartDate,@JsonKey(name: 'plan_end_date') String? planEndDate,@JsonKey(name: 'trans_id') String? transId,@JsonKey(name: 'p_name') String? pName,@JsonKey(name: 'amount') String? amount,@JsonKey(name: 'plan_description') String? planDescription
});




}
/// @nodoc
class _$PlanDataCopyWithImpl<$Res>
    implements $PlanDataCopyWith<$Res> {
  _$PlanDataCopyWithImpl(this._self, this._then);

  final PlanData _self;
  final $Res Function(PlanData) _then;

/// Create a copy of PlanData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? planTitle = freezed,Object? planStartDate = freezed,Object? planEndDate = freezed,Object? transId = freezed,Object? pName = freezed,Object? amount = freezed,Object? planDescription = freezed,}) {
  return _then(_self.copyWith(
planTitle: freezed == planTitle ? _self.planTitle : planTitle // ignore: cast_nullable_to_non_nullable
as String?,planStartDate: freezed == planStartDate ? _self.planStartDate : planStartDate // ignore: cast_nullable_to_non_nullable
as String?,planEndDate: freezed == planEndDate ? _self.planEndDate : planEndDate // ignore: cast_nullable_to_non_nullable
as String?,transId: freezed == transId ? _self.transId : transId // ignore: cast_nullable_to_non_nullable
as String?,pName: freezed == pName ? _self.pName : pName // ignore: cast_nullable_to_non_nullable
as String?,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String?,planDescription: freezed == planDescription ? _self.planDescription : planDescription // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlanData].
extension PlanDataPatterns on PlanData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlanData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlanData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlanData value)  $default,){
final _that = this;
switch (_that) {
case _PlanData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlanData value)?  $default,){
final _that = this;
switch (_that) {
case _PlanData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'plan_title')  String? planTitle, @JsonKey(name: 'plan_start_date')  String? planStartDate, @JsonKey(name: 'plan_end_date')  String? planEndDate, @JsonKey(name: 'trans_id')  String? transId, @JsonKey(name: 'p_name')  String? pName, @JsonKey(name: 'amount')  String? amount, @JsonKey(name: 'plan_description')  String? planDescription)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlanData() when $default != null:
return $default(_that.planTitle,_that.planStartDate,_that.planEndDate,_that.transId,_that.pName,_that.amount,_that.planDescription);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'plan_title')  String? planTitle, @JsonKey(name: 'plan_start_date')  String? planStartDate, @JsonKey(name: 'plan_end_date')  String? planEndDate, @JsonKey(name: 'trans_id')  String? transId, @JsonKey(name: 'p_name')  String? pName, @JsonKey(name: 'amount')  String? amount, @JsonKey(name: 'plan_description')  String? planDescription)  $default,) {final _that = this;
switch (_that) {
case _PlanData():
return $default(_that.planTitle,_that.planStartDate,_that.planEndDate,_that.transId,_that.pName,_that.amount,_that.planDescription);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'plan_title')  String? planTitle, @JsonKey(name: 'plan_start_date')  String? planStartDate, @JsonKey(name: 'plan_end_date')  String? planEndDate, @JsonKey(name: 'trans_id')  String? transId, @JsonKey(name: 'p_name')  String? pName, @JsonKey(name: 'amount')  String? amount, @JsonKey(name: 'plan_description')  String? planDescription)?  $default,) {final _that = this;
switch (_that) {
case _PlanData() when $default != null:
return $default(_that.planTitle,_that.planStartDate,_that.planEndDate,_that.transId,_that.pName,_that.amount,_that.planDescription);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PlanData implements PlanData {
  const _PlanData({@JsonKey(name: 'plan_title') this.planTitle, @JsonKey(name: 'plan_start_date') this.planStartDate, @JsonKey(name: 'plan_end_date') this.planEndDate, @JsonKey(name: 'trans_id') this.transId, @JsonKey(name: 'p_name') this.pName, @JsonKey(name: 'amount') this.amount, @JsonKey(name: 'plan_description') this.planDescription});
  factory _PlanData.fromJson(Map<String, dynamic> json) => _$PlanDataFromJson(json);

@override@JsonKey(name: 'plan_title') final  String? planTitle;
@override@JsonKey(name: 'plan_start_date') final  String? planStartDate;
@override@JsonKey(name: 'plan_end_date') final  String? planEndDate;
@override@JsonKey(name: 'trans_id') final  String? transId;
@override@JsonKey(name: 'p_name') final  String? pName;
@override@JsonKey(name: 'amount') final  String? amount;
@override@JsonKey(name: 'plan_description') final  String? planDescription;

/// Create a copy of PlanData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlanDataCopyWith<_PlanData> get copyWith => __$PlanDataCopyWithImpl<_PlanData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PlanDataToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlanData&&(identical(other.planTitle, planTitle) || other.planTitle == planTitle)&&(identical(other.planStartDate, planStartDate) || other.planStartDate == planStartDate)&&(identical(other.planEndDate, planEndDate) || other.planEndDate == planEndDate)&&(identical(other.transId, transId) || other.transId == transId)&&(identical(other.pName, pName) || other.pName == pName)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.planDescription, planDescription) || other.planDescription == planDescription));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,planTitle,planStartDate,planEndDate,transId,pName,amount,planDescription);

@override
String toString() {
  return 'PlanData(planTitle: $planTitle, planStartDate: $planStartDate, planEndDate: $planEndDate, transId: $transId, pName: $pName, amount: $amount, planDescription: $planDescription)';
}


}

/// @nodoc
abstract mixin class _$PlanDataCopyWith<$Res> implements $PlanDataCopyWith<$Res> {
  factory _$PlanDataCopyWith(_PlanData value, $Res Function(_PlanData) _then) = __$PlanDataCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'plan_title') String? planTitle,@JsonKey(name: 'plan_start_date') String? planStartDate,@JsonKey(name: 'plan_end_date') String? planEndDate,@JsonKey(name: 'trans_id') String? transId,@JsonKey(name: 'p_name') String? pName,@JsonKey(name: 'amount') String? amount,@JsonKey(name: 'plan_description') String? planDescription
});




}
/// @nodoc
class __$PlanDataCopyWithImpl<$Res>
    implements _$PlanDataCopyWith<$Res> {
  __$PlanDataCopyWithImpl(this._self, this._then);

  final _PlanData _self;
  final $Res Function(_PlanData) _then;

/// Create a copy of PlanData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? planTitle = freezed,Object? planStartDate = freezed,Object? planEndDate = freezed,Object? transId = freezed,Object? pName = freezed,Object? amount = freezed,Object? planDescription = freezed,}) {
  return _then(_PlanData(
planTitle: freezed == planTitle ? _self.planTitle : planTitle // ignore: cast_nullable_to_non_nullable
as String?,planStartDate: freezed == planStartDate ? _self.planStartDate : planStartDate // ignore: cast_nullable_to_non_nullable
as String?,planEndDate: freezed == planEndDate ? _self.planEndDate : planEndDate // ignore: cast_nullable_to_non_nullable
as String?,transId: freezed == transId ? _self.transId : transId // ignore: cast_nullable_to_non_nullable
as String?,pName: freezed == pName ? _self.pName : pName // ignore: cast_nullable_to_non_nullable
as String?,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String?,planDescription: freezed == planDescription ? _self.planDescription : planDescription // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
