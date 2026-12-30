import 'package:al_qari_mobile/core/utils/ydb_timestamp.dart';
import 'package:al_qari_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:al_qari_mobile/features/profile/domain/entities/user_profile.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile_dtos.freezed.dart';
part 'profile_dtos.g.dart';

@freezed
abstract class UserProfileDto with _$UserProfileDto {
  const factory UserProfileDto({
    required String id,
    String? email,
    required String username,
    @JsonKey(name: 'created_at') required int createdAt,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
    required String role,
    @JsonKey(name: 'is_banned') required bool isBanned,
  }) = _UserProfileDto;

  const UserProfileDto._();

  factory UserProfileDto.fromJson(Map<String, Object?> json) =>
      _$UserProfileDtoFromJson(json);

  UserProfile toEntity() => UserProfile(
    id: id,
    email: email,
    username: username,
    createdAt: YdbTimestamp.fromInt(createdAt),
    avatarUrl: avatarUrl,
    role: UserRole.fromString(role),
    isBanned: isBanned,
  );
}

@freezed
abstract class AvatarUploadResponseDto with _$AvatarUploadResponseDto {
  const factory AvatarUploadResponseDto({
    @JsonKey(name: 'avatar_url') required String avatarUrl,
  }) = _AvatarUploadResponseDto;

  factory AvatarUploadResponseDto.fromJson(Map<String, Object?> json) =>
      _$AvatarUploadResponseDtoFromJson(json);
}
