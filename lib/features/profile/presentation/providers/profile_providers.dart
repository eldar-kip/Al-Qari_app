import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/network/dio_client.dart';
import 'package:al_qari_mobile/core/storage/cache_service.dart';
import 'package:al_qari_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:al_qari_mobile/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:al_qari_mobile/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:al_qari_mobile/features/profile/domain/entities/user_profile.dart';
import 'package:al_qari_mobile/features/profile/domain/repositories/profile_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'profile_providers.g.dart';

@Riverpod(keepAlive: true)
ProfileRemoteDataSource profileRemoteDataSource(Ref ref) {
  return DioProfileRemoteDataSource(ref.watch(dioProvider));
}

@Riverpod(keepAlive: true)
ProfileRepository profileRepository(Ref ref) {
  return ProfileRepositoryImpl(
    remoteDataSource: ref.watch(profileRemoteDataSourceProvider),
    cacheService: ref.watch(cacheServiceProvider),
  );
}

/// Manages fetching and mutating a single user profile by [userId].
@riverpod
class ProfileController extends _$ProfileController {
  @override
  Future<UserProfile> build(String userId) async {
    return _fetch(userId, forceRefresh: false);
  }

  Future<UserProfile> _fetch(String id, {required bool forceRefresh}) async {
    final repo = ref.read(profileRepositoryProvider);
    final result = await repo.getUserProfile(id, forceRefresh: forceRefresh);

    switch (result) {
      case Success(:final data):
        final session = ref.read(authSessionProvider);
        if (session != null && session.userId == data.id) {
          await ref.read(authSessionProvider.notifier).syncRole(data.role);
        }
        return data;
      case FailureResult(:final failure):
        throw failure;
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch(userId, forceRefresh: true));
  }

  Future<Result<void>> updateUsername(String newUsername) async {
    final session = ref.read(authSessionProvider);
    if (session == null) {
      return const FailureResult(UnauthorizedFailure());
    }

    final trimmed = newUsername.trim();
    final repo = ref.read(profileRepositoryProvider);
    final result = await repo.updateUsername(
      currentUserId: session.userId,
      username: trimmed,
    );

    if (result case Success()) {
      final current = state.value;
      if (current != null) {
        state = AsyncData(current.copyWith(username: trimmed));
      }
    }
    return result;
  }

  Future<Result<String>> uploadAvatar({
    required List<int> bytes,
    required String filename,
  }) async {
    final session = ref.read(authSessionProvider);
    if (session == null) {
      return const FailureResult(UnauthorizedFailure());
    }

    final repo = ref.read(profileRepositoryProvider);
    final result = await repo.uploadAvatar(
      currentUserId: session.userId,
      bytes: bytes,
      filename: filename,
    );

    if (result case Success(:final data)) {
      final current = state.value;
      if (current != null) {
        state = AsyncData(current.copyWith(avatarUrl: data));
      }
    }
    return result;
  }

  Future<Result<void>> deleteAccount() async {
    final session = ref.read(authSessionProvider);
    if (session == null) {
      return const FailureResult(UnauthorizedFailure());
    }

    final repo = ref.read(profileRepositoryProvider);
    final result = await repo.deleteAccount(session.userId);
    if (result case Success()) {
      await ref.read(authSessionProvider.notifier).signOut();
    }
    return result;
  }

  Future<Result<void>> banUser({String? reason}) async {
    final current = state.value;
    if (current == null) return const FailureResult(NotFoundFailure());

    final repo = ref.read(profileRepositoryProvider);
    final result = await repo.banUser(current.id, reason: reason);
    if (result case Success()) {
      state = AsyncData(current.copyWith(isBanned: true));
    }
    return result;
  }

  Future<Result<void>> unbanUser() async {
    final current = state.value;
    if (current == null) return const FailureResult(NotFoundFailure());

    final repo = ref.read(profileRepositoryProvider);
    final result = await repo.unbanUser(current.id);
    if (result case Success()) {
      state = AsyncData(current.copyWith(isBanned: false));
    }
    return result;
  }
}
