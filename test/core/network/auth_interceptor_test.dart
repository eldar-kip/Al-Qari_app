import 'package:al_qari_mobile/core/config/env_config.dart';
import 'package:al_qari_mobile/core/network/auth_interceptor.dart';
import 'package:al_qari_mobile/core/storage/secure_token_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockTokenStorage extends Mock implements TokenStorage {}

class _MockRequestHandler extends Mock implements RequestInterceptorHandler {}

class _MockErrorHandler extends Mock implements ErrorInterceptorHandler {}

void main() {
  late _MockTokenStorage tokenStorage;
  late _MockRequestHandler requestHandler;
  late _MockErrorHandler errorHandler;

  setUpAll(() {
    registerFallbackValue(RequestOptions(path: '/fallback'));
    registerFallbackValue(
      DioException(requestOptions: RequestOptions(path: '/fallback')),
    );
  });

  setUp(() {
    tokenStorage = _MockTokenStorage();
    requestHandler = _MockRequestHandler();
    errorHandler = _MockErrorHandler();
  });

  test('attaches X-Auth-Token header when token is present', () async {
    when(() => tokenStorage.readToken()).thenAnswer((_) async => 'jwt_123');
    final interceptor = AuthInterceptor(tokenStorage: tokenStorage);
    final options = RequestOptions(path: '/playlists/owned');

    await interceptor.onRequest(options, requestHandler);

    expect(options.headers[EnvConfig.authHeaderName], 'jwt_123');
    verify(() => requestHandler.next(options)).called(1);
  });

  test('omits X-Auth-Token header when token is null', () async {
    when(() => tokenStorage.readToken()).thenAnswer((_) async => null);
    final interceptor = AuthInterceptor(tokenStorage: tokenStorage);
    final options = RequestOptions(path: '/metadata/');

    await interceptor.onRequest(options, requestHandler);

    expect(options.headers.containsKey(EnvConfig.authHeaderName), isFalse);
    verify(() => requestHandler.next(options)).called(1);
  });

  test('clears session and invokes callback on 401 response', () async {
    when(() => tokenStorage.clearSession()).thenAnswer((_) async {});
    var unauthorizedCalled = false;
    final interceptor = AuthInterceptor(
      tokenStorage: tokenStorage,
      onUnauthorized: () => unauthorizedCalled = true,
    );
    final options = RequestOptions(path: '/playlists/my');
    final error = DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response<void>(requestOptions: options, statusCode: 401),
    );

    await interceptor.onError(error, errorHandler);

    verify(() => tokenStorage.clearSession()).called(1);
    expect(unauthorizedCalled, isTrue);
    verify(() => errorHandler.next(error)).called(1);
  });

  test('skips X-Auth-Token and session wipe for /users/auth/* and external S3 URLs', () async {
    when(() => tokenStorage.readToken()).thenAnswer((_) async => 'jwt_123');
    var unauthorizedCalled = false;
    final interceptor = AuthInterceptor(
      tokenStorage: tokenStorage,
      onUnauthorized: () => unauthorizedCalled = true,
    );

    final verifyOptions = RequestOptions(
      baseUrl: 'https://api.example.com',
      path: '/users/auth/verify',
    );
    await interceptor.onRequest(verifyOptions, requestHandler);
    expect(
      verifyOptions.headers.containsKey(EnvConfig.authHeaderName),
      isFalse,
    );

    final s3Options = RequestOptions(
      baseUrl: 'https://api.example.com',
      path:
          'https://storage.yandexcloud.net/bucket/001.mp3?X-Amz-Signature=abc',
    );
    await interceptor.onRequest(s3Options, requestHandler);
    expect(s3Options.headers.containsKey(EnvConfig.authHeaderName), isFalse);

    final verify401 = DioException(
      requestOptions: verifyOptions,
      type: DioExceptionType.badResponse,
      response: Response<void>(requestOptions: verifyOptions, statusCode: 401),
    );
    await interceptor.onError(verify401, errorHandler);
    verifyNever(() => tokenStorage.clearSession());
    expect(unauthorizedCalled, isFalse);
  });
}
