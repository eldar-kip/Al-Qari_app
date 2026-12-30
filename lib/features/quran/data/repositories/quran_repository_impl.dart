import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/storage/cache_service.dart';
import 'package:al_qari_mobile/features/quran/data/datasources/quran_remote_datasource.dart';
import 'package:al_qari_mobile/features/quran/data/models/quran_json_parser.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:al_qari_mobile/features/quran/domain/repositories/quran_repository.dart';
import 'package:dio/dio.dart';

final class QuranRepositoryImpl implements QuranRepository {
  const QuranRepositoryImpl({
    required this.remoteDataSource,
    required this.cacheService,
  });

  static const Duration _metadataTtl = Duration(minutes: 15);
  static const Duration _quotesTtl = Duration(hours: 24);
  static const Duration _contentTtl = Duration(days: 7);

  final QuranRemoteDataSource remoteDataSource;
  final CacheService cacheService;

  Future<T> _cachedJson<T>({
    required String key,
    required Duration ttl,
    required bool forceRefresh,
    required Future<T> Function() fetcher,
  }) async {
    if (!forceRefresh) {
      final fresh = await cacheService.read(key);
      if (fresh is T) return fresh;
    }

    try {
      final fetched = await fetcher();
      await cacheService.write(key, fetched, ttl: ttl);
      return fetched;
    } catch (_) {
      final stale = await cacheService.read(key, allowExpired: true);
      if (stale is T) return stale;
      rethrow;
    }
  }

