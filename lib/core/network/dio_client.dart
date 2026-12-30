import 'package:al_qari_mobile/core/config/env_config.dart';
import 'package:al_qari_mobile/core/network/auth_interceptor.dart';
import 'package:al_qari_mobile/core/storage/secure_token_storage.dart';
import 'package:al_qari_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'dio_client.g.dart';

/// Creates a configured [Dio] instance wired to Al-Qari-Server.
Dio createDioClient({
  required TokenStorage tokenStorage,
  String? baseUrl,
  void Function()? onUnauthorized,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl ?? EnvConfig.apiBaseUrl,
      connectTimeout: EnvConfig.connectTimeout,
      receiveTimeout: EnvConfig.receiveTimeout,
      sendTimeout: EnvConfig.sendTimeout,
      headers: const <String, Object?>{'Accept': 'application/json'},
      // FastAPI uses trailing slashes on some endpoints; preserve redirects safely.
      followRedirects: true,
    ),
  );

  dio.interceptors.add(
    AuthInterceptor(tokenStorage: tokenStorage, onUnauthorized: onUnauthorized),
  );

  return dio;
}

@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final storage = ref.watch(tokenStorageProvider);
  return createDioClient(
    tokenStorage: storage,
    onUnauthorized: () => ref.read(authSessionProvider.notifier).forceSignOut(),
  );
}
