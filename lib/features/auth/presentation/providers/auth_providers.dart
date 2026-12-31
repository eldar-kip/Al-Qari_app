import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/network/dio_client.dart';
import 'package:al_qari_mobile/core/storage/cache_service.dart';
import 'package:al_qari_mobile/core/storage/secure_token_storage.dart';
import 'package:al_qari_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:al_qari_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:al_qari_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:al_qari_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_providers.g.dart';

/// Optional bootstrap override so session state is available synchronously on first frame.
@Riverpod(keepAlive: true)
AuthSession? initialAuthSession(Ref ref) => null;

@Riverpod(keepAlive: true)
AuthRemoteDataSource authRemoteDataSource(Ref ref) {
  return DioAuthRemoteDataSource(ref.watch(dioProvider));
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  return AuthRepositoryImpl(
    remoteDataSource: ref.watch(authRemoteDataSourceProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
  );
}

/// Global authentication session controller.
@Riverpod(keepAlive: true)
class AuthSessionNotifier extends _$AuthSessionNotifier {
  @override
  AuthSession? build() {
    return ref.watch(initialAuthSessionProvider);
  }

  Future<Result<MagicLinkVerifyResult>> verifyMagicLink(String token) async {
    final previousUserId = state?.userId;
    final repo = ref.read(authRepositoryProvider);
    final result = await repo.verifyMagicLink(token);
    if (result case Success(:final data)) {
      state = AuthSession(token: data.accessToken, userId: data.userId);
      if (previousUserId != null && previousUserId != data.userId) {
        final cache = ref.read(cacheServiceProvider);
        await Future.wait([
          cache.delete('playlists_owned_$previousUserId'),
          cache.delete('playlists_shared_$previousUserId'),
        ]);
      }
    }
    return result;
  }

  /// Syncs an authenticated session saved by another launch/instance into memory.
  Future<void> syncFromStorage() async {
    StoredSession? stored;
    try {
      stored = await ref.read(tokenStorageProvider).readSession();
    } catch (_) {
      return;
    }
    if (!ref.mounted || stored == null) return;

    final storedRole = UserRole.fromString(stored.role);
    final current = state;
    if (current != null &&
        current.token == stored.token &&
        current.userId == stored.userId &&
        current.role == storedRole) {
      return;
    }

    state = AuthSession(
      token: stored.token,
      userId: stored.userId,
      role: storedRole,
    );
  }

  Future<void> syncRole(UserRole role) async {
    final current = state;
    if (current == null || current.role == role) return;
    state = current.copyWith(role: role);
    await ref.read(authRepositoryProvider).updateCachedRole(role);
  }

  Future<void> signOut() async {
    final previousUserId = state?.userId;
    await ref.read(authRepositoryProvider).clearSession();
    if (previousUserId != null) {
      final cache = ref.read(cacheServiceProvider);
      await Future.wait([
        cache.delete('playlists_owned_$previousUserId'),
        cache.delete('playlists_shared_$previousUserId'),
      ]);
    }
    state = null;
  }

  /// Called by [AuthInterceptor] when the backend returns 401.
  void forceSignOut() {
    state = null;
  }
}

/// State machine for requesting a passwordless magic link email.
sealed class MagicLinkRequestState {
  const MagicLinkRequestState();
}

final class MagicLinkIdle extends MagicLinkRequestState {
  const MagicLinkIdle();
}

final class MagicLinkSending extends MagicLinkRequestState {
  const MagicLinkSending();
}

final class MagicLinkSent extends MagicLinkRequestState {
  const MagicLinkSent(this.email);

  final String email;
}

final class MagicLinkError extends MagicLinkRequestState {
  const MagicLinkError(this.failure);

  final AppFailure failure;
}

@riverpod
class MagicLinkRequestController extends _$MagicLinkRequestController {
  @override
  MagicLinkRequestState build() => const MagicLinkIdle();

  Future<void> request({required String email, required String lang}) async {
    state = const MagicLinkSending();
    final repo = ref.read(authRepositoryProvider);
    final result = await repo.requestMagicLink(email: email, lang: lang);
    state = switch (result) {
      Success() => MagicLinkSent(email.trim()),
      FailureResult(:final failure) => MagicLinkError(failure),
    };
  }

  void reset() => state = const MagicLinkIdle();
}

/// State machine for verifying a magic link token.
sealed class MagicLinkVerifyState {
  const MagicLinkVerifyState();
}

final class VerifyIdle extends MagicLinkVerifyState {
  const VerifyIdle();
}

final class VerifyLoading extends MagicLinkVerifyState {
  const VerifyLoading();
}

final class VerifySuccess extends MagicLinkVerifyState {
  const VerifySuccess(this.result);

  final MagicLinkVerifyResult result;
}

final class VerifyError extends MagicLinkVerifyState {
  const VerifyError(this.failure);

  final AppFailure failure;
}

@riverpod
class MagicLinkVerifyController extends _$MagicLinkVerifyController {
  String? _inFlightToken;

  @override
  MagicLinkVerifyState build() => const VerifyIdle();

  Future<void> verify(String token) async {
    final trimmed = token.trim();
    if (trimmed.isEmpty) return;
    if (_inFlightToken == trimmed && state is VerifyLoading) return;

    _inFlightToken = trimmed;
    state = const VerifyLoading();

    var result = await ref
        .read(authSessionProvider.notifier)
        .verifyMagicLink(trimmed);

    // Retry once on transient network/socket resume errors (never on 401/4xx).
    if (result case FailureResult(failure: NetworkFailure())) {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (!ref.mounted) return;
      result = await ref
          .read(authSessionProvider.notifier)
          .verifyMagicLink(trimmed);
    }

    if (!ref.mounted) return;
    _inFlightToken = null;
    state = switch (result) {
      Success(:final data) => VerifySuccess(data),
      FailureResult(:final failure) => VerifyError(failure),
    };
  }

  void reset() {
    _inFlightToken = null;
    state = const VerifyIdle();
  }
}
