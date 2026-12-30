import 'dart:io';

import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/features/audio_player/data/file_audio_cache_repository.dart';
import 'package:al_qari_mobile/features/audio_player/domain/repositories/audio_cache_repository.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/providers/audio_player_provider.dart';
import 'package:al_qari_mobile/features/quran/domain/repositories/quran_repository.dart';
import 'package:al_qari_mobile/features/quran/presentation/providers/quran_providers.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockQuranRepository extends Mock implements QuranRepository {}

class _MockAudioCacheRepository extends Mock implements AudioCacheRepository {}

void main() {
  late Directory tempDir;
  late FileAudioCacheRepository cacheRepo;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('alqari_audio_cache_');
    cacheRepo = FileAudioCacheRepository(
      dio: Dio(),
      directoryResolver: () async => tempDir,
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'audioCacheKey normalizes reciter/riwayah and zero-pads surah number',
    () {
      expect(
        audioCacheKey(riwayahId: 'hafs', reciterId: 'sufi_64k', surahId: 1),
        'hafs_sufi_64k_001',
      );
      expect(
        audioCacheKey(riwayahId: 'hafs', reciterId: 'sufi_64k', surahId: 114),
        'hafs_sufi_64k_114',
      );
    },
  );

  test(
    'detects local MP3 files, computes total bytes, deletes, and clears',
    () async {
      final key = audioCacheKey(
        riwayahId: 'hafs',
        reciterId: 'sufi_64k',
        surahId: 1,
      );
      final file = File('${tempDir.path}/$key.mp3');
      await file.writeAsBytes(List<int>.filled(1024, 7));

      expect(
        await cacheRepo.getLocalFilePath(
          riwayahId: 'hafs',
          reciterId: 'sufi_64k',
          surahId: 1,
        ),
        file.path,
      );
      expect(await cacheRepo.listDownloadedKeys(), {key});
      expect(await cacheRepo.getTotalBytes(), 1024);

      await cacheRepo.deleteDownloadedAudio(
        riwayahId: 'hafs',
        reciterId: 'sufi_64k',
        surahId: 1,
      );
      expect(
        await cacheRepo.getLocalFilePath(
          riwayahId: 'hafs',
          reciterId: 'sufi_64k',
          surahId: 1,
        ),
        isNull,
      );
      expect(await cacheRepo.getTotalBytes(), 0);
    },
  );

  test('AudioDownloadsController always clears progress when download throws or fails', () async {
    final quranRepo = _MockQuranRepository();
    final mockCache = _MockAudioCacheRepository();

    when(() => mockCache.listDownloadedKeys())
        .thenAnswer((_) async => const <String>{});
    when(
      () => quranRepo.getAudioUrl(
        riwayahId: 'hafs',
        reciterId: 'sufi_64k',
        surahId: 1,
      ),
    ).thenAnswer(
      (_) async => const Success('https://storage.yandexcloud.net/001.mp3'),
    );
    when(
      () => mockCache.downloadSurahAudio(
        url: any(named: 'url'),
        riwayahId: 'hafs',
        reciterId: 'sufi_64k',
        surahId: 1,
        onProgress: any(named: 'onProgress'),
      ),
    ).thenThrow(StateError('Simulated unexpected error'));

    final container = ProviderContainer(
      overrides: [
        quranRepositoryProvider.overrideWithValue(quranRepo),
        audioCacheRepositoryProvider.overrideWithValue(mockCache),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(audioDownloadsControllerProvider.notifier);
    final result = await notifier.downloadSurah(
      riwayahId: 'hafs',
      reciterId: 'sufi_64k',
      surahId: 1,
    );

    expect(result, isA<FailureResult<String>>());
    final state = container.read(audioDownloadsControllerProvider);
    expect(
      state.downloadProgress(
        riwayahId: 'hafs',
        reciterId: 'sufi_64k',
        surahId: 1,
      ),
      isNull,
    );
  });
}
