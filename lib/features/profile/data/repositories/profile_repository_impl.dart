import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/storage/cache_service.dart';
import 'package:al_qari_mobile/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:al_qari_mobile/features/profile/data/models/profile_dtos.dart';
import 'package:al_qari_mobile/features/profile/domain/entities/user_profile.dart';
import 'package:al_qari_mobile/features/profile/domain/repositories/profile_repository.dart';
import 'package:dio/dio.dart';

final class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl({
    required this.remoteDataSource,
    required this.cacheService,
  });

  static const Duration _profileCacheTtl = Duration(minutes: 5);

  final ProfileRemoteDataSource remoteDataSource;
  final CacheService cacheService;

  String _cacheKey(String userId) => 'profile_$userId';

  @override
  Future<Result<UserProfile>> getUserProfile(
    String userId, {
    bool forceRefresh = false,
  }) async {
    final key = _cacheKey(userId);
    if (!forceRefresh) {
      final cached = await cacheService.read(key);
      if (cached is Map<String, Object?>) {
        return Success(UserProfileDto.fromJson(cached).toEntity());
      }
    }

    try {
      final dto = await remoteDataSource.getUserProfile(userId);
      await cacheService.write(key, dto.toJson(), ttl: _profileCacheTtl);
      return Success(dto.toEntity());
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (e) {
      return FailureResult(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<void>> updateUsername({
    required String currentUserId,
    required String username,
  }) async {
    try {
      await remoteDataSource.updateUsername(username);
      await cacheService.delete(_cacheKey(currentUserId));
      return const Success(null);
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (e) {
      return FailureResult(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<String>> uploadAvatar({
    required String currentUserId,
    required List<int> bytes,
    required String filename,
  }) async {
    try {
      final dto = await remoteDataSource.uploadAvatar(
        bytes: bytes,
        filename: filename,
      );
      await cacheService.delete(_cacheKey(currentUserId));
      return Success(dto.avatarUrl);
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (e) {
      return FailureResult(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<void>> deleteAccount(String currentUserId) async {
    try {
      await remoteDataSource.deleteUser();
      await cacheService.delete(_cacheKey(currentUserId));
      return const Success(null);
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (e) {
      return FailureResult(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<void>> banUser(String targetUserId, {String? reason}) async {
    try {
      await remoteDataSource.banUser(targetUserId, reason: reason);
      await cacheService.delete(_cacheKey(targetUserId));
      return const Success(null);
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (e) {
      return FailureResult(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<void>> unbanUser(String targetUserId) async {
    try {
      await remoteDataSource.unbanUser(targetUserId);
      await cacheService.delete(_cacheKey(targetUserId));
      return const Success(null);
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (e) {
      return FailureResult(UnknownFailure(cause: e));
    }
  }
}