  @override
  Future<Result<QuranMetadata>> getMetadata({bool forceRefresh = false}) async {
    try {
      final raw = await _cachedJson<Map<String, Object?>>(
        key: 'quran_metadata',
        ttl: _metadataTtl,
        forceRefresh: forceRefresh,
        fetcher: remoteDataSource.getMetadataRaw,
      );
      return Success(QuranJsonParser.parseMetadata(raw));
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (e) {
      return FailureResult(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<List<QuranQuote>>> getQuotes(
    String lang, {
    bool forceRefresh = false,
  }) async {
    try {
      final raw = await _cachedJson<List<Object?>>(
        key: 'quran_quotes_$lang',
        ttl: _quotesTtl,
        forceRefresh: forceRefresh,
        fetcher: () => remoteDataSource.getQuotesRaw(lang),
      );
      return Success(QuranJsonParser.parseQuotes(raw));
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (e) {
      return FailureResult(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<List<SurahSummary>>> getSurahSummaries({
    required String riwayahId,
    required String langId,
    bool forceRefresh = false,
  }) async {
    try {
      final results = await Future.wait([
        _cachedJson<List<Object?>>(
          key: 'quran_riwayah_${riwayahId}_title',
          ttl: _contentTtl,
          forceRefresh: forceRefresh,
          fetcher: () =>
              remoteDataSource.getRiwayahListRaw('${riwayahId}_title'),
        ),
        _cachedJson<List<Object?>>(
          key: 'quran_translation_${langId}_title',
          ttl: _contentTtl,
          forceRefresh: forceRefresh,
          fetcher: () =>
              remoteDataSource.getTranslationListRaw('${langId}_title'),
        ),
      ]);

      return Success(
        QuranJsonParser.parseSurahSummaries(
          riwayahTitles: results[0],
          translatedTitles: results[1],
        ),
      );
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (e) {
      return FailureResult(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<UnifiedSurah>> getUnifiedSurah({
    required int surahId,
    required String riwayahId,
    required String langId,
    required String tafsirId,
    required String transcriptionLang,
    required String reciterId,
    bool forceRefresh = false,
  }) async {
    try {
      // Arabic text is primary; auxiliary layers degrade gracefully if missing.
      final arabicFuture = _cachedJson<Map<String, Object?>>(
        key: 'surah_arabic_${riwayahId}_$surahId',
        ttl: _contentTtl,
        forceRefresh: forceRefresh,
        fetcher: () => remoteDataSource.getSurahRaw(riwayahId, surahId),
      );

      final translationFuture = _tryOptional(
        () => _cachedJson<Map<String, Object?>>(
          key: 'surah_translation_${langId}_$surahId',
          ttl: _contentTtl,
          forceRefresh: forceRefresh,
          fetcher: () =>
              remoteDataSource.getTranslatedSurahRaw(langId, surahId),
        ),
      );

      final tafsirFuture = _tryOptional(
        () => _cachedJson<Map<String, Object?>>(
          key: 'surah_tafsir_${tafsirId}_$surahId',
          ttl: _contentTtl,
          forceRefresh: forceRefresh,
          fetcher: () => remoteDataSource.getTafsirSurahRaw(tafsirId, surahId),
        ),
      );

      final transcriptionFuture = _tryOptional(
        () => _cachedJson<Map<String, Object?>>(
          key: 'surah_transcription_${riwayahId}_${transcriptionLang}_$surahId',
          ttl: _contentTtl,
          forceRefresh: forceRefresh,
          fetcher: () => remoteDataSource.getTranscriptionSurahRaw(
            riwayahId,
            transcriptionLang,
            surahId,
          ),
        ),
      );

      final timestampsFuture = _tryOptional(
        () => _cachedJson<List<Object?>>(
          key: 'timestamps_${riwayahId}_$reciterId',
          ttl: _contentTtl,
          forceRefresh: forceRefresh,
          fetcher: () =>
              remoteDataSource.getTimestampsRaw(riwayahId, reciterId),
        ),
      );

      final arabicRaw = await arabicFuture;
      final translationRaw = await translationFuture;
      final tafsirRaw = await tafsirFuture;
      final transcriptionRaw = await transcriptionFuture;
      final timestampsRaw = await timestampsFuture;

      final arabic = QuranJsonParser.parseRiwayahSurah(arabicRaw);
      final translation = translationRaw != null
          ? QuranJsonParser.parseVerseTextMap(translationRaw)
          : null;
      final tafsir = tafsirRaw != null
          ? QuranJsonParser.parseVerseTextMap(tafsirRaw)
          : null;
      final transcription = transcriptionRaw != null
          ? QuranJsonParser.parseVerseTextMap(transcriptionRaw)
          : null;

      Map<int, AyahTimestamp> timestampMap = const {};
      if (timestampsRaw != null) {
        final allTs = QuranJsonParser.parseTimestamps(timestampsRaw);
        for (final ts in allTs) {
          if (ts.surahId == surahId) {
            timestampMap = ts.verses;
            break;
          }
        }
      }

      final ayahs = arabic.verses
          .map(
            (v) => UnifiedAyah(
              number: v.id,
              arabic: v.text,
              translation: translation?.versesById[v.id],
              transcription: transcription?.versesById[v.id],
              tafsir: tafsir?.versesById[v.id],
              timestamp: timestampMap[v.id],
            ),
          )
          .toList(growable: false);

      return Success(
        UnifiedSurah(
          id: arabic.id,
          name: (translation?.name?.isNotEmpty ?? false)
              ? translation!.name!
              : arabic.nameArabic,
          nameArabic: arabic.nameArabic,
          revelationType: arabic.type,
          versesCount: arabic.totalVerses,
          ayahs: ayahs,
        ),
      );
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (e) {
      return FailureResult(UnknownFailure(cause: e));
    }
  }

  @override
  Future<
    Result<({int surahId, String title, String arabicName, String firstVerse})>
  >
  getSurahPreview({
    required int surahId,
    required String langId,
    String riwayahId = 'hafs',
  }) async {
    try {
      final arabicRaw = await _cachedJson<Map<String, Object?>>(
        key: 'surah_arabic_${riwayahId}_$surahId',
        ttl: _contentTtl,
        forceRefresh: false,
        fetcher: () => remoteDataSource.getSurahRaw(riwayahId, surahId),
      );
      final translatedRaw = await _tryOptional(
        () => _cachedJson<Map<String, Object?>>(
          key: 'surah_translation_${langId}_$surahId',
          ttl: _contentTtl,
          forceRefresh: false,
          fetcher: () =>
              remoteDataSource.getTranslatedSurahRaw(langId, surahId),
        ),
      );

      final arabic = QuranJsonParser.parseRiwayahSurah(arabicRaw);
      final translated = translatedRaw != null
          ? QuranJsonParser.parseVerseTextMap(translatedRaw)
          : null;

      final title = (translated?.name?.isNotEmpty ?? false)
          ? translated!.name!
          : arabic.nameArabic;
      final firstVerse =
          translated?.versesById[1] ??
          (arabic.verses.isNotEmpty ? arabic.verses.first.text : '');

      return Success((
        surahId: surahId,
        title: title,
        arabicName: arabic.nameArabic,
        firstVerse: firstVerse,
      ));
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (e) {
      return FailureResult(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<List<SurahTimestamps>>> getTimestamps({
    required String riwayahId,
    required String reciterId,
    bool forceRefresh = false,
  }) async {
    try {
      final raw = await _cachedJson<List<Object?>>(
        key: 'timestamps_${riwayahId}_$reciterId',
        ttl: _contentTtl,
        forceRefresh: forceRefresh,
        fetcher: () => remoteDataSource.getTimestampsRaw(riwayahId, reciterId),
      );
      return Success(QuranJsonParser.parseTimestamps(raw));
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (e) {
      return FailureResult(UnknownFailure(cause: e));
    }
  }

  @override
  Future<Result<String>> getAudioUrl({
    required String riwayahId,
    required String reciterId,
    required int surahId,
  }) async {
    // Presigned S3 URLs expire in 15 minutes, so never persist them in long-term cache.
    try {
      final url = await remoteDataSource.getAudioUrl(
        riwayahId,
        reciterId,
        surahId,
      );
      return Success(url);
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (e) {
      return FailureResult(UnknownFailure(cause: e));
    }
  }

  Future<T?> _tryOptional<T>(Future<T> Function() loader) async {
    try {
      return await loader();
    } catch (_) {
      return null;
    }
  }
}
