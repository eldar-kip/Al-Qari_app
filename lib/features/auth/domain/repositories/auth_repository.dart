import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/features/auth/domain/entities/auth_session.dart';

/// Domain contract for passwordless magic-link authentication and session lifecycle.
abstract interface class AuthRepository {
  Future<Result<void>> requestMagicLink({
    required String email,
    required String lang,
  });

  Future<Result<MagicLinkVerifyResult>> verifyMagicLink(String token);

  Future<AuthSession?> restoreSession();

  Future<void> clearSession();

  Future<void> updateCachedRole(UserRole role);
}
