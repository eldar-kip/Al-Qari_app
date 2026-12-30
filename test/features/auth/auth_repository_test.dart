import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/storage/secure_token_storage.dart';
import 'package:al_qari_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:al_qari_mobile/features/auth/data/models/auth_dtos.dart';
import 'package:al_qari_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:al_qari_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class _MockTokenStorage extends Mock implements TokenStorage {}

void main() {
  late _MockAuthRemoteDataSource remote;
  late _MockTokenStorage storage;
  late AuthRepositoryImpl repo;

  setUp(() {
    remote = _MockAuthRemoteDataSource();
    storage = _MockTokenStorage();
    repo = AuthRepositoryImpl(remoteDataSource: remote, tokenStorage: storage);
  });

  test('requestMagicLink returns Success on 204', () async {
    when(() => remote.requestMagicLink(email: 'a@b.com', lang: 'ru'))
        .thenAnswer((_) async {});

    final result = await repo.requestMagicLink(email: 'a@b.com', lang: 'ru');

    expect(result, isA<Success<void>>());
  });

  test('verifyMagicLink persists token and userId in TokenStorage', () async {
    when(() => remote.verifyMagicLink('tok_1')).thenAnswer(
      (_) async => const TokenVerifyResponseDto(
        accessToken: 'jwt_abc',
        tokenType: 'X-Auth-Token',
        userId: 'user-42',
        isNew: true,
      ),
    );
    when(() => storage.saveSession(token: 'jwt_abc', userId: 'user-42'))
        .thenAnswer((_) async {});

    final result = await repo.verifyMagicLink('tok_1');

    expect(result, isA<Success<MagicLinkVerifyResult>>());
    final data = (result as Success<MagicLinkVerifyResult>).data;
    expect(data.accessToken, 'jwt_abc');
    expect(data.userId, 'user-42');
    expect(data.isNew, isTrue);
    verify(() => storage.saveSession(token: 'jwt_abc', userId: 'user-42'))
        .called(1);
  });

  test(
    'verifyMagicLink maps 401 DioException to UnauthorizedFailure',
    () async {
      when(() => remote.verifyMagicLink('expired')).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/users/auth/verify'),
          type: DioExceptionType.badResponse,
          response: Response<Map<String, Object?>>(
            requestOptions: RequestOptions(path: '/users/auth/verify'),
            statusCode: 401,
            data: const {'detail': 'Invalid or expired token'},
          ),
        ),
      );

      final result = await repo.verifyMagicLink('expired');

      expect(result, isA<FailureResult<MagicLinkVerifyResult>>());
      final failure = (result as FailureResult<MagicLinkVerifyResult>).failure;
      expect(failure, isA<UnauthorizedFailure>());
      expect(failure.message, 'Invalid or expired token');
    },
  );

  test('restoreSession maps stored role string to UserRole', () async {
    when(
      () => storage.readSession(),
    ).thenAnswer((_) async => (token: 'jwt', userId: 'u1', role: 'moderator'));

    final session = await repo.restoreSession();

    expect(session, isNotNull);
    expect(session!.role, UserRole.moderator);
    expect(session.isStaff, isTrue);
  });
}
