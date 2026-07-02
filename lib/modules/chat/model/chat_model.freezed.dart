// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChatMeta {

@JsonKey(name: 'chat_id') String get chatId;@JsonKey(name: 'uid') String get uid;@JsonKey(name: 'name') String get name;@JsonKey(name: 'image') String get image;@JsonKey(name: 'last_message') String get lastMessage;@JsonKey(name: 'last_message_type') String get lastMessageType;@JsonKey(name: 'time')@_DateTimeConverter() DateTime get time;@JsonKey(name: 'unread_count')@_IntConverter() int get unreadCount;@JsonKey(name: 'is_online') bool get isOnline;
/// Create a copy of ChatMeta
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMetaCopyWith<ChatMeta> get copyWith => _$ChatMetaCopyWithImpl<ChatMeta>(this as ChatMeta, _$identity);

  /// Serializes this ChatMeta to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMeta&&(identical(other.chatId, chatId) || other.chatId == chatId)&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.name, name) || other.name == name)&&(identical(other.image, image) || other.image == image)&&(identical(other.lastMessage, lastMessage) || other.lastMessage == lastMessage)&&(identical(other.lastMessageType, lastMessageType) || other.lastMessageType == lastMessageType)&&(identical(other.time, time) || other.time == time)&&(identical(other.unreadCount, unreadCount) || other.unreadCount == unreadCount)&&(identical(other.isOnline, isOnline) || other.isOnline == isOnline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,chatId,uid,name,image,lastMessage,lastMessageType,time,unreadCount,isOnline);

@override
String toString() {
  return 'ChatMeta(chatId: $chatId, uid: $uid, name: $name, image: $image, lastMessage: $lastMessage, lastMessageType: $lastMessageType, time: $time, unreadCount: $unreadCount, isOnline: $isOnline)';
}


}

/// @nodoc
abstract mixin class $ChatMetaCopyWith<$Res>  {
  factory $ChatMetaCopyWith(ChatMeta value, $Res Function(ChatMeta) _then) = _$ChatMetaCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'chat_id') String chatId,@JsonKey(name: 'uid') String uid,@JsonKey(name: 'name') String name,@JsonKey(name: 'image') String image,@JsonKey(name: 'last_message') String lastMessage,@JsonKey(name: 'last_message_type') String lastMessageType,@JsonKey(name: 'time')@_DateTimeConverter() DateTime time,@JsonKey(name: 'unread_count')@_IntConverter() int unreadCount,@JsonKey(name: 'is_online') bool isOnline
});




}
/// @nodoc
class _$ChatMetaCopyWithImpl<$Res>
    implements $ChatMetaCopyWith<$Res> {
  _$ChatMetaCopyWithImpl(this._self, this._then);

  final ChatMeta _self;
  final $Res Function(ChatMeta) _then;

/// Create a copy of ChatMeta
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? chatId = null,Object? uid = null,Object? name = null,Object? image = null,Object? lastMessage = null,Object? lastMessageType = null,Object? time = null,Object? unreadCount = null,Object? isOnline = null,}) {
  return _then(_self.copyWith(
chatId: null == chatId ? _self.chatId : chatId // ignore: cast_nullable_to_non_nullable
as String,uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String,lastMessage: null == lastMessage ? _self.lastMessage : lastMessage // ignore: cast_nullable_to_non_nullable
as String,lastMessageType: null == lastMessageType ? _self.lastMessageType : lastMessageType // ignore: cast_nullable_to_non_nullable
as String,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as DateTime,unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,isOnline: null == isOnline ? _self.isOnline : isOnline // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatMeta].
extension ChatMetaPatterns on ChatMeta {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatMeta value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatMeta() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatMeta value)  $default,){
final _that = this;
switch (_that) {
case _ChatMeta():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatMeta value)?  $default,){
final _that = this;
switch (_that) {
case _ChatMeta() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'chat_id')  String chatId, @JsonKey(name: 'uid')  String uid, @JsonKey(name: 'name')  String name, @JsonKey(name: 'image')  String image, @JsonKey(name: 'last_message')  String lastMessage, @JsonKey(name: 'last_message_type')  String lastMessageType, @JsonKey(name: 'time')@_DateTimeConverter()  DateTime time, @JsonKey(name: 'unread_count')@_IntConverter()  int unreadCount, @JsonKey(name: 'is_online')  bool isOnline)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatMeta() when $default != null:
return $default(_that.chatId,_that.uid,_that.name,_that.image,_that.lastMessage,_that.lastMessageType,_that.time,_that.unreadCount,_that.isOnline);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'chat_id')  String chatId, @JsonKey(name: 'uid')  String uid, @JsonKey(name: 'name')  String name, @JsonKey(name: 'image')  String image, @JsonKey(name: 'last_message')  String lastMessage, @JsonKey(name: 'last_message_type')  String lastMessageType, @JsonKey(name: 'time')@_DateTimeConverter()  DateTime time, @JsonKey(name: 'unread_count')@_IntConverter()  int unreadCount, @JsonKey(name: 'is_online')  bool isOnline)  $default,) {final _that = this;
switch (_that) {
case _ChatMeta():
return $default(_that.chatId,_that.uid,_that.name,_that.image,_that.lastMessage,_that.lastMessageType,_that.time,_that.unreadCount,_that.isOnline);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'chat_id')  String chatId, @JsonKey(name: 'uid')  String uid, @JsonKey(name: 'name')  String name, @JsonKey(name: 'image')  String image, @JsonKey(name: 'last_message')  String lastMessage, @JsonKey(name: 'last_message_type')  String lastMessageType, @JsonKey(name: 'time')@_DateTimeConverter()  DateTime time, @JsonKey(name: 'unread_count')@_IntConverter()  int unreadCount, @JsonKey(name: 'is_online')  bool isOnline)?  $default,) {final _that = this;
switch (_that) {
case _ChatMeta() when $default != null:
return $default(_that.chatId,_that.uid,_that.name,_that.image,_that.lastMessage,_that.lastMessageType,_that.time,_that.unreadCount,_that.isOnline);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatMeta implements ChatMeta {
  const _ChatMeta({@JsonKey(name: 'chat_id') required this.chatId, @JsonKey(name: 'uid') required this.uid, @JsonKey(name: 'name') this.name = '', @JsonKey(name: 'image') this.image = '', @JsonKey(name: 'last_message') this.lastMessage = '', @JsonKey(name: 'last_message_type') this.lastMessageType = 'text', @JsonKey(name: 'time')@_DateTimeConverter() required this.time, @JsonKey(name: 'unread_count')@_IntConverter() this.unreadCount = 0, @JsonKey(name: 'is_online') this.isOnline = false});
  factory _ChatMeta.fromJson(Map<String, dynamic> json) => _$ChatMetaFromJson(json);

@override@JsonKey(name: 'chat_id') final  String chatId;
@override@JsonKey(name: 'uid') final  String uid;
@override@JsonKey(name: 'name') final  String name;
@override@JsonKey(name: 'image') final  String image;
@override@JsonKey(name: 'last_message') final  String lastMessage;
@override@JsonKey(name: 'last_message_type') final  String lastMessageType;
@override@JsonKey(name: 'time')@_DateTimeConverter() final  DateTime time;
@override@JsonKey(name: 'unread_count')@_IntConverter() final  int unreadCount;
@override@JsonKey(name: 'is_online') final  bool isOnline;

/// Create a copy of ChatMeta
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatMetaCopyWith<_ChatMeta> get copyWith => __$ChatMetaCopyWithImpl<_ChatMeta>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatMetaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatMeta&&(identical(other.chatId, chatId) || other.chatId == chatId)&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.name, name) || other.name == name)&&(identical(other.image, image) || other.image == image)&&(identical(other.lastMessage, lastMessage) || other.lastMessage == lastMessage)&&(identical(other.lastMessageType, lastMessageType) || other.lastMessageType == lastMessageType)&&(identical(other.time, time) || other.time == time)&&(identical(other.unreadCount, unreadCount) || other.unreadCount == unreadCount)&&(identical(other.isOnline, isOnline) || other.isOnline == isOnline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,chatId,uid,name,image,lastMessage,lastMessageType,time,unreadCount,isOnline);

@override
String toString() {
  return 'ChatMeta(chatId: $chatId, uid: $uid, name: $name, image: $image, lastMessage: $lastMessage, lastMessageType: $lastMessageType, time: $time, unreadCount: $unreadCount, isOnline: $isOnline)';
}


}

