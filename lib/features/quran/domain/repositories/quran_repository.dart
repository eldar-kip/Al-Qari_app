import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';

/// Domain contract for Quran metadata, surah catalog, reader content, quotes, and audio URLs.
abstract interface class QuranRepository {
  Future<Result<QuranMetadata>> getMetadata({bool forceRefresh = false});

  Future<Result<List<QuranQuote>>> getQuotes(
    String lang, {
    bool forceRefresh = false,
  });

  Future<Result<List<SurahSummary>>> getSurahSummaries({
    required String riwayahId,
    required String langId,
    bool forceRefresh = false,
  });

  Future<Result<UnifiedSurah>> getUnifiedSurah({
    required int surahId,
    required String riwayahId,
    required String langId,
    required String tafsirId,
    required String transcriptionLang,
    required String reciterId,
    bool forceRefresh = false,
  });

  /// Fetches lightweight Arabic + translated first verse for "Surah of the Day".
  Future<
    Result<({int surahId, String title, String arabicName, String firstVerse})>
  >
  getSurahPreview({
    required int surahId,
    required String langId,
    String riwayahId = 'hafs',
  });

  Future<Result<List<SurahTimestamps>>> getTimestamps({
    required String riwayahId,
    required String reciterId,
    bool forceRefresh = false,
  });

  Future<Result<String>> getAudioUrl({
    required String riwayahId,
    required String reciterId,
    required int surahId,
  });
}
