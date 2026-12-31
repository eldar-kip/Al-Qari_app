import 'dart:convert';
import 'dart:io';

import 'package:al_qari_mobile/features/downloads/domain/entities/offline_downloads.dart';
import 'package:al_qari_mobile/features/downloads/domain/repositories/offline_downloads_repository.dart';
import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:path_provider/path_provider.dart';

/// Private app-sandboxed JSON store for offline surahs (text + tafsir) and playlists.
///
/// Stored under `getApplicationSupportDirectory()/al_qari_private_downloads/` with a
/// `.nomedia` marker so files are invisible to galleries, file browsers, and other apps.
final class FileOfflineDownloadsRepository
    implements OfflineDownloadsRepository {
  FileOfflineDownloadsRepository({
    Future<Directory> Function()? directoryResolver,
  }) : _directoryResolver = directoryResolver ?? _defaultRootDirectory;

  final Future<Directory> Function() _directoryResolver;

  static Future<Directory> _defaultRootDirectory() async {
    final baseDir = await getApplicationSupportDirectory();
    final root = Directory('${baseDir.path}/al_qari_private_downloads');
    if (!await root.exists()) {
      await root.create(recursive: true);
    }
    return root;
  }

  Future<Directory> _ensureRoot() async {
    final root = await _directoryResolver();
    if (!await root.exists()) {
      await root.create(recursive: true);
    }
    final nomedia = File('${root.path}/.nomedia');
    if (!await nomedia.exists()) {
      await nomedia.create();
    }
    return root;
  }

  Future<Directory> _surahsDir() async {
    final root = await _ensureRoot();
    final dir = Directory('${root.path}/surahs');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<Directory> _playlistsDir() async {
    final root = await _ensureRoot();
    final dir = Directory('${root.path}/playlists');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  String _safeFileName(String raw) =>
      raw.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');

  Future<void> _atomicWriteJson(File target, Map<String, Object?> json) async {
    final temp = File('${target.path}.part');
    await temp.writeAsString(jsonEncode(json), flush: true);
    if (await target.exists()) {
      await target.delete();
    }
    await temp.rename(target.path);
  }

  @override
  Future<List<DownloadedSurahPack>> listDownloadedSurahs() async {
    try {
      final dir = await _surahsDir();
      final result = <DownloadedSurahPack>[];
      await for (final entity in dir.list()) {
        if (entity is File && entity.path.endsWith('.json')) {
          final parsed = await _readSurahFile(entity);
          if (parsed != null) result.add(parsed);
        }
      }
      result.sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));
      return result;
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<DownloadedSurahPack?> getDownloadedSurah(String packId) async {
    try {
      final dir = await _surahsDir();
      final file = File('${dir.path}/${_safeFileName(packId)}.json');
      if (!await file.exists()) return null;
      return await _readSurahFile(file);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveDownloadedSurah(DownloadedSurahPack pack) async {
    final dir = await _surahsDir();
    final file = File('${dir.path}/${_safeFileName(pack.packId)}.json');
    await _atomicWriteJson(file, _encodeSurahPack(pack));
  }

  @override
  Future<void> deleteDownloadedSurah(String packId) async {
    final dir = await _surahsDir();
    final file = File('${dir.path}/${_safeFileName(packId)}.json');
    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<List<DownloadedPlaylistPack>> listDownloadedPlaylists() async {
    try {
      final dir = await _playlistsDir();
      final result = <DownloadedPlaylistPack>[];
      await for (final entity in dir.list()) {
        if (entity is File && entity.path.endsWith('.json')) {
          final parsed = await _readPlaylistFile(entity);
          if (parsed != null) result.add(parsed);
        }
      }
      result.sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));
      return result;
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<DownloadedPlaylistPack?> getDownloadedPlaylist(
    String playlistId,
  ) async {
    try {
      final dir = await _playlistsDir();
      final file = File('${dir.path}/${_safeFileName(playlistId)}.json');
      if (!await file.exists()) return null;
      return await _readPlaylistFile(file);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveDownloadedPlaylist(DownloadedPlaylistPack pack) async {
    final dir = await _playlistsDir();
    final file = File('${dir.path}/${_safeFileName(pack.playlist.id)}.json');
    await _atomicWriteJson(file, _encodePlaylistPack(pack));
  }

  @override
  Future<void> deleteDownloadedPlaylist(String playlistId) async {
    final dir = await _playlistsDir();
    final file = File('${dir.path}/${_safeFileName(playlistId)}.json');
    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<int> getTotalBytes() async {
    try {
      final root = await _ensureRoot();
      var total = 0;
      await for (final entity in root.list(recursive: true)) {
        if (entity is File && entity.path.endsWith('.json')) {
          total += await entity.length();
        }
      }
      return total;
    } catch (_) {
      return 0;
    }
  }

  @override
  Future<void> clearAll() async {
    final root = await _ensureRoot();
    for (final name in const ['surahs', 'playlists']) {
      final sub = Directory('${root.path}/$name');
      if (await sub.exists()) {
        await for (final entity in sub.list()) {
          if (entity is File) {
            await entity.delete();
          }
        }
      }
    }
  }

  Future<DownloadedSurahPack?> _readSurahFile(File file) async {
    try {
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return null;
      return _decodeSurahPack(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<DownloadedPlaylistPack?> _readPlaylistFile(File file) async {
    try {
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return null;
      return _decodePlaylistPack(decoded);
    } catch (_) {
      return null;
    }
  }

  Map<String, Object?> _encodeSurahPack(DownloadedSurahPack pack) {
    return <String, Object?>{
      'packId': pack.packId,
      'riwayahId': pack.riwayahId,
      'languageId': pack.languageId,
      'tafsirId': pack.tafsirId,
      'reciterId': pack.reciterId,
      'downloadedAt': pack.downloadedAt.toUtc().toIso8601String(),
      'surah': _encodeSurah(pack.surah),
    };
  }

  DownloadedSurahPack? _decodeSurahPack(Map<String, Object?> map) {
    final packId = map['packId'];
    final surahRaw = map['surah'];
    if (packId is! String || surahRaw is! Map<String, Object?>) return null;
    final surah = _decodeSurah(surahRaw);
    if (surah == null) return null;

    return DownloadedSurahPack(
      packId: packId,
      surah: surah,
      riwayahId: (map['riwayahId'] as String?) ?? 'hafs',
      languageId: (map['languageId'] as String?) ?? 'ru',
      tafsirId: (map['tafsirId'] as String?) ?? '',
      reciterId: (map['reciterId'] as String?) ?? '',
      downloadedAt:
          DateTime.tryParse((map['downloadedAt'] as String?) ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

  Map<String, Object?> _encodePlaylistPack(DownloadedPlaylistPack pack) {
    final pl = pack.playlist;
    return <String, Object?>{
      'downloadedAt': pack.downloadedAt.toUtc().toIso8601String(),
      'playlist': <String, Object?>{
        'id': pl.id,
        'title': pl.title,
        'data': pl.data,
        'isPublic': pl.isPublic,
        'forkedFromId': pl.forkedFromId,
        'createdAt': pl.createdAt.toUtc().toIso8601String(),
        'updatedAt': pl.updatedAt.toUtc().toIso8601String(),
        'role': pl.role?.name,
        'addedAt': pl.addedAt?.toUtc().toIso8601String(),
        if (pl.owner != null)
          'owner': <String, Object?>{
            'id': pl.owner!.id,
            'username': pl.owner!.username,
            'avatarUrl': pl.owner!.avatarUrl,
          },
      },
      'tracks': pack.tracks
          .map(
            (t) => <String, Object?>{
              'track': <String, Object?>{
                'surahNumber': t.track.surahNumber,
                'riwayahId': t.track.riwayahId,
                'reciterId': t.track.reciterId,
                'translationId': t.track.translationId,
                'tafsirId': t.track.tafsirId,
                'ayahs': t.track.ayahs,
              },
              'surah': _encodeSurah(t.surah),
            },
          )
          .toList(growable: false),
    };
  }

  DownloadedPlaylistPack? _decodePlaylistPack(Map<String, Object?> map) {
    final plRaw = map['playlist'];
    final tracksRaw = map['tracks'];
    if (plRaw is! Map<String, Object?> || tracksRaw is! List<Object?>) {
      return null;
    }
    final id = plRaw['id'];
    final title = plRaw['title'];
    if (id is! String || title is! String) return null;

    final ownerRaw = plRaw['owner'];
    PlaylistOwner? owner;
    if (ownerRaw is Map<String, Object?>) {
      final ownerId = ownerRaw['id'];
      final username = ownerRaw['username'];
      if (ownerId is String && username is String) {
        owner = PlaylistOwner(
          id: ownerId,
          username: username,
          avatarUrl: ownerRaw['avatarUrl'] as String?,
        );
      }
    }

    final playlist = PlaylistEntity(
      id: id,
      title: title,
      data: (plRaw['data'] as String?) ?? '',
      isPublic: (plRaw['isPublic'] as bool?) ?? false,
      forkedFromId: plRaw['forkedFromId'] as String?,
      createdAt:
          DateTime.tryParse((plRaw['createdAt'] as String?) ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      updatedAt:
          DateTime.tryParse((plRaw['updatedAt'] as String?) ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      owner: owner,
      role: PlaylistRole.tryFromString(plRaw['role'] as String?),
      addedAt: plRaw['addedAt'] is String
          ? DateTime.tryParse(plRaw['addedAt']! as String)
          : null,
    );

    final tracks = <DownloadedPlaylistTrackSnapshot>[];
    for (final item in tracksRaw) {
      if (item is! Map<String, Object?>) continue;
      final trackRaw = item['track'];
      final surahRaw = item['surah'];
      if (trackRaw is! Map<String, Object?> ||
          surahRaw is! Map<String, Object?>) {
        continue;
      }
      final surah = _decodeSurah(surahRaw);
      if (surah == null) continue;
      final ayahsRaw = trackRaw['ayahs'];
      final ayahs = ayahsRaw is List<Object?>
          ? ayahsRaw.whereType<int>().toList(growable: false)
          : const <int>[];

      tracks.add(
        DownloadedPlaylistTrackSnapshot(
          track: PlaylistTrack(
            surahNumber: (trackRaw['surahNumber'] as int?) ?? surah.id,
            riwayahId: (trackRaw['riwayahId'] as String?) ?? 'hafs',
            reciterId: (trackRaw['reciterId'] as String?) ?? '',
            translationId: (trackRaw['translationId'] as String?) ?? 'ru',
            tafsirId: (trackRaw['tafsirId'] as String?) ?? '',
            ayahs: ayahs,
          ),
          surah: surah,
        ),
      );
    }

    return DownloadedPlaylistPack(
      playlist: playlist,
      tracks: tracks,
      downloadedAt:
          DateTime.tryParse((map['downloadedAt'] as String?) ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

  Map<String, Object?> _encodeSurah(UnifiedSurah surah) {
    return <String, Object?>{
      'id': surah.id,
      'name': surah.name,
      'nameArabic': surah.nameArabic,
      'revelationType': surah.revelationType.name,
      'versesCount': surah.versesCount,
      'ayahs': surah.ayahs
          .map(
            (a) => <String, Object?>{
              'number': a.number,
              'arabic': a.arabic,
              'translation': a.translation,
              'transcription': a.transcription,
              'tafsir': a.tafsir,
              if (a.timestamp != null)
                'timestamp': <String, Object?>{
                  'startSeconds': a.timestamp!.startSeconds,
                  'endSeconds': a.timestamp!.endSeconds,
                },
            },
          )
          .toList(growable: false),
    };
  }

  UnifiedSurah? _decodeSurah(Map<String, Object?> map) {
    final id = map['id'];
    final name = map['name'];
    final nameArabic = map['nameArabic'];
    final ayahsRaw = map['ayahs'];
    if (id is! int ||
        name is! String ||
        nameArabic is! String ||
        ayahsRaw is! List<Object?>) {
      return null;
    }

    final ayahs = <UnifiedAyah>[];
    for (final raw in ayahsRaw) {
      if (raw is! Map<String, Object?>) continue;
      final number = raw['number'];
      final arabic = raw['arabic'];
      if (number is! int || arabic is! String) continue;
      final tsRaw = raw['timestamp'];
      AyahTimestamp? ts;
      if (tsRaw is Map<String, Object?>) {
        final start = (tsRaw['startSeconds'] as num?)?.toDouble();
        final end = (tsRaw['endSeconds'] as num?)?.toDouble();
        if (start != null && end != null) {
          ts = AyahTimestamp(startSeconds: start, endSeconds: end);
        }
      }
      ayahs.add(
        UnifiedAyah(
          number: number,
          arabic: arabic,
          translation: raw['translation'] as String?,
          transcription: raw['transcription'] as String?,
          tafsir: raw['tafsir'] as String?,
          timestamp: ts,
        ),
      );
    }

    return UnifiedSurah(
      id: id,
      name: name,
      nameArabic: nameArabic,
      revelationType: RevelationType.fromString(
        map['revelationType'] as String?,
      ),
      versesCount: (map['versesCount'] as int?) ?? ayahs.length,
      ayahs: ayahs,
    );
  }
}
