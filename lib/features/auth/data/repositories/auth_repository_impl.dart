import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/storage/secure_token_storage.dart';
import 'package:al_qari_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:al_qari_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:al_qari_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:dio/dio.dart';

final class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.tokenStorage,
  });

  final AuthRemoteDataSource remoteDataSource;
  final TokenStorage tokenStorage;

  @override
  Future<Result<void>> requestMagicLink({
    required String email,
    required String lang,
  }) async {
    try {
      await remoteDataSource.requestMagicLink(email: email, lang: lang);
      return const Success(null);
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (e) {
      return FailureResult(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<MagicLinkVerifyResult>> verifyMagicLink(String token) async {
    try {
      final dto = await remoteDataSource.verifyMagicLink(token);
      final entity = dto.toEntity();
      await tokenStorage.saveSession(
        token: entity.accessToken,
        userId: entity.userId,
      );
      return Success(entity);
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (e) {
      return FailureResult(UnknownFailure(cause: e));
    }
  }

  @override
  Future<AuthSession?> restoreSession() async {
    final stored = await tokenStorage.readSession();
    if (stored == null) return null;
    return AuthSession(
      token: stored.token,
      userId: stored.userId,
      role: UserRole.fromString(stored.role),
    );
  }

  @override
  Future<void> clearSession() => tokenStorage.clearSession();

  @override
  Future<void> updateCachedRole(UserRole role) =>
      tokenStorage.updateRole(role.name);
}
