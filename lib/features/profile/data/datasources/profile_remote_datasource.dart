import 'package:al_qari_mobile/features/profile/data/models/profile_dtos.dart';
import 'package:dio/dio.dart';

/// Remote Dio data source for `/users/*` profile and moderation endpoints.
abstract interface class ProfileRemoteDataSource {
  Future<UserProfileDto> getUserProfile(String userId);
  Future<void> updateUsername(String username);
  Future<AvatarUploadResponseDto> uploadAvatar({
    required List<int> bytes,
    required String filename,
  });
  Future<void> deleteUser();
  Future<void> banUser(String targetUserId, {String? reason});
  Future<void> unbanUser(String targetUserId);
}

final class DioProfileRemoteDataSource implements ProfileRemoteDataSource {
  const DioProfileRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<UserProfileDto> getUserProfile(String userId) async {
    final response = await _dio.get<Map<String, Object?>>('/users/$userId');
    final body = response.data;
    if (body == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Empty profile response',
      );
    }
    return UserProfileDto.fromJson(body);
  }

  @override
  Future<void> updateUsername(String username) async {
    // Exact trailing slash matches FastAPI `@router.patch("/")` under `/users`.
    await _dio.patch<void>(
      '/users/',
      data: <String, Object?>{'username': username.trim()},
    );
  }

  @override
  Future<AvatarUploadResponseDto> uploadAvatar({
    required List<int> bytes,
    required String filename,
  }) async {
    final formData = FormData.fromMap(<String, Object?>{
      'file': MultipartFile.fromBytes(bytes, filename: filename),
    });
    final response = await _dio.post<Map<String, Object?>>(
      '/users/avatar',
      data: formData,
    );
    final body = response.data;
    if (body == null) {
      throw DioException(
        requestOptions: response.requestOptions,
        message: 'Empty avatar upload response',
      );
    }
    return AvatarUploadResponseDto.fromJson(body);
  }

  @override
  Future<void> deleteUser() async {
    await _dio.delete<void>('/users/');
  }

  @override
  Future<void> banUser(String targetUserId, {String? reason}) async {
    final trimmedReason = reason?.trim();
    await _dio.post<void>(
      '/users/$targetUserId/ban',
      queryParameters: (trimmedReason != null && trimmedReason.isNotEmpty)
          ? <String, Object?>{'reason': trimmedReason}
          : null,
    );
  }

  @override
  Future<void> unbanUser(String targetUserId) async {
    await _dio.delete<void>('/users/$targetUserId/ban');
  }
}
