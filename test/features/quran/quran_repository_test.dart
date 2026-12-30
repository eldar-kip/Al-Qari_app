import 'dart:io';

import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/storage/cache_service.dart';
import 'package:al_qari_mobile/features/quran/data/datasources/quran_remote_datasource.dart';
import 'package:al_qari_mobile/features/quran/data/repositories/quran_repository_impl.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockQuranRemoteDataSource extends Mock
    implements QuranRemoteDataSource {}

void main() {
  late Directory tempDir;
  late FileCacheService cache;
  late _MockQuranRemoteDataSource remote;
  late QuranRepositoryImpl repo;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('alqari_quran_repo_');
    cache = FileCacheService(directoryResolver: () async => tempDir);
    remote = _MockQuranRemoteDataSource();
    repo = QuranRepositoryImpl(remoteDataSource: remote, cacheService: cache);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('getMetadata falls back to expired cache when offline', () async {
    await cache.write('quran_metadata', const {
      'translations': ['ru'],
      'tafsirs': ['ru-tafseer-al-saddi'],
    }, ttl: Duration.zero);

    when(() => remote.getMetadataRaw()).thenThrow(
      DioException(
        requestOptions: RequestOptions(path: '/metadata/'),
        type: DioExceptionType.connectionError,
      ),
    );

    final result = await repo.getMetadata();

    expect(result, isA<Success<QuranMetadata>>());
    expect((result as Success<QuranMetadata>).data.translations, ['ru']);
  });

  test(
    'getUnifiedSurah degrades gracefully when auxiliary tafsir/timestamps fail',
    () async {
      when(() => remote.getSurahRaw('hafs', 1)).thenAnswer(
        (_) async => const {
          'id': 1,
          'name': 'الفاتحة',
          'type': 'meccan',
          'total_verses': 1,
          'verses': [
            {'id': 1, 'text': 'بِسْمِ اللَّهِ'},
          ],
        },
      );
      when(() => remote.getTranslatedSurahRaw('ru', 1)).thenAnswer(
        (_) async => const {
          'id': 1,
          'name': 'Аль-Фатиха',
          'verses': [
            {'id': 1, 'text': 'Во имя Аллаха'},
          ],
        },
      );
      when(() => remote.getTafsirSurahRaw('ru-tafseer-al-saddi', 1)).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/quran/tafsir'),
          type: DioExceptionType.badResponse,
        ),
      );
      when(() => remote.getTranscriptionSurahRaw('hafs', 'ru', 1)).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/quran/transcription'),
          type: DioExceptionType.badResponse,
        ),
      );
      when(() => remote.getTimestampsRaw('hafs', 'rec_64k')).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/quran/audio'),
          type: DioExceptionType.badResponse,
        ),
      );

      final result = await repo.getUnifiedSurah(
        surahId: 1,
        riwayahId: 'hafs',
        langId: 'ru',
        tafsirId: 'ru-tafseer-al-saddi',
        transcriptionLang: 'ru',
        reciterId: 'rec_64k',
      );

      expect(result, isA<Success<UnifiedSurah>>());
      final surah = (result as Success<UnifiedSurah>).data;
      expect(surah.name, 'Аль-Фатиха');
      expect(surah.showAudhubillah, isTrue);
      expect(surah.showBismillah, isFalse);
      expect(surah.ayahs.single.arabic, 'بِسْمِ اللَّهِ');
      expect(surah.ayahs.single.translation, 'Во имя Аллаха');
      expect(surah.ayahs.single.tafsir, isNull);
    },
  );
}
