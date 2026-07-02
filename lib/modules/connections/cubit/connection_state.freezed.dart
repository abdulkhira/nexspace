// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'connection_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ConnectState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ConnectState()';
}


}

/// @nodoc
class $ConnectStateCopyWith<$Res>  {
$ConnectStateCopyWith(ConnectState _, $Res Function(ConnectState) __);
}


/// Adds pattern-matching-related methods to [ConnectState].
extension ConnectStatePatterns on ConnectState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ConnectInitial value)?  initial,TResult Function( ConnectLoading value)?  loading,TResult Function( ConnectComplete value)?  complete,TResult Function( ConnectError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ConnectInitial() when initial != null:
return initial(_that);case ConnectLoading() when loading != null:
return loading(_that);case ConnectComplete() when complete != null:
return complete(_that);case ConnectError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ConnectInitial value)  initial,required TResult Function( ConnectLoading value)  loading,required TResult Function( ConnectComplete value)  complete,required TResult Function( ConnectError value)  error,}){
final _that = this;
switch (_that) {
case ConnectInitial():
return initial(_that);case ConnectLoading():
return loading(_that);case ConnectComplete():
return complete(_that);case ConnectError():
return error(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ConnectInitial value)?  initial,TResult? Function( ConnectLoading value)?  loading,TResult? Function( ConnectComplete value)?  complete,TResult? Function( ConnectError value)?  error,}){
final _that = this;
switch (_that) {
case ConnectInitial() when initial != null:
return initial(_that);case ConnectLoading() when loading != null:
return loading(_that);case ConnectComplete() when complete != null:
return complete(_that);case ConnectError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( List<dynamic> data)?  complete,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ConnectInitial() when initial != null:
return initial();case ConnectLoading() when loading != null:
return loading();case ConnectComplete() when complete != null:
return complete(_that.data);case ConnectError() when error != null:
return error(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( List<dynamic> data)  complete,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case ConnectInitial():
return initial();case ConnectLoading():
return loading();case ConnectComplete():
return complete(_that.data);case ConnectError():
return error(_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( List<dynamic> data)?  complete,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case ConnectInitial() when initial != null:
return initial();case ConnectLoading() when loading != null:
return loading();case ConnectComplete() when complete != null:
return complete(_that.data);case ConnectError() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class ConnectInitial implements ConnectState {
  const ConnectInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ConnectState.initial()';
}


}




/// @nodoc


class ConnectLoading implements ConnectState {
  const ConnectLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ConnectState.loading()';
}


}




/// @nodoc


class ConnectComplete implements ConnectState {
  const ConnectComplete({required final  List<dynamic> data}): _data = data;
  

 final  List<dynamic> _data;
 List<dynamic> get data {
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_data);
}


/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConnectCompleteCopyWith<ConnectComplete> get copyWith => _$ConnectCompleteCopyWithImpl<ConnectComplete>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectComplete&&const DeepCollectionEquality().equals(other._data, _data));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_data));

@override
String toString() {
  return 'ConnectState.complete(data: $data)';
}


}

/// @nodoc
abstract mixin class $ConnectCompleteCopyWith<$Res> implements $ConnectStateCopyWith<$Res> {
  factory $ConnectCompleteCopyWith(ConnectComplete value, $Res Function(ConnectComplete) _then) = _$ConnectCompleteCopyWithImpl;
@useResult
$Res call({
 List<dynamic> data
});




}
/// @nodoc
class _$ConnectCompleteCopyWithImpl<$Res>
    implements $ConnectCompleteCopyWith<$Res> {
  _$ConnectCompleteCopyWithImpl(this._self, this._then);

  final ConnectComplete _self;
  final $Res Function(ConnectComplete) _then;

/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(ConnectComplete(
data: null == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<dynamic>,
  ));
}


}

/// @nodoc


class ConnectError implements ConnectState {
  const ConnectError({required this.message});
  

 final  String message;

/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConnectErrorCopyWith<ConnectError> get copyWith => _$ConnectErrorCopyWithImpl<ConnectError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConnectError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'ConnectState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $ConnectErrorCopyWith<$Res> implements $ConnectStateCopyWith<$Res> {
  factory $ConnectErrorCopyWith(ConnectError value, $Res Function(ConnectError) _then) = _$ConnectErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$ConnectErrorCopyWithImpl<$Res>
    implements $ConnectErrorCopyWith<$Res> {
  _$ConnectErrorCopyWithImpl(this._self, this._then);

  final ConnectError _self;
  final $Res Function(ConnectError) _then;

/// Create a copy of ConnectState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(ConnectError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
