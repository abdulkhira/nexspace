// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'nexspaces_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NexSpacesState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NexSpacesState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NexSpacesState()';
}


}

/// @nodoc
class $NexSpacesStateCopyWith<$Res>  {
$NexSpacesStateCopyWith(NexSpacesState _, $Res Function(NexSpacesState) __);
}


/// Adds pattern-matching-related methods to [NexSpacesState].
extension NexSpacesStatePatterns on NexSpacesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NexSpacesInitial value)?  initial,TResult Function( NexSpacesLoading value)?  loading,TResult Function( NexSpacesComplete value)?  complete,TResult Function( NexSpacesError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NexSpacesInitial() when initial != null:
return initial(_that);case NexSpacesLoading() when loading != null:
return loading(_that);case NexSpacesComplete() when complete != null:
return complete(_that);case NexSpacesError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NexSpacesInitial value)  initial,required TResult Function( NexSpacesLoading value)  loading,required TResult Function( NexSpacesComplete value)  complete,required TResult Function( NexSpacesError value)  error,}){
final _that = this;
switch (_that) {
case NexSpacesInitial():
return initial(_that);case NexSpacesLoading():
return loading(_that);case NexSpacesComplete():
return complete(_that);case NexSpacesError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NexSpacesInitial value)?  initial,TResult? Function( NexSpacesLoading value)?  loading,TResult? Function( NexSpacesComplete value)?  complete,TResult? Function( NexSpacesError value)?  error,}){
final _that = this;
switch (_that) {
case NexSpacesInitial() when initial != null:
return initial(_that);case NexSpacesLoading() when loading != null:
return loading(_that);case NexSpacesComplete() when complete != null:
return complete(_that);case NexSpacesError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( BrowseUsersModel data)?  complete,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NexSpacesInitial() when initial != null:
return initial();case NexSpacesLoading() when loading != null:
return loading();case NexSpacesComplete() when complete != null:
return complete(_that.data);case NexSpacesError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( BrowseUsersModel data)  complete,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case NexSpacesInitial():
return initial();case NexSpacesLoading():
return loading();case NexSpacesComplete():
return complete(_that.data);case NexSpacesError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( BrowseUsersModel data)?  complete,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case NexSpacesInitial() when initial != null:
return initial();case NexSpacesLoading() when loading != null:
return loading();case NexSpacesComplete() when complete != null:
return complete(_that.data);case NexSpacesError() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class NexSpacesInitial implements NexSpacesState {
  const NexSpacesInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NexSpacesInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NexSpacesState.initial()';
}


}




/// @nodoc


class NexSpacesLoading implements NexSpacesState {
  const NexSpacesLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NexSpacesLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'NexSpacesState.loading()';
}


}




/// @nodoc


class NexSpacesComplete implements NexSpacesState {
  const NexSpacesComplete({required this.data});
  

 final  BrowseUsersModel data;

/// Create a copy of NexSpacesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NexSpacesCompleteCopyWith<NexSpacesComplete> get copyWith => _$NexSpacesCompleteCopyWithImpl<NexSpacesComplete>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NexSpacesComplete&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode => Object.hash(runtimeType,data);

@override
String toString() {
  return 'NexSpacesState.complete(data: $data)';
}


}

/// @nodoc
abstract mixin class $NexSpacesCompleteCopyWith<$Res> implements $NexSpacesStateCopyWith<$Res> {
  factory $NexSpacesCompleteCopyWith(NexSpacesComplete value, $Res Function(NexSpacesComplete) _then) = _$NexSpacesCompleteCopyWithImpl;
@useResult
$Res call({
 BrowseUsersModel data
});


$BrowseUsersModelCopyWith<$Res> get data;

}
/// @nodoc
class _$NexSpacesCompleteCopyWithImpl<$Res>
    implements $NexSpacesCompleteCopyWith<$Res> {
  _$NexSpacesCompleteCopyWithImpl(this._self, this._then);

  final NexSpacesComplete _self;
  final $Res Function(NexSpacesComplete) _then;

/// Create a copy of NexSpacesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(NexSpacesComplete(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as BrowseUsersModel,
  ));
}

/// Create a copy of NexSpacesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BrowseUsersModelCopyWith<$Res> get data {
  
  return $BrowseUsersModelCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class NexSpacesError implements NexSpacesState {
  const NexSpacesError({required this.message});
  

 final  String message;

/// Create a copy of NexSpacesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NexSpacesErrorCopyWith<NexSpacesError> get copyWith => _$NexSpacesErrorCopyWithImpl<NexSpacesError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NexSpacesError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'NexSpacesState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $NexSpacesErrorCopyWith<$Res> implements $NexSpacesStateCopyWith<$Res> {
  factory $NexSpacesErrorCopyWith(NexSpacesError value, $Res Function(NexSpacesError) _then) = _$NexSpacesErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$NexSpacesErrorCopyWithImpl<$Res>
    implements $NexSpacesErrorCopyWith<$Res> {
  _$NexSpacesErrorCopyWithImpl(this._self, this._then);

  final NexSpacesError _self;
  final $Res Function(NexSpacesError) _then;

/// Create a copy of NexSpacesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(NexSpacesError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
