import 'package:al_qari_mobile/core/utils/ydb_timestamp.dart';
import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';

/// Defensive, strict Dart 3 JSON parsers for Al-Qari-Server playlist responses.
abstract final class PlaylistJsonParser {
  static PlaylistOwner? parseOwner(Object? raw) {
    if (raw is! Map<String, Object?>) return null;
    final id = raw['id'];
    final username = raw['username'];
    if (id is! String || username is! String) return null;
    final avatarUrl = raw['avatar_url'];
    return PlaylistOwner(
      id: id,
      username: username,
      avatarUrl: avatarUrl is String ? avatarUrl : null,
    );
  }

  static PlaylistEntity parsePlaylist(Map<String, Object?> json) {
    final now = DateTime.now().toUtc();
    return PlaylistEntity(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      data: (json['data'] as String?) ?? '',
      isPublic: (json['is_public'] as bool?) ?? false,
      forkedFromId: json['forked_from_id'] as String?,
      createdAt: YdbTimestamp.tryParse(json['created_at']) ?? now,
      updatedAt: YdbTimestamp.tryParse(json['updated_at']) ?? now,
      owner: parseOwner(json['owner']),
      role: PlaylistRole.tryFromString(json['role'] as String?),
      addedAt: YdbTimestamp.tryParse(json['added_at']),
    );
  }

  static List<PlaylistEntity> parsePlaylistList(Object? rawList) {
    if (rawList is! List<Object?>) return const [];
    return rawList
        .whereType<Map<String, Object?>>()
        .map(parsePlaylist)
        .toList(growable: false);
  }

  static PlaylistMemberEntity parseMember(Map<String, Object?> json) {
    // Handle both server schema's `user` and SQL alias `owner` defensively.
    final userObj = parseOwner(json['user']) ?? parseOwner(json['owner']);
    final fallbackUsername = json['username'];
    final fallbackUserId = json['user_id'];
    final resolvedUser =
        userObj ??
        (fallbackUserId is String && fallbackUsername is String
            ? PlaylistOwner(
                id: fallbackUserId,
                username: fallbackUsername,
                avatarUrl: json['avatar_url'] as String?,
              )
            : null);

    return PlaylistMemberEntity(
      playlistId: (json['playlist_id'] as String?) ?? '',
      userId: fallbackUserId is String ? fallbackUserId : resolvedUser?.id,
      role:
          PlaylistRole.tryFromString(json['role'] as String?) ??
          PlaylistRole.viewer,
      addedAt: YdbTimestamp.tryParse(json['added_at']),
      user: resolvedUser,
    );
  }

  static List<PlaylistMemberEntity> parseMembersList(Object? rawList) {
    if (rawList is! List<Object?>) return const [];
    return rawList
        .whereType<Map<String, Object?>>()
        .map(parseMember)
        .toList(growable: false);
  }

  static PlaylistRelationEntity parseRelation(Map<String, Object?> json) {
    return PlaylistRelationEntity(
      playlistId: (json['playlist_id'] as String?) ?? '',
      userId: (json['user_id'] as String?) ?? '',
      role:
          PlaylistRole.tryFromString(json['role'] as String?) ??
          PlaylistRole.viewer,
      addedAt: YdbTimestamp.tryParse(json['added_at']),
    );
  }
}
