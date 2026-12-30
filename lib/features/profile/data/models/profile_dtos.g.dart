// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserProfileDto _$UserProfileDtoFromJson(Map<String, dynamic> json) =>
    _UserProfileDto(
      id: json['id'] as String,
      email: json['email'] as String?,
      username: json['username'] as String,
      createdAt: (json['created_at'] as num).toInt(),
      avatarUrl: json['avatar_url'] as String?,
      role: json['role'] as String,
      isBanned: json['is_banned'] as bool,
    );

Map<String, dynamic> _$UserProfileDtoToJson(_UserProfileDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'username': instance.username,
      'created_at': instance.createdAt,
      'avatar_url': instance.avatarUrl,
      'role': instance.role,
      'is_banned': instance.isBanned,
    };

_AvatarUploadResponseDto _$AvatarUploadResponseDtoFromJson(
  Map<String, dynamic> json,
) => _AvatarUploadResponseDto(avatarUrl: json['avatar_url'] as String);

Map<String, dynamic> _$AvatarUploadResponseDtoToJson(
  _AvatarUploadResponseDto instance,
) => <String, dynamic>{'avatar_url': instance.avatarUrl};
