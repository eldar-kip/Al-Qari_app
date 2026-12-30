import 'package:al_qari_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_dtos.freezed.dart';
part 'auth_dtos.g.dart';

@freezed
abstract class TokenVerifyResponseDto with _$TokenVerifyResponseDto {
  const factory TokenVerifyResponseDto({
    @JsonKey(name: 'access_token') required String accessToken,
    @JsonKey(name: 'token_type') required String tokenType,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'is_new') required bool isNew,
  }) = _TokenVerifyResponseDto;

  const TokenVerifyResponseDto._();

  factory TokenVerifyResponseDto.fromJson(Map<String, Object?> json) =>
      _$TokenVerifyResponseDtoFromJson(json);

  MagicLinkVerifyResult toEntity() => MagicLinkVerifyResult(
    accessToken: accessToken,
    tokenType: tokenType,
    userId: userId,
    isNew: isNew,
  );
}
