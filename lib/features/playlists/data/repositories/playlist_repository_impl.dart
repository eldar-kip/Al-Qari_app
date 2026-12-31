import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/storage/cache_service.dart';
import 'package:al_qari_mobile/features/playlists/data/datasources/playlist_remote_datasource.dart';
import 'package:al_qari_mobile/features/playlists/data/models/playlist_json_parser.dart';
import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';
import 'package:al_qari_mobile/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:dio/dio.dart';

final class PlaylistRepositoryImpl implements PlaylistRepository {
  const PlaylistRepositoryImpl({
    required this.remoteDataSource,
    required this.cacheService,
  });

  static const Duration _detailCacheTtl = Duration(minutes: 5);
  static const Duration _listCacheTtl = Duration(days: 7);

  final PlaylistRemoteDataSource remoteDataSource;
  final CacheService cacheService;

  String _detailKey(String playlistId) => 'playlist_$playlistId';
  String _ownedKey(String userId) => 'playlists_owned_$userId';
  String _sharedKey(String userId) => 'playlists_shared_$userId';

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (e) {
      return FailureResult(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<String>> createPlaylist({
    required String title,
    required String data,
    required bool isPublic,
  }) {
    return _guard(
      () => remoteDataSource.createPlaylist(
        title: title,
        data: data,
        isPublic: isPublic,
      ),
    );
  }

  @override
  Future<Result<List<PlaylistEntity>>> getPublicPlaylists({
    int limit = 20,
    int offset = 0,
  }) {
    return _guard(() async {
      final raw = await remoteDataSource.getPublicPlaylists(
        limit: limit,
        offset: offset,
      );
      return PlaylistJsonParser.parsePlaylistList(raw['playlists']);
    });
  }

  @override
  Future<Result<List<PlaylistEntity>>> searchPublicPlaylists(
    String query, {
    int limit = 20,
  }) {
    return _guard(() async {
      final raw = await remoteDataSource.searchPublicPlaylists(
        query: query,
        limit: limit,
      );
      return PlaylistJsonParser.parsePlaylistList(raw['playlists']);
    });
  }

  Future<List<PlaylistEntity>?> _readCachedList(String key) async {
    try {
      final cached = await cacheService.read(key, allowExpired: true);
      if (cached is Map<String, Object?>) {
        return PlaylistJsonParser.parsePlaylistList(cached['playlists']);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<PlaylistEntity>?> getCachedOwnedPlaylists(String userId) =>
      _readCachedList(_ownedKey(userId));

  @override
  Future<List<PlaylistEntity>?> getCachedSharedPlaylists(String userId) =>
      _readCachedList(_sharedKey(userId));

  @override
  Future<Result<List<PlaylistEntity>>> getOwnedPlaylists({
    String? cacheUserId,
  }) async {
    try {
      final raw = await remoteDataSource.getOwnedPlaylists();
      if (cacheUserId != null) {
        await cacheService.write(
          _ownedKey(cacheUserId),
          raw,
          ttl: _listCacheTtl,
        );
      }
      return Success(PlaylistJsonParser.parsePlaylistList(raw['playlists']));
    } on DioException catch (e) {
      if (cacheUserId != null) {
        final cached = await _readCachedList(_ownedKey(cacheUserId));
        if (cached != null) return Success(cached);
      }
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (e) {
      if (cacheUserId != null) {
        final cached = await _readCachedList(_ownedKey(cacheUserId));
        if (cached != null) return Success(cached);
      }
      return FailureResult(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<List<PlaylistEntity>>> getSharedPlaylists({
    String? cacheUserId,
  }) async {
    try {
      final raw = await remoteDataSource.getSharedPlaylists();
      if (cacheUserId != null) {
        await cacheService.write(
          _sharedKey(cacheUserId),
          raw,
          ttl: _listCacheTtl,
        );
      }
      return Success(PlaylistJsonParser.parsePlaylistList(raw['playlists']));
    } on DioException catch (e) {
      if (cacheUserId != null) {
        final cached = await _readCachedList(_sharedKey(cacheUserId));
        if (cached != null) return Success(cached);
      }
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (e) {
      if (cacheUserId != null) {
        final cached = await _readCachedList(_sharedKey(cacheUserId));
        if (cached != null) return Success(cached);
      }
      return FailureResult(UnknownFailure(cause: e));
    }
  }

  @override
  Future<void> clearUserPlaylistCaches(String userId) async {
    await Future.wait([
      cacheService.delete(_ownedKey(userId)),
      cacheService.delete(_sharedKey(userId)),
    ]);
  }

  @override
  Future<Result<PlaylistEntity>> getPlaylist(
    String playlistId, {
    bool forceRefresh = false,
  }) {
    return _guard(() async {
      final key = _detailKey(playlistId);
      if (!forceRefresh) {
        final cached = await cacheService.read(key);
        if (cached is Map<String, Object?>) {
          return PlaylistJsonParser.parsePlaylist(cached);
        }
      }

      final raw = await remoteDataSource.getPlaylist(playlistId);
      await cacheService.write(key, raw, ttl: _detailCacheTtl);
      return PlaylistJsonParser.parsePlaylist(raw);
    });
  }

  @override
  Future<Result<void>> updatePlaylist({
    required String playlistId,
    String? title,
    String? data,
    bool? isPublic,
  }) {
    return _guard(() async {
      await remoteDataSource.updatePlaylist(
        playlistId: playlistId,
        title: title,
        data: data,
        isPublic: isPublic,
      );
      await cacheService.delete(_detailKey(playlistId));
    });
  }

  @override
  Future<Result<void>> deletePlaylist(String playlistId) {
    return _guard(() async {
      await remoteDataSource.deletePlaylist(playlistId);
      await cacheService.delete(_detailKey(playlistId));
    });
  }

  @override
  Future<Result<String>> forkPlaylist(String playlistId) {
    return _guard(() => remoteDataSource.forkPlaylist(playlistId));
  }

  @override
  Future<Result<String>> generateShareToken({
    required String playlistId,
    required PlaylistRole role,
    int expiresInHours = 24,
  }) {
    return _guard(
      () => remoteDataSource.generateShareToken(
        playlistId: playlistId,
        role: role.name,
        expiresInHours: expiresInHours,
      ),
    );
  }

  @override
  Future<Result<({String playlistId, PlaylistRole role})>> joinPlaylist(
    String token,
  ) {
    return _guard(() async {
      final raw = await remoteDataSource.joinPlaylist(token);
      final id = (raw['playlist_id'] as String?) ?? '';
      final role =
          PlaylistRole.tryFromString(raw['role'] as String?) ??
          PlaylistRole.viewer;
      return (playlistId: id, role: role);
    });
  }

  @override
  Future<Result<List<PlaylistMemberEntity>>> getMembers(String playlistId) {
    return _guard(() async {
      final raw = await remoteDataSource.getMembers(playlistId);
      return PlaylistJsonParser.parseMembersList(raw['members']);
    });
  }

  @override
  Future<Result<PlaylistRelationEntity>> getRelation({
    required String playlistId,
    required String userId,
  }) {
    return _guard(() async {
      final raw = await remoteDataSource.getRelation(
        playlistId: playlistId,
        userId: userId,
      );
      return PlaylistJsonParser.parseRelation(raw);
    });
  }

  @override
  Future<Result<void>> removeMember({
    required String playlistId,
    required String targetUserId,
  }) {
    return _guard(
      () => remoteDataSource.removeMember(
        playlistId: playlistId,
        targetUserId: targetUserId,
      ),
    );
  }
}
