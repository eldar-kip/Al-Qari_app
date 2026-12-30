import 'package:al_qari_mobile/core/error/app_failure.dart';

/// Deterministic key uniquely identifying an offline surah audio file.
String audioCacheKey({
  required String riwayahId,
  required String reciterId,
  required int surahId,
}) {
  final safeRiwayah = riwayahId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
  final safeReciter = reciterId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
  final paddedSurah = surahId.toString().padLeft(3, '0');
  return '${safeRiwayah}_${safeReciter}_$paddedSurah';
}

/// Domain contract for downloading, querying, and managing offline surah MP3 files.
abstract interface class AudioCacheRepository {
  Future<String?> getLocalFilePath({
    required String riwayahId,
    required String reciterId,
    required int surahId,
  });

  Future<Set<String>> listDownloadedKeys();

  Future<Result<String>> downloadSurahAudio({
    required String url,
    required String riwayahId,
    required String reciterId,
    required int surahId,
    void Function(double progress)? onProgress,
  });

  void cancelDownload({
    required String riwayahId,
    required String reciterId,
    required int surahId,
  });

  Future<void> deleteDownloadedAudio({
    required String riwayahId,
    required String reciterId,
    required int surahId,
  });

  Future<int> getTotalBytes();

  Future<void> clearAll();
}
