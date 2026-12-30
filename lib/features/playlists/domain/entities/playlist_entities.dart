import 'package:al_qari_mobile/features/playlists/domain/playlist_dsl_codec.dart';

/// Access roles for collaborative playlists.
enum PlaylistRole {
  owner,
  editor,
  viewer;

  bool get canEdit => this == owner || this == editor;

  static PlaylistRole? tryFromString(String? raw) {
    return switch (raw?.toLowerCase()) {
      'owner' => PlaylistRole.owner,
      'editor' => PlaylistRole.editor,
      'viewer' => PlaylistRole.viewer,
      _ => null,
    };
  }
}

/// Lightweight owner / member profile info embedded in playlist & forum responses.
final class PlaylistOwner {
  const PlaylistOwner({
    required this.id,
    required this.username,
    this.avatarUrl,
  });

  final String id;
  final String username;
  final String? avatarUrl;

  String get initial =>
      username.trim().isNotEmpty ? username.trim()[0].toUpperCase() : 'U';
}

/// Decoded track block inside `playlist.data`.
final class PlaylistTrack {
  const PlaylistTrack({
    required this.surahNumber,
    required this.riwayahId,
    required this.reciterId,
    required this.translationId,
    required this.tafsirId,
    required this.ayahs,
  });

  final int surahNumber;
  final String riwayahId;
  final String reciterId;
  final String translationId;
  final String tafsirId;

  /// Sorted, deduplicated list of ayah numbers; empty means full surah.
  final List<int> ayahs;

  bool get isFullSurah => ayahs.isEmpty;
}

/// Core playlist entity matching Al-Qari-Server's `PlaylistResponse`.
final class PlaylistEntity {
  const PlaylistEntity({
    required this.id,
    required this.title,
    required this.data,
    required this.isPublic,
    required this.createdAt,
    required this.updatedAt,
    this.forkedFromId,
    this.owner,
    this.role,
    this.addedAt,
  });

  final String id;
  final String title;
  final String data;
  final bool isPublic;
  final String? forkedFromId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final PlaylistOwner? owner;
  final PlaylistRole? role;
  final DateTime? addedAt;

  List<PlaylistTrack> get tracks => PlaylistDslCodec.parse(data);
}

/// Collaborator membership record returned by `GET /playlists/{id}/members`.
final class PlaylistMemberEntity {
  const PlaylistMemberEntity({
    required this.playlistId,
    required this.role,
    this.userId,
    this.addedAt,
    this.user,
  });

  final String playlistId;
  final String? userId;
  final PlaylistRole role;
  final DateTime? addedAt;
  final PlaylistOwner? user;

  String get resolvedUserId => user?.id ?? userId ?? '';
}

/// User's permission relation to a specific playlist.
final class PlaylistRelationEntity {
  const PlaylistRelationEntity({
    required this.playlistId,
    required this.userId,
    required this.role,
    this.addedAt,
  });

  final String playlistId;
  final String userId;
  final PlaylistRole role;
  final DateTime? addedAt;
}
