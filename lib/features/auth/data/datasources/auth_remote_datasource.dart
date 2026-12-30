import 'package:al_qari_mobile/features/auth/data/models/auth_dtos.dart';
import 'package:dio/dio.dart';

/// Remote Dio data source for `/users/auth/*` endpoints.
abstract interface class AuthRemoteDataSource {
  Future<void> requestMagicLink({required String email, required String lang});

  Future<TokenVerifyResponseDto> verifyMagicLink(String token);
}

final class DioAuthRemoteDataSource implements AuthRemoteDataSource {
  const DioAuthRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<void> requestMagicLink({
    required String email,
    required String lang,
  }) async {
    await _dio.post<void>(
      '/users/auth/magic-link',
      data: <String, Object?>{'email': email.trim(), 'lang': lang},
    );
  }

  @override
  Future<TokenVerifyResponseDto> verifyMagicLink(String token) async {
    final response = await _dio.post<Map<String, Object?>>(
      '/users/auth/verify',
      queryParameters: <String, Object?>{'token': token.trim()},
    );
    final body = response.data;
    if (body == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Empty response from /users/auth/verify',
      );
    }
    return TokenVerifyResponseDto.fromJson(body);
  }
}
