import 'package:al_qari_mobile/core/config/env_config.dart';
import 'package:al_qari_mobile/core/storage/secure_token_storage.dart';
import 'package:dio/dio.dart';

/// Attaches `X-Auth-Token` to outgoing Al-Qari API requests and clears stale credentials on 401.
final class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this.tokenStorage, this.onUnauthorized});

  final TokenStorage tokenStorage;
  final void Function()? onUnauthorized;

  bool _isPublicAuthEndpoint(RequestOptions options) {
    final path = options.path.toLowerCase();
    return path.startsWith('/users/auth/') || path.contains('/users/auth/');
  }

  bool _isExternalUrl(RequestOptions options) {
    final rawPath = options.path;
    if (!rawPath.startsWith('http://') && !rawPath.startsWith('https://')) {
      return false;
    }
    final baseUri = Uri.tryParse(options.baseUrl);
    final targetUri = Uri.tryParse(rawPath);
    if (baseUri == null || targetUri == null || baseUri.host.isEmpty) {
      return true;
    }
    return baseUri.host.toLowerCase() != targetUri.host.toLowerCase();
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isPublicAuthEndpoint(options) && !_isExternalUrl(options)) {
      final token = await tokenStorage.readToken();
      if (token != null && token.isNotEmpty) {
        options.headers[EnvConfig.authHeaderName] = token;
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401 &&
        !_isPublicAuthEndpoint(err.requestOptions) &&
        !_isExternalUrl(err.requestOptions)) {
      await tokenStorage.clearSession();
      onUnauthorized?.call();
    }
    handler.next(err);
  }
}
