import 'package:dio/dio.dart';

/// Remote Dio data source for `/playlists/*` endpoints.
abstract interface class PlaylistRemoteDataSource {
  Future<String> createPlaylist({
    required String title,
    required String data,
    required bool isPublic,
  });

  Future<Map<String, Object?>> getPublicPlaylists({
    required int limit,
    required int offset,
  });

  Future<Map<String, Object?>> searchPublicPlaylists({
    required String query,
    required int limit,
  });

  Future<Map<String, Object?>> getOwnedPlaylists();
  Future<Map<String, Object?>> getSharedPlaylists();
  Future<Map<String, Object?>> getPlaylist(String playlistId);

  Future<void> updatePlaylist({
    required String playlistId,
    String? title,
    String? data,
    bool? isPublic,
  });

  Future<void> deletePlaylist(String playlistId);
  Future<String> forkPlaylist(String playlistId);

  Future<String> generateShareToken({
    required String playlistId,
    required String role,
    required int expiresInHours,
  });

  Future<Map<String, Object?>> joinPlaylist(String token);
  Future<Map<String, Object?>> getMembers(String playlistId);
  Future<Map<String, Object?>> getRelation({
    required String playlistId,
    required String userId,
  });
  Future<void> removeMember({
    required String playlistId,
    required String targetUserId,
  });
}

final class DioPlaylistRemoteDataSource implements PlaylistRemoteDataSource {
  const DioPlaylistRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<String> createPlaylist({
    required String title,
    required String data,
    required bool isPublic,
  }) async {
    // Exact trailing slash matches FastAPI `@router.post("/")` under `/playlists`.
    final res = await _dio.post<Map<String, Object?>>(
      '/playlists/',
      data: <String, Object?>{
        'title': title.trim(),
        'data': data,
        'is_public': isPublic,
      },
    );
    return _requireString(res, 'playlist_id');
  }

  @override
  Future<Map<String, Object?>> getPublicPlaylists({
    required int limit,
    required int offset,
  }) async {
    final res = await _dio.get<Map<String, Object?>>(
      '/playlists/public',
      queryParameters: <String, Object?>{'limit': limit, 'offset': offset},
    );
    return _requireMap(res);
  }

  @override
  Future<Map<String, Object?>> searchPublicPlaylists({
    required String query,
    required int limit,
  }) async {
    final res = await _dio.get<Map<String, Object?>>(
      '/playlists/search',
      queryParameters: <String, Object?>{'q': query.trim(), 'limit': limit},
    );
    return _requireMap(res);
  }

  @override
  Future<Map<String, Object?>> getOwnedPlaylists() async {
    final res = await _dio.get<Map<String, Object?>>('/playlists/owned');
    return _requireMap(res);
  }

  @override
  Future<Map<String, Object?>> getSharedPlaylists() async {
    final res = await _dio.get<Map<String, Object?>>('/playlists/shared');
    return _requireMap(res);
  }

  @override
  Future<Map<String, Object?>> getPlaylist(String playlistId) async {
    final res = await _dio.get<Map<String, Object?>>('/playlists/$playlistId');
    return _requireMap(res);
  }

  @override
  Future<void> updatePlaylist({
    required String playlistId,
    String? title,
    String? data,
    bool? isPublic,
  }) async {
    final payload = <String, Object?>{
      if (title != null) 'title': title.trim(),
      'data': ?data,
      'is_public': ?isPublic,
    };
    await _dio.patch<void>('/playlists/$playlistId', data: payload);
  }

  @override
  Future<void> deletePlaylist(String playlistId) async {
    await _dio.delete<void>('/playlists/$playlistId');
  }

  @override
  Future<String> forkPlaylist(String playlistId) async {
    final res = await _dio.post<Map<String, Object?>>(
      '/playlists/$playlistId/fork',
    );
    return _requireString(res, 'playlist_id');
  }

  @override
  Future<String> generateShareToken({
    required String playlistId,
    required String role,
    required int expiresInHours,
  }) async {
    final res = await _dio.post<Map<String, Object?>>(
      '/playlists/$playlistId/share',
      data: <String, Object?>{'role': role, 'expires_in_hours': expiresInHours},
    );
    return _requireString(res, 'share_token');
  }

  @override
  Future<Map<String, Object?>> joinPlaylist(String token) async {
    final res = await _dio.post<Map<String, Object?>>(
      '/playlists/join/${token.trim()}',
    );
    return _requireMap(res);
  }

  @override
  Future<Map<String, Object?>> getMembers(String playlistId) async {
    final res = await _dio.get<Map<String, Object?>>(
      '/playlists/$playlistId/members',
    );
    return _requireMap(res);
  }

  @override
  Future<Map<String, Object?>> getRelation({
    required String playlistId,
    required String userId,
  }) async {
    final res = await _dio.get<Map<String, Object?>>(
      '/playlists/$playlistId/members/$userId',
    );
    return _requireMap(res);
  }

  @override
  Future<void> removeMember({
    required String playlistId,
    required String targetUserId,
  }) async {
    await _dio.delete<void>('/playlists/$playlistId/members/$targetUserId');
  }

  Map<String, Object?> _requireMap(Response<Map<String, Object?>> res) {
    final data = res.data;
    if (data == null) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: 'Empty response from ${res.requestOptions.path}',
      );
    }
    return data;
  }

  String _requireString(Response<Map<String, Object?>> res, String key) {
    final map = _requireMap(res);
    final value = map[key];
    if (value is! String || value.isEmpty) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: 'Missing "$key" in response from ${res.requestOptions.path}',
      );
    }
    return value;
  }
}
