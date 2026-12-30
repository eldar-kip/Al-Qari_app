import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';

/// Domain contract for all Al-Qari playlist CRUD, search, sharing, and membership APIs.
abstract interface class PlaylistRepository {
  Future<Result<String>> createPlaylist({
    required String title,
    required String data,
    required bool isPublic,
  });

  Future<Result<List<PlaylistEntity>>> getPublicPlaylists({
    int limit = 20,
    int offset = 0,
  });

  Future<Result<List<PlaylistEntity>>> searchPublicPlaylists(
    String query, {
    int limit = 20,
  });

  Future<Result<List<PlaylistEntity>>> getOwnedPlaylists();

  Future<Result<List<PlaylistEntity>>> getSharedPlaylists();

  Future<Result<PlaylistEntity>> getPlaylist(
    String playlistId, {
    bool forceRefresh = false,
  });

  Future<Result<void>> updatePlaylist({
    required String playlistId,
    String? title,
    String? data,
    bool? isPublic,
  });

  Future<Result<void>> deletePlaylist(String playlistId);

  Future<Result<String>> forkPlaylist(String playlistId);

  Future<Result<String>> generateShareToken({
    required String playlistId,
    required PlaylistRole role,
    int expiresInHours = 24,
  });

  Future<Result<({String playlistId, PlaylistRole role})>> joinPlaylist(
    String token,
  );

  Future<Result<List<PlaylistMemberEntity>>> getMembers(String playlistId);

  Future<Result<PlaylistRelationEntity>> getRelation({
    required String playlistId,
    required String userId,
  });

  Future<Result<void>> removeMember({
    required String playlistId,
    required String targetUserId,
  });
}
