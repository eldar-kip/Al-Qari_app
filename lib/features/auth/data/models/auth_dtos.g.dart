// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TokenVerifyResponseDto _$TokenVerifyResponseDtoFromJson(
  Map<String, dynamic> json,
) => _TokenVerifyResponseDto(
  accessToken: json['access_token'] as String,
  tokenType: json['token_type'] as String,
  userId: json['user_id'] as String,
  isNew: json['is_new'] as bool,
);

Map<String, dynamic> _$TokenVerifyResponseDtoToJson(
  _TokenVerifyResponseDto instance,
) => <String, dynamic>{
  'access_token': instance.accessToken,
  'token_type': instance.tokenType,
  'user_id': instance.userId,
  'is_new': instance.isNew,
};
