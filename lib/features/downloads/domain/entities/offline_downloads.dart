import 'package:al_qari_mobile/features/audio_player/domain/repositories/audio_cache_repository.dart';
import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';

/// Deterministic identifier for an offline surah bundle combining text, tafsir, and reciter.
String surahOfflinePackId({
  required int surahId,
  required String riwayahId,
  required String languageId,
  required String tafsirId,
  required String reciterId,
}) {
  String clean(String raw) => raw.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');

  final paddedSurah = surahId.toString().padLeft(3, '0');
  return 's${paddedSurah}_${clean(riwayahId)}_${clean(languageId)}_'
      '${clean(tafsirId)}_${clean(reciterId)}';
}

/// Complete offline snapshot of a single surah (Arabic, translation, transcription, tafsir, timestamps).
final class DownloadedSurahPack {
  const DownloadedSurahPack({
    required this.packId,
    required this.surah,
    required this.riwayahId,
    required this.languageId,
    required this.tafsirId,
    required this.reciterId,
    required this.downloadedAt,
  });

  final String packId;
  final UnifiedSurah surah;
  final String riwayahId;
  final String languageId;
  final String tafsirId;
  final String reciterId;
  final DateTime downloadedAt;

  String get audioKey => audioCacheKey(
    riwayahId: riwayahId,
    reciterId: reciterId,
    surahId: surah.id,
  );
}

/// Complete offline snapshot of one track inside a downloaded playlist.
final class DownloadedPlaylistTrackSnapshot {
  const DownloadedPlaylistTrackSnapshot({
    required this.track,
    required this.surah,
  });

  final PlaylistTrack track;
  final UnifiedSurah surah;

  String get effectiveRiwayah =>
      track.riwayahId.isNotEmpty ? track.riwayahId : 'hafs';

  String get effectiveReciter => track.reciterId.isNotEmpty
      ? track.reciterId
      : 'abdur_rashid_sufi_qdc_64k';

  String get audioKey => audioCacheKey(
    riwayahId: effectiveRiwayah,
    reciterId: effectiveReciter,
    surahId: surah.id,
  );
}

/// Complete offline snapshot of a downloaded playlist and all its track contents.
final class DownloadedPlaylistPack {
  const DownloadedPlaylistPack({
    required this.playlist,
    required this.tracks,
    required this.downloadedAt,
  });

  final PlaylistEntity playlist;
  final List<DownloadedPlaylistTrackSnapshot> tracks;
  final DateTime downloadedAt;
}
