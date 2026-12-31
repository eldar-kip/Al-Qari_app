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

  group('restricted playlist range playback', () {
    const rangeTimestamps = <int, AyahTimestamp>{
      1: AyahTimestamp(startSeconds: 0.0, endSeconds: 4.0),
      2: AyahTimestamp(startSeconds: 4.0, endSeconds: 9.0),
      3: AyahTimestamp(startSeconds: 9.0, endSeconds: 15.0),
    };

    test('scopes effectiveDuration and seekToProgress strictly to allowed ayahs [2, 3]', () async {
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
        timestamps: rangeTimestamps,
        allowedAyahs: const [2, 3],
      );
      engine.emitDuration(const Duration(seconds: 60));
      await Future<void>.delayed(Duration.zero);

      var state = container.read(globalAudioControllerProvider);
      expect(state.hasRestrictedRange, isTrue);
      expect(state.effectiveDuration, const Duration(seconds: 11));
      expect(state.effectivePosition, Duration.zero);
      expect(state.progress, 0.0);

      // Seek to 50% of the restricted range -> 5.5s into [4s..15s] => 9500ms (ayah 3).
      await notifier.seekToProgress(0.5);
      state = container.read(globalAudioControllerProvider);
      expect(engine.lastSeekPosition, const Duration(milliseconds: 9500));
      expect(state.activeAyahNumber, 3);
      expect(state.effectivePosition, const Duration(milliseconds: 5500));
      expect(state.progress, closeTo(0.5, 0.0001));

      // Direct seek outside range is clamped to [4s..15s].
      await notifier.seek(const Duration(seconds: 40));
      expect(engine.lastSeekPosition, const Duration(seconds: 15));
    });

    test('resets to range start on AyahSyncStop and replays from start on togglePlayPause', () async {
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
        timestamps: rangeTimestamps,
        allowedAyahs: const [2, 3],
      );
      engine.emitDuration(const Duration(seconds: 60));
      await Future<void>.delayed(Duration.zero);

      // Reach past the end of ayah 3 -> AyahSyncStop triggers pause & reset to 4s.
      engine.emitPosition(const Duration(milliseconds: 15200));
      await Future<void>.delayed(Duration.zero);

      var state = container.read(globalAudioControllerProvider);
      expect(state.isPlaying, isFalse);
      expect(state.position, const Duration(seconds: 4));
      expect(state.effectivePosition, Duration.zero);
      expect(state.progress, 0.0);
      expect(engine.lastSeekPosition, const Duration(seconds: 4));

      // Pressing Play again starts cleanly at the range start.
      await notifier.togglePlayPause();
      state = container.read(globalAudioControllerProvider);
      expect(state.isPlaying, isTrue);
      expect(state.position, const Duration(seconds: 4));
    });

    test('switchReciterIfActive preserves relative progress inside restricted range', () async {
      when(
        () => quranRepo.getAudioUrl(
          riwayahId: 'hafs',
          reciterId: any(named: 'reciterId'),
          surahId: 1,
        ),
      ).thenAnswer((_) async => const Success('https://s3.example/001.mp3'));
      when(() => quranRepo.getTimestamps(riwayahId: 'hafs', reciterId: 'rec_2'))
          .thenAnswer(
            (_) async => const Success([
              SurahTimestamps(surahId: 1, verses: rangeTimestamps),
            ]),
          );

      final notifier = container.read(globalAudioControllerProvider.notifier);
      await notifier.playSurah(
        surahId: 1,
        riwayahId: 'hafs',
        reciterId: 'rec_1',
        surahName: 'Аль-Фатиха',
        reciterName: 'Reciter 1',
        timestamps: rangeTimestamps,
        allowedAyahs: const [2, 3],
      );
      engine.emitDuration(const Duration(seconds: 60));
      await Future<void>.delayed(Duration.zero);

      // Move to 50% of restricted range (9500ms).
      await notifier.seekToProgress(0.5);

      await notifier.switchReciterIfActive(
        riwayahId: 'hafs',
        reciterId: 'rec_2',
        reciterName: 'Reciter 2',
      );

      final state = container.read(globalAudioControllerProvider);
      expect(engine.lastSeekPosition, const Duration(milliseconds: 9500));
      expect(state.activeAyahNumber, 3);
      expect(state.progress, closeTo(0.5, 0.0001));
    });
  });

  group('multi-surah playlist queue playback', () {
    const surah1Timestamps = <int, AyahTimestamp>{
      1: AyahTimestamp(startSeconds: 0.0, endSeconds: 4.0),
      2: AyahTimestamp(startSeconds: 4.0, endSeconds: 9.0),
      3: AyahTimestamp(startSeconds: 9.0, endSeconds: 15.0),
    };
    const surah2Timestamps = <int, AyahTimestamp>{
      1: AyahTimestamp(startSeconds: 0.0, endSeconds: 5.0),
      2: AyahTimestamp(startSeconds: 5.0, endSeconds: 12.0),
      3: AyahTimestamp(startSeconds: 12.0, endSeconds: 20.0),
    };

    const twoTrackQueue = <AudioQueueItem>[
      AudioQueueItem(
        surahId: 1,
        riwayahId: 'hafs',
        reciterId: 'rec_1',
        surahName: 'Аль-Фатиха',
        reciterName: 'Reciter 1',
        allowedAyahs: [2, 3],
        timestamps: surah1Timestamps,
      ),
      AudioQueueItem(
        surahId: 2,
        riwayahId: 'hafs',
        reciterId: 'rec_1',
        surahName: 'Аль-Бакара',
        reciterName: 'Reciter 1',
        allowedAyahs: [1, 2],
        // Intentionally null to test lazy timestamp loading on auto-advance.
      ),
    ];

    void stubOnlineAudioAndTimestamps() {
      when(
        () => quranRepo.getAudioUrl(
          riwayahId: 'hafs',
          reciterId: 'rec_1',
          surahId: 1,
        ),
      ).thenAnswer((_) async => const Success('https://s3.example/001.mp3'));
      when(
        () => quranRepo.getAudioUrl(
          riwayahId: 'hafs',
          reciterId: 'rec_1',
          surahId: 2,
        ),
      ).thenAnswer((_) async => const Success('https://s3.example/002.mp3'));
      when(() => quranRepo.getTimestamps(riwayahId: 'hafs', reciterId: 'rec_1'))
          .thenAnswer(
            (_) async => const Success([
              SurahTimestamps(surahId: 1, verses: surah1Timestamps),
              SurahTimestamps(surahId: 2, verses: surah2Timestamps),
            ]),
          );
    }

    test('auto-advances from Track 0 (Surah 1 [2, 3]) to Track 1 (Surah 2 [1, 2]) on AyahSyncStop', () async {
      stubOnlineAudioAndTimestamps();

      final notifier = container.read(globalAudioControllerProvider.notifier);
      await notifier.playPlaylistQueue(
        playlistId: 'pl-1',
        playlistTitle: 'Test Playlist',
        items: twoTrackQueue,
        startIndex: 0,
        timelineScope: PlaylistTimelineScope.wholePlaylist,
      );
      engine.emitDuration(const Duration(seconds: 60));
      await Future<void>.delayed(Duration.zero);

      var state = container.read(globalAudioControllerProvider);
      expect(state.hasQueue, isTrue);
      expect(state.queueIndex, 0);
      expect(state.surahId, 1);
      expect(state.effectiveDuration, const Duration(seconds: 23));

      // Reach past end of Track 0 (ayah 3 ends at 15s) -> auto-advances to Surah 2!
      engine.emitPosition(const Duration(milliseconds: 15200));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      state = container.read(globalAudioControllerProvider);
      expect(state.queueIndex, 1);
      expect(state.surahId, 2);
      expect(state.surahName, 'Аль-Бакара');
      expect(state.allowedAyahs, const [1, 2]);
      expect(state.effectiveDuration, const Duration(seconds: 23));
      expect(state.activeAyahNumber, 1);
      expect(state.isPlaying, isTrue);
      expect(engine.lastUrl, 'https://s3.example/002.mp3');
      expect(state.queue[1].timestamps, isNotNull);
      verify(
        () => quranRepo.getTimestamps(riwayahId: 'hafs', reciterId: 'rec_1'),
      ).called(1);
    });

    test(
      'auto-advances from full-surah Track 0 to Track 1 on completed event',
      () async {
        stubOnlineAudioAndTimestamps();

        final notifier = container.read(globalAudioControllerProvider.notifier);
        await notifier.playPlaylistQueue(
          playlistId: 'pl-full',
          playlistTitle: 'Full Playlist',
          items: const [
            AudioQueueItem(
              surahId: 1,
              riwayahId: 'hafs',
              reciterId: 'rec_1',
              surahName: 'Аль-Фатиха',
              reciterName: 'Reciter 1',
              timestamps: surah1Timestamps,
            ),
            AudioQueueItem(
              surahId: 2,
              riwayahId: 'hafs',
              reciterId: 'rec_1',
              surahName: 'Аль-Бакара',
              reciterName: 'Reciter 1',
              allowedAyahs: [1, 2],
              timestamps: surah2Timestamps,
            ),
          ],
          timelineScope: PlaylistTimelineScope.wholePlaylist,
        );

        engine.emitPlayback((
          playing: false,
          buffering: false,
          completed: true,
        ));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        final state = container.read(globalAudioControllerProvider);
        expect(state.queueIndex, 1);
        expect(state.surahId, 2);
        expect(state.activeAyahNumber, 1);
        expect(state.isPlaying, isTrue);
        expect(engine.lastUrl, 'https://s3.example/002.mp3');
      },
    );

    test('loops back to Track 0 when repeatMode is surah and stops at end when repeatMode is none', () async {
      stubOnlineAudioAndTimestamps();

      final notifier = container.read(globalAudioControllerProvider.notifier);
      await notifier.playPlaylistQueue(
        playlistId: 'pl-loop',
        playlistTitle: 'Loop Playlist',
        items: const [
          AudioQueueItem(
            surahId: 1,
            riwayahId: 'hafs',
            reciterId: 'rec_1',
            surahName: 'Аль-Фатиха',
            reciterName: 'Reciter 1',
            allowedAyahs: [2, 3],
            timestamps: surah1Timestamps,
          ),
          AudioQueueItem(
            surahId: 2,
            riwayahId: 'hafs',
            reciterId: 'rec_1',
            surahName: 'Аль-Бакара',
            reciterName: 'Reciter 1',
            allowedAyahs: [1, 2],
            timestamps: surah2Timestamps,
          ),
        ],
        timelineScope: PlaylistTimelineScope.wholePlaylist,
      );

      // Enable repeat surah -> playlist loop mode.
      notifier.cycleRepeatMode(); // ayah
      notifier.cycleRepeatMode(); // surah
      expect(
        container.read(globalAudioControllerProvider).repeatMode,
        AudioRepeatMode.surah,
      );

      // Finish Track 0 -> advances to Track 1 instead of looping Track 0!
      engine.emitPosition(const Duration(milliseconds: 15200));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(container.read(globalAudioControllerProvider).queueIndex, 1);
      expect(container.read(globalAudioControllerProvider).surahId, 2);

      // Finish Track 1 -> loops back to Track 0!
      engine.emitPosition(const Duration(milliseconds: 12200));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      var state = container.read(globalAudioControllerProvider);
      expect(state.queueIndex, 0);
      expect(state.surahId, 1);
      expect(state.isPlaying, isTrue);

      // Turn repeat off -> finish Track 0 (advances to 1), finish Track 1 (stops at 100%).
      notifier.cycleRepeatMode(); // none
      engine.emitPosition(const Duration(milliseconds: 15200));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(container.read(globalAudioControllerProvider).queueIndex, 1);

      engine.emitPosition(const Duration(milliseconds: 12200));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      state = container.read(globalAudioControllerProvider);
      expect(state.queueIndex, 1);
      expect(state.isPlaying, isFalse);
      expect(state.progress, 1.0);
    });

    test(
      'seekToNextAyah and seekToPreviousAyah step across different surahs',
      () async {
        stubOnlineAudioAndTimestamps();

        final notifier = container.read(globalAudioControllerProvider.notifier);
        await notifier.playPlaylistQueue(
          playlistId: 'pl-step',
          playlistTitle: 'Step Playlist',
          items: const [
            AudioQueueItem(
              surahId: 1,
              riwayahId: 'hafs',
              reciterId: 'rec_1',
              surahName: 'Аль-Фатиха',
              reciterName: 'Reciter 1',
              allowedAyahs: [2, 3],
              timestamps: surah1Timestamps,
            ),
            AudioQueueItem(
              surahId: 2,
              riwayahId: 'hafs',
              reciterId: 'rec_1',
              surahName: 'Аль-Бакара',
              reciterName: 'Reciter 1',
              allowedAyahs: [1, 2],
              timestamps: surah2Timestamps,
            ),
          ],
          startIndex: 0,
          startAyahNumber: 3,
          timelineScope: PlaylistTimelineScope.wholePlaylist,
        );

        // Next on last ayah of Track 0 -> Track 1 ayah 1.
        await notifier.seekToNextAyah();
        var state = container.read(globalAudioControllerProvider);
        expect(state.queueIndex, 1);
        expect(state.surahId, 2);
        expect(state.activeAyahNumber, 1);

        // Previous on first ayah of Track 1 -> Track 0 last allowed ayah (3).
        await notifier.seekToPreviousAyah();
        state = container.read(globalAudioControllerProvider);
        expect(state.queueIndex, 0);
        expect(state.surahId, 1);
        expect(state.activeAyahNumber, 3);
        expect(state.position, const Duration(seconds: 9));
      },
    );

    test('offline multi-surah playlist advances using local MP3 files without network calls', () async {
      when(
        () => audioCacheRepo.getLocalFilePath(
          riwayahId: 'hafs',
          reciterId: 'rec_1',
          surahId: 1,
        ),
      ).thenAnswer((_) async => '/offline/hafs_rec_1_001.mp3');
      when(
        () => audioCacheRepo.getLocalFilePath(
          riwayahId: 'hafs',
          reciterId: 'rec_1',
          surahId: 2,
        ),
      ).thenAnswer((_) async => '/offline/hafs_rec_1_002.mp3');

      final notifier = container.read(globalAudioControllerProvider.notifier);
      await notifier.playPlaylistQueue(
        playlistId: 'pl-offline',
        playlistTitle: 'Offline Playlist',
        items: const [
          AudioQueueItem(
            surahId: 1,
            riwayahId: 'hafs',
            reciterId: 'rec_1',
            surahName: 'Аль-Фатиха',
            reciterName: 'Reciter 1',
            allowedAyahs: [2, 3],
            timestamps: surah1Timestamps,
          ),
          AudioQueueItem(
            surahId: 2,
            riwayahId: 'hafs',
            reciterId: 'rec_1',
            surahName: 'Аль-Бакара',
            reciterName: 'Reciter 1',
            allowedAyahs: [1, 2],
            timestamps: surah2Timestamps,
          ),
        ],
        timelineScope: PlaylistTimelineScope.wholePlaylist,
      );

      expect(engine.lastFilePath, '/offline/hafs_rec_1_001.mp3');
      engine.emitPosition(const Duration(milliseconds: 15200));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final state = container.read(globalAudioControllerProvider);
      expect(state.queueIndex, 1);
      expect(state.surahId, 2);
      expect(engine.lastFilePath, '/offline/hafs_rec_1_002.mp3');
      expect(engine.lastUrl, isNull);
      verifyNever(
        () => quranRepo.getAudioUrl(
          riwayahId: any(named: 'riwayahId'),
          reciterId: any(named: 'reciterId'),
          surahId: any(named: 'surahId'),
        ),
      );
      verifyNever(
        () => quranRepo.getTimestamps(
          riwayahId: any(named: 'riwayahId'),
          reciterId: any(named: 'reciterId'),
        ),
      );
    });

    test('wholePlaylist mode hydrates missing timestamps, scrubs across surahs, stops at 100%, and replays from Track 0', () async {
      stubOnlineAudioAndTimestamps();

      final notifier = container.read(globalAudioControllerProvider.notifier);
      await notifier.playPlaylistQueue(
        playlistId: 'pl-whole',
        playlistTitle: 'rqwrqwrqq',
        items: twoTrackQueue,
        startIndex: 0,
        timelineScope: PlaylistTimelineScope.wholePlaylist,
      );

      var state = container.read(globalAudioControllerProvider);
      expect(state.hasWholePlaylistTimeline, isTrue);
      expect(state.playlistTitle, 'rqwrqwrqq');
      // Track 0 [2,3] = 11s + Track 1 [1,2] = 12s -> total 23s immediately!
      expect(state.effectiveDuration, const Duration(seconds: 23));
      expect(state.effectivePosition, Duration.zero);
      expect(state.queue[1].timestamps, isNotNull);

      // Scrub to 0.7 of whole playlist (16.1s -> 5.1s into Track 1, ayah 2).
      await notifier.seekToProgress(0.7);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      state = container.read(globalAudioControllerProvider);
      expect(state.queueIndex, 1);
      expect(state.surahId, 2);
      expect(state.playlistTitle, 'rqwrqwrqq');
      expect(state.activeAyahNumber, 2);
      expect(state.isPlaying, isTrue);
      expect(state.effectivePosition.inMilliseconds, closeTo(16100, 10));

      // Finish final track -> pauses cleanly at 100% (23s).
      engine.emitPosition(const Duration(milliseconds: 12200));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      state = container.read(globalAudioControllerProvider);
      expect(state.isPlaying, isFalse);
      expect(state.queueIndex, 1);
      expect(state.effectivePosition, const Duration(seconds: 23));
      expect(state.progress, 1.0);

      // Pressing Play at the end restarts cleanly from Track 0!
      await notifier.togglePlayPause();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      state = container.read(globalAudioControllerProvider);
      expect(state.isPlaying, isTrue);
      expect(state.queueIndex, 0);
      expect(state.surahId, 1);
      expect(state.playlistTitle, 'rqwrqwrqq');
      expect(state.activeAyahNumber, 2);
      expect(state.effectivePosition, Duration.zero);

      // Playing a standalone surah clears playlistTitle and queue.
      await notifier.playSurah(
        surahId: 1,
        riwayahId: 'hafs',
        reciterId: 'rec_1',
        surahName: 'Аль-Фатиха',
        reciterName: 'Reciter 1',
        timestamps: surah1Timestamps,
      );
      state = container.read(globalAudioControllerProvider);
      expect(state.playlistTitle, isNull);
      expect(state.playlistId, isNull);
      expect(state.queue, isEmpty);
    });

    test('switches timelineScope in place between wholePlaylist (23s) and track (11s <-> 12s)', () async {
      stubOnlineAudioAndTimestamps();

      final notifier = container.read(globalAudioControllerProvider.notifier);
      // Start in track mode on Track 0 ayah 2 -> 11s only.
      await notifier.playPlaylistQueue(
        playlistId: 'pl-toggle',
        items: twoTrackQueue,
        startIndex: 0,
        startAyahNumber: 2,
        timelineScope: PlaylistTimelineScope.track,
      );
      var state = container.read(globalAudioControllerProvider);
      expect(state.timelineScope, PlaylistTimelineScope.track);
      expect(state.effectiveDuration, const Duration(seconds: 11));

      // Switch to wholePlaylist on same active track -> hydrates & becomes 23s.
      await notifier.playPlaylistQueue(
        playlistId: 'pl-toggle',
        items: twoTrackQueue,
        startIndex: 0,
        timelineScope: PlaylistTimelineScope.wholePlaylist,
      );
      state = container.read(globalAudioControllerProvider);
      expect(state.timelineScope, PlaylistTimelineScope.wholePlaylist);
      expect(state.effectiveDuration, const Duration(seconds: 23));

      // Switch back to track mode on Track 0 ayah 2 -> 11s again.
      await notifier.playPlaylistQueue(
        playlistId: 'pl-toggle',
        items: twoTrackQueue,
        startIndex: 0,
        startAyahNumber: 2,
        timelineScope: PlaylistTimelineScope.track,
      );
      state = container.read(globalAudioControllerProvider);
      expect(state.timelineScope, PlaylistTimelineScope.track);
      expect(state.effectiveDuration, const Duration(seconds: 11));

      // Finishing Track 0 in track mode stops cleanly & resets to Track 0 start (does NOT advance to Track 1).
      engine.emitPosition(const Duration(milliseconds: 15200));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      state = container.read(globalAudioControllerProvider);
      expect(state.queueIndex, 0);
      expect(state.surahId, 1);
      expect(state.isPlaying, isFalse);
      expect(state.effectiveDuration, const Duration(seconds: 11));
      expect(state.effectivePosition, Duration.zero);
    });

    test('track scope stays strictly within the selected surah ayahs and never advances to other surahs', () async {
      stubOnlineAudioAndTimestamps();

      final notifier = container.read(globalAudioControllerProvider.notifier);
      await notifier.playPlaylistQueue(
        playlistId: 'pl-isolated',
        playlistTitle: 'Isolated Playlist',
        items: twoTrackQueue,
        startIndex: 0,
        startAyahNumber: 2,
        timelineScope: PlaylistTimelineScope.track,
      );

      var state = container.read(globalAudioControllerProvider);
      expect(state.hasQueue, isFalse);
      expect(state.hasNextTrack, isFalse);
      expect(state.hasPreviousTrack, isFalse);
      expect(state.effectiveDuration, const Duration(seconds: 11));

      // Next on the last allowed ayah (3) of Track 0 must stay on Surah 1.
      await notifier.seekToNextAyah(); // 2 -> 3
      await notifier.seekToNextAyah(); // stays on 3
      state = container.read(globalAudioControllerProvider);
      expect(state.queueIndex, 0);
      expect(state.surahId, 1);
      expect(state.activeAyahNumber, 3);

      // Reaching end of Track 0 stops and resets to ayah 2 start (4s), not Surah 2.
      engine.emitPosition(const Duration(milliseconds: 15200));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      state = container.read(globalAudioControllerProvider);
      expect(state.queueIndex, 0);
      expect(state.surahId, 1);
      expect(state.isPlaying, isFalse);
      expect(state.position, const Duration(seconds: 4));
      expect(state.effectivePosition, Duration.zero);

      // With repeatMode = surah in track mode, loops ONLY Surah 1 [2, 3].
      await notifier.togglePlayPause();
      notifier.cycleRepeatMode(); // ayah
      notifier.cycleRepeatMode(); // surah
      engine.emitPosition(const Duration(milliseconds: 15200));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      state = container.read(globalAudioControllerProvider);
      expect(state.queueIndex, 0);
      expect(state.surahId, 1);
      expect(state.activeAyahNumber, 2);
      expect(state.isPlaying, isTrue);

      // Starting Track 1 in track mode: Previous on first allowed ayah stays on Surah 2.
      await notifier.playPlaylistQueue(
        playlistId: 'pl-isolated',
        playlistTitle: 'Isolated Playlist',
        items: twoTrackQueue,
        startIndex: 1,
        startAyahNumber: 1,
        timelineScope: PlaylistTimelineScope.track,
      );
      await notifier.seekToPreviousAyah();
      state = container.read(globalAudioControllerProvider);
      expect(state.queueIndex, 1);
      expect(state.surahId, 2);
      expect(state.activeAyahNumber, 1);
    });
  });
}
