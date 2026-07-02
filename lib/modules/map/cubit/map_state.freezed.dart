// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'map_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MapState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MapState()';
}


}

/// @nodoc
class $MapStateCopyWith<$Res>  {
$MapStateCopyWith(MapState _, $Res Function(MapState) __);
}


/// Adds pattern-matching-related methods to [MapState].
extension MapStatePatterns on MapState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( MapInitial value)?  initial,TResult Function( MapLoading value)?  loading,TResult Function( MapComplete value)?  complete,TResult Function( MapError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case MapInitial() when initial != null:
return initial(_that);case MapLoading() when loading != null:
return loading(_that);case MapComplete() when complete != null:
return complete(_that);case MapError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( MapInitial value)  initial,required TResult Function( MapLoading value)  loading,required TResult Function( MapComplete value)  complete,required TResult Function( MapError value)  error,}){
final _that = this;
switch (_that) {
case MapInitial():
return initial(_that);case MapLoading():
return loading(_that);case MapComplete():
return complete(_that);case MapError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( MapInitial value)?  initial,TResult? Function( MapLoading value)?  loading,TResult? Function( MapComplete value)?  complete,TResult? Function( MapError value)?  error,}){
final _that = this;
switch (_that) {
case MapInitial() when initial != null:
return initial(_that);case MapLoading() when loading != null:
return loading(_that);case MapComplete() when complete != null:
return complete(_that);case MapError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( MapResponse data)?  complete,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case MapInitial() when initial != null:
return initial();case MapLoading() when loading != null:
return loading();case MapComplete() when complete != null:
return complete(_that.data);case MapError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( MapResponse data)  complete,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case MapInitial():
return initial();case MapLoading():
return loading();case MapComplete():
return complete(_that.data);case MapError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( MapResponse data)?  complete,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case MapInitial() when initial != null:
return initial();case MapLoading() when loading != null:
return loading();case MapComplete() when complete != null:
return complete(_that.data);case MapError() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class MapInitial implements MapState {
  const MapInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MapState.initial()';
}


}




/// @nodoc


class MapLoading implements MapState {
  const MapLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'MapState.loading()';
}


}




/// @nodoc


class MapComplete implements MapState {
  const MapComplete({required this.data});
  

 final  MapResponse data;

/// Create a copy of MapState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapCompleteCopyWith<MapComplete> get copyWith => _$MapCompleteCopyWithImpl<MapComplete>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapComplete&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode => Object.hash(runtimeType,data);

@override
String toString() {
  return 'MapState.complete(data: $data)';
}


}

/// @nodoc
abstract mixin class $MapCompleteCopyWith<$Res> implements $MapStateCopyWith<$Res> {
  factory $MapCompleteCopyWith(MapComplete value, $Res Function(MapComplete) _then) = _$MapCompleteCopyWithImpl;
@useResult
$Res call({
 MapResponse data
});


$MapResponseCopyWith<$Res> get data;

}
/// @nodoc
class _$MapCompleteCopyWithImpl<$Res>
    implements $MapCompleteCopyWith<$Res> {
  _$MapCompleteCopyWithImpl(this._self, this._then);

  final MapComplete _self;
  final $Res Function(MapComplete) _then;

/// Create a copy of MapState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(MapComplete(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as MapResponse,
  ));
}

/// Create a copy of MapState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MapResponseCopyWith<$Res> get data {
  
  return $MapResponseCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class MapError implements MapState {
  const MapError({required this.message});
  

 final  String message;

/// Create a copy of MapState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapErrorCopyWith<MapError> get copyWith => _$MapErrorCopyWithImpl<MapError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'MapState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $MapErrorCopyWith<$Res> implements $MapStateCopyWith<$Res> {
  factory $MapErrorCopyWith(MapError value, $Res Function(MapError) _then) = _$MapErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$MapErrorCopyWithImpl<$Res>
    implements $MapErrorCopyWith<$Res> {
  _$MapErrorCopyWithImpl(this._self, this._then);

  final MapError _self;
  final $Res Function(MapError) _then;

/// Create a copy of MapState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(MapError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
