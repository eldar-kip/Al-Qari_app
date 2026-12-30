import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/features/audio_player/domain/entities/audio_player_state.dart';
import 'package:al_qari_mobile/features/audio_player/domain/repositories/audio_cache_repository.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/providers/audio_player_provider.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:al_qari_mobile/features/quran/domain/repositories/quran_repository.dart';
import 'package:al_qari_mobile/features/quran/presentation/providers/quran_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'fake_audio_engine.dart';

class _MockQuranRepository extends Mock implements QuranRepository {}

class _MockAudioCacheRepository extends Mock implements AudioCacheRepository {}

void main() {
  late FakeAudioEngine engine;
  late _MockQuranRepository quranRepo;
  late _MockAudioCacheRepository audioCacheRepo;
  late ProviderContainer container;

  const sampleTimestamps = <int, AyahTimestamp>{
    1: AyahTimestamp(startSeconds: 0.0, endSeconds: 4.0),
    2: AyahTimestamp(startSeconds: 4.0, endSeconds: 9.0),
  };

  setUp(() {
    engine = FakeAudioEngine();
    quranRepo = _MockQuranRepository();
    audioCacheRepo = _MockAudioCacheRepository();
    when(
      () => audioCacheRepo.getLocalFilePath(
        riwayahId: any(named: 'riwayahId'),
        reciterId: any(named: 'reciterId'),
        surahId: any(named: 'surahId'),
      ),
    ).thenAnswer((_) async => null);

    container = ProviderContainer(
      overrides: [
        audioEngineProvider.overrideWithValue(engine),
        quranRepositoryProvider.overrideWithValue(quranRepo),
        audioCacheRepositoryProvider.overrideWithValue(audioCacheRepo),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await engine.dispose();
  });

  test(
    'playSurah fetches presigned URL, starts playback, and syncs active ayah',
    () async {
      when(
        () => quranRepo.getAudioUrl(
          riwayahId: 'hafs',
          reciterId: 'rec_64k',
          surahId: 1,
        ),
      ).thenAnswer((_) async => const Success('https://s3.example/001.mp3'));

      final notifier = container.read(globalAudioControllerProvider.notifier);
      await notifier.playSurah(
        surahId: 1,
        riwayahId: 'hafs',
        reciterId: 'rec_64k',
        surahName: 'Аль-Фатиха',
        reciterName: 'Reciter',
        timestamps: sampleTimestamps,
      );

      expect(engine.lastUrl, 'https://s3.example/001.mp3');
      expect(container.read(globalAudioControllerProvider).isPlaying, isTrue);

      // Emit position inside ayah 2 -> activeAyahNumber updates automatically.
      engine.emitPosition(const Duration(milliseconds: 5500));
      await Future<void>.delayed(Duration.zero);

      expect(container.read(globalAudioControllerProvider).activeAyahNumber, 2);

      // Step back to previous ayah -> seeks to 0s.
      await notifier.seekToPreviousAyah();
      expect(container.read(globalAudioControllerProvider).activeAyahNumber, 1);
      expect(engine.lastSeekPosition, Duration.zero);
    },
  );

  test('cycleRepeatMode and setSpeed update controller and engine', () async {
    final notifier = container.read(globalAudioControllerProvider.notifier);

    expect(
      container.read(globalAudioControllerProvider).repeatMode,
      AudioRepeatMode.none,
    );
    notifier.cycleRepeatMode();
    expect(
      container.read(globalAudioControllerProvider).repeatMode,
      AudioRepeatMode.ayah,
    );
    notifier.cycleRepeatMode();
    expect(
      container.read(globalAudioControllerProvider).repeatMode,
      AudioRepeatMode.surah,
    );

    await notifier.setSpeed(1.25);
    expect(container.read(globalAudioControllerProvider).speed, 1.25);
    expect(engine.lastSpeed, 1.25);
  });

  test('playSurah surfaces error state when audio URL request fails', () async {
    when(
      () => quranRepo.getAudioUrl(
        riwayahId: 'hafs',
        reciterId: 'rec_64k',
        surahId: 1,
      ),
    ).thenAnswer(
      (_) async =>
          const FailureResult(NotFoundFailure(message: 'Audio not found')),
    );

    await container
        .read(globalAudioControllerProvider.notifier)
        .playSurah(
          surahId: 1,
          riwayahId: 'hafs',
          reciterId: 'rec_64k',
          surahName: 'Аль-Фатиха',
          reciterName: 'Reciter',
          timestamps: sampleTimestamps,
        );

    final state = container.read(globalAudioControllerProvider);
    expect(state.status, AudioStatus.error);
    expect(state.errorMessage, 'Audio not found');
  });

  test(
    'playSurah prefers local downloaded MP3 file without fetching network URL',
    () async {
      when(
        () => audioCacheRepo.getLocalFilePath(
          riwayahId: 'hafs',
          reciterId: 'rec_64k',
          surahId: 1,
        ),
      ).thenAnswer((_) async => '/offline/hafs_rec_64k_001.mp3');

      await container
          .read(globalAudioControllerProvider.notifier)
          .playSurah(
            surahId: 1,
            riwayahId: 'hafs',
            reciterId: 'rec_64k',
            surahName: 'Аль-Фатиха',
            reciterName: 'Reciter',
            timestamps: sampleTimestamps,
          );

      expect(engine.lastFilePath, '/offline/hafs_rec_64k_001.mp3');
      expect(engine.lastUrl, isNull);
      verifyNever(
        () => quranRepo.getAudioUrl(
          riwayahId: any(named: 'riwayahId'),
          reciterId: any(named: 'reciterId'),
          surahId: any(named: 'surahId'),
        ),
      );
    },
  );
}
