// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TokenVerifyResponseDto {

@JsonKey(name: 'access_token') String get accessToken;@JsonKey(name: 'token_type') String get tokenType;@JsonKey(name: 'user_id') String get userId;@JsonKey(name: 'is_new') bool get isNew;
/// Create a copy of TokenVerifyResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TokenVerifyResponseDtoCopyWith<TokenVerifyResponseDto> get copyWith => _$TokenVerifyResponseDtoCopyWithImpl<TokenVerifyResponseDto>(this as TokenVerifyResponseDto, _$identity);

  /// Serializes this TokenVerifyResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TokenVerifyResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TokenVerifyResponseDto&&(identical(other.accessToken, _this.accessToken) || other.accessToken == _this.accessToken)&&(identical(other.tokenType, _this.tokenType) || other.tokenType == _this.tokenType)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.isNew, _this.isNew) || other.isNew == _this.isNew));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TokenVerifyResponseDto;
  return Object.hash(runtimeType,_this.accessToken,_this.tokenType,_this.userId,_this.isNew);
}

@override
String toString() {
  final _this = this as TokenVerifyResponseDto;
  return 'TokenVerifyResponseDto(accessToken: ${_this.accessToken}, tokenType: ${_this.tokenType}, userId: ${_this.userId}, isNew: ${_this.isNew})';
}


}

/// @nodoc
abstract mixin class $TokenVerifyResponseDtoCopyWith<$Res>  {
  factory $TokenVerifyResponseDtoCopyWith(TokenVerifyResponseDto value, $Res Function(TokenVerifyResponseDto) _then) = _$TokenVerifyResponseDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'access_token') String accessToken,@JsonKey(name: 'token_type') String tokenType,@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'is_new') bool isNew
});




}
/// @nodoc
class _$TokenVerifyResponseDtoCopyWithImpl<$Res>
    implements $TokenVerifyResponseDtoCopyWith<$Res> {
  _$TokenVerifyResponseDtoCopyWithImpl(this._self, this._then);

  final TokenVerifyResponseDto _self;
  final $Res Function(TokenVerifyResponseDto) _then;

/// Create a copy of TokenVerifyResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accessToken = null,Object? tokenType = null,Object? userId = null,Object? isNew = null,}) {
  return _then(TokenVerifyResponseDto(
accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,tokenType: null == tokenType ? _self.tokenType : tokenType // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,isNew: null == isNew ? _self.isNew : isNew // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [TokenVerifyResponseDto].
extension TokenVerifyResponseDtoPatterns on TokenVerifyResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TokenVerifyResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TokenVerifyResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TokenVerifyResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _TokenVerifyResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TokenVerifyResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _TokenVerifyResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'access_token')  String accessToken, @JsonKey(name: 'token_type')  String tokenType, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'is_new')  bool isNew)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TokenVerifyResponseDto() when $default != null:
return $default(_that.accessToken,_that.tokenType,_that.userId,_that.isNew);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'access_token')  String accessToken, @JsonKey(name: 'token_type')  String tokenType, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'is_new')  bool isNew)  $default,) {final _that = this;
switch (_that) {
case _TokenVerifyResponseDto():
return $default(_that.accessToken,_that.tokenType,_that.userId,_that.isNew);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'access_token')  String accessToken, @JsonKey(name: 'token_type')  String tokenType, @JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'is_new')  bool isNew)?  $default,) {final _that = this;
switch (_that) {
case _TokenVerifyResponseDto() when $default != null:
return $default(_that.accessToken,_that.tokenType,_that.userId,_that.isNew);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TokenVerifyResponseDto extends TokenVerifyResponseDto {
  const _TokenVerifyResponseDto({@JsonKey(name: 'access_token') required this.accessToken, @JsonKey(name: 'token_type') required this.tokenType, @JsonKey(name: 'user_id') required this.userId, @JsonKey(name: 'is_new') required this.isNew}): super._();
  factory _TokenVerifyResponseDto.fromJson(Map<String, dynamic> json) => _$TokenVerifyResponseDtoFromJson(json);

@override@JsonKey(name: 'access_token') final  String accessToken;
@override@JsonKey(name: 'token_type') final  String tokenType;
@override@JsonKey(name: 'user_id') final  String userId;
@override@JsonKey(name: 'is_new') final  bool isNew;

/// Create a copy of TokenVerifyResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TokenVerifyResponseDtoCopyWith<_TokenVerifyResponseDto> get copyWith => __$TokenVerifyResponseDtoCopyWithImpl<_TokenVerifyResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TokenVerifyResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TokenVerifyResponseDto&&(identical(other.accessToken, accessToken) || other.accessToken == accessToken)&&(identical(other.tokenType, tokenType) || other.tokenType == tokenType)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.isNew, isNew) || other.isNew == isNew));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accessToken,tokenType,userId,isNew);
}

@override
String toString() {
    return 'TokenVerifyResponseDto(accessToken: $accessToken, tokenType: $tokenType, userId: $userId, isNew: $isNew)';
}


}

/// @nodoc
abstract mixin class _$TokenVerifyResponseDtoCopyWith<$Res> implements $TokenVerifyResponseDtoCopyWith<$Res> {
  factory _$TokenVerifyResponseDtoCopyWith(_TokenVerifyResponseDto value, $Res Function(_TokenVerifyResponseDto) _then) = __$TokenVerifyResponseDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'access_token') String accessToken,@JsonKey(name: 'token_type') String tokenType,@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'is_new') bool isNew
});




}
/// @nodoc
class __$TokenVerifyResponseDtoCopyWithImpl<$Res>
    implements _$TokenVerifyResponseDtoCopyWith<$Res> {
  __$TokenVerifyResponseDtoCopyWithImpl(this._self, this._then);

  final _TokenVerifyResponseDto _self;
  final $Res Function(_TokenVerifyResponseDto) _then;

/// Create a copy of TokenVerifyResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accessToken = null,Object? tokenType = null,Object? userId = null,Object? isNew = null,}) {
  return _then(_TokenVerifyResponseDto(
accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,tokenType: null == tokenType ? _self.tokenType : tokenType // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,isNew: null == isNew ? _self.isNew : isNew // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