/// @nodoc
abstract mixin class _$ChatMetaCopyWith<$Res> implements $ChatMetaCopyWith<$Res> {
  factory _$ChatMetaCopyWith(_ChatMeta value, $Res Function(_ChatMeta) _then) = __$ChatMetaCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'chat_id') String chatId,@JsonKey(name: 'uid') String uid,@JsonKey(name: 'name') String name,@JsonKey(name: 'image') String image,@JsonKey(name: 'last_message') String lastMessage,@JsonKey(name: 'last_message_type') String lastMessageType,@JsonKey(name: 'time')@_DateTimeConverter() DateTime time,@JsonKey(name: 'unread_count')@_IntConverter() int unreadCount,@JsonKey(name: 'is_online') bool isOnline
});




}
/// @nodoc
class __$ChatMetaCopyWithImpl<$Res>
    implements _$ChatMetaCopyWith<$Res> {
  __$ChatMetaCopyWithImpl(this._self, this._then);

  final _ChatMeta _self;
  final $Res Function(_ChatMeta) _then;

/// Create a copy of ChatMeta
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? chatId = null,Object? uid = null,Object? name = null,Object? image = null,Object? lastMessage = null,Object? lastMessageType = null,Object? time = null,Object? unreadCount = null,Object? isOnline = null,}) {
  return _then(_ChatMeta(
chatId: null == chatId ? _self.chatId : chatId // ignore: cast_nullable_to_non_nullable
as String,uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String,lastMessage: null == lastMessage ? _self.lastMessage : lastMessage // ignore: cast_nullable_to_non_nullable
as String,lastMessageType: null == lastMessageType ? _self.lastMessageType : lastMessageType // ignore: cast_nullable_to_non_nullable
as String,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as DateTime,unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,isOnline: null == isOnline ? _self.isOnline : isOnline // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
