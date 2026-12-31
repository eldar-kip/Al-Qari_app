import 'package:al_qari_mobile/features/audio_player/domain/ayah_sync_engine.dart';
import 'package:al_qari_mobile/features/audio_player/domain/entities/audio_player_state.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const timestamps = <int, AyahTimestamp>{
    1: AyahTimestamp(startSeconds: 0.0, endSeconds: 4.0),
    2: AyahTimestamp(startSeconds: 4.0, endSeconds: 9.0),
    3: AyahTimestamp(startSeconds: 9.0, endSeconds: 15.0),
  };

  group('resolveAyahSync', () {
    test(
      'detects active ayah transitions during normal full-surah playback',
      () {
        final action = resolveAyahSync(
          positionSeconds: 5.2,
          currentAyah: 1,
          timestamps: timestamps,
          allowedAyahs: null,
          repeatMode: AudioRepeatMode.none,
        );

        expect(action, isA<AyahSyncActiveChanged>());
        expect((action as AyahSyncActiveChanged).ayahNumber, 2);
      },
    );

    test('loops current ayah in Hifz single-ayah repeat mode', () {
      final action = resolveAyahSync(
        positionSeconds: 9.1,
        currentAyah: 2,
        timestamps: timestamps,
        allowedAyahs: null,
        repeatMode: AudioRepeatMode.ayah,
      );

      expect(action, isA<AyahSyncSeekTo>());
      final seek = action as AyahSyncSeekTo;
      expect(seek.targetAyah, 2);
      expect(seek.seconds, 4.0);
    });

    test(
      'jumps over skipped ayahs when playing non-contiguous playlist subset',
      () {
        final action = resolveAyahSync(
          positionSeconds: 4.2,
          currentAyah: 1,
          timestamps: timestamps,
          allowedAyahs: const [1, 3],
          repeatMode: AudioRepeatMode.none,
        );

        expect(action, isA<AyahSyncSeekTo>());
        final seek = action as AyahSyncSeekTo;
        expect(seek.targetAyah, 3);
        expect(seek.seconds, 9.0);
      },
    );

    test('stops at the end of allowed playlist subset when repeat is off', () {
      final action = resolveAyahSync(
        positionSeconds: 15.2,
        currentAyah: 3,
        timestamps: timestamps,
        allowedAyahs: const [1, 3],
        repeatMode: AudioRepeatMode.none,
      );

      expect(action, isA<AyahSyncStop>());
    });

    test('loops back to first allowed ayah when repeatMode is surah', () {
      final action = resolveAyahSync(
        positionSeconds: 15.2,
        currentAyah: 3,
        timestamps: timestamps,
        allowedAyahs: const [1, 3],
        repeatMode: AudioRepeatMode.surah,
      );

      expect(action, isA<AyahSyncSeekTo>());
      final seek = action as AyahSyncSeekTo;
      expect(seek.targetAyah, 1);
      expect(seek.seconds, 0.0);
    });

    test('keeps restricted subset in bounds when currentAyah is null (before range)', () {
      final action = resolveAyahSync(
        positionSeconds: 1.5,
        currentAyah: null,
        timestamps: timestamps,
        allowedAyahs: const [2, 3],
        repeatMode: AudioRepeatMode.none,
      );

      expect(action, isA<AyahSyncSeekTo>());
      final seek = action as AyahSyncSeekTo;
      expect(seek.targetAyah, 2);
      expect(seek.seconds, 4.0);
    });

    test('jumps over skipped gap when currentAyah is null in non-contiguous subset', () {
      final action = resolveAyahSync(
        positionSeconds: 6.0,
        currentAyah: null,
        timestamps: timestamps,
        allowedAyahs: const [1, 3],
        repeatMode: AudioRepeatMode.none,
      );

      expect(action, isA<AyahSyncSeekTo>());
      final seek = action as AyahSyncSeekTo;
      expect(seek.targetAyah, 3);
      expect(seek.seconds, 9.0);
    });

    test(
      'stops past end when position jumps directly from earlier allowed ayah',
      () {
        final action = resolveAyahSync(
          positionSeconds: 15.2,
          currentAyah: 2,
          timestamps: timestamps,
          allowedAyahs: const [2, 3],
          repeatMode: AudioRepeatMode.none,
        );

        expect(action, isA<AyahSyncStop>());
      },
    );

    test('stops past end when currentAyah is null and repeatMode is none', () {
      final action = resolveAyahSync(
        positionSeconds: 16.0,
        currentAyah: null,
        timestamps: timestamps,
        allowedAyahs: const [2, 3],
        repeatMode: AudioRepeatMode.none,
      );

      expect(action, isA<AyahSyncStop>());
    });

    test('loops to first allowed ayah past end when currentAyah is null and repeatMode is surah', () {
      final action = resolveAyahSync(
        positionSeconds: 16.0,
        currentAyah: null,
        timestamps: timestamps,
        allowedAyahs: const [2, 3],
        repeatMode: AudioRepeatMode.surah,
      );

      expect(action, isA<AyahSyncSeekTo>());
      final seek = action as AyahSyncSeekTo;
      expect(seek.targetAyah, 2);
      expect(seek.seconds, 4.0);
    });
  });

  group('AudioPlayerState restricted playlist timeline', () {
    test('uses raw position and duration for full-surah playback', () {
      const state = AudioPlayerState(
        timestamps: timestamps,
        position: Duration(seconds: 15),
        duration: Duration(seconds: 60),
      );

      expect(state.hasRestrictedRange, isFalse);
      expect(state.rangeStartPosition, isNull);
      expect(state.rangeEndPosition, isNull);
      expect(state.effectiveDuration, const Duration(seconds: 60));
      expect(state.effectivePosition, const Duration(seconds: 15));
      expect(state.progress, closeTo(0.25, 0.0001));

      final seekTarget = state.resolveSeekTargetForProgress(0.5);
      expect(seekTarget.position, const Duration(seconds: 30));
    });

    test('maps contiguous playlist range [2, 3] accurately', () {
      // Ayah 2: 4..9 (5s), Ayah 3: 9..15 (6s) -> total 11s
      const base = AudioPlayerState(
        allowedAyahs: [2, 3],
        timestamps: timestamps,
        duration: Duration(seconds: 60),
      );

      expect(base.hasRestrictedRange, isTrue);
      expect(base.rangeStartPosition, const Duration(seconds: 4));
      expect(base.rangeEndPosition, const Duration(seconds: 15));
      expect(base.effectiveDuration, const Duration(seconds: 11));

      // Before range -> clamped to 0
      final before = base.copyWith(position: const Duration(seconds: 2));
      expect(before.effectivePosition, Duration.zero);
      expect(before.progress, 0.0);

      // Range start -> 0s
      final start = base.copyWith(position: const Duration(seconds: 4));
      expect(start.effectivePosition, Duration.zero);
      expect(start.progress, 0.0);

      // Midpoint -> 5.5s elapsed (raw 9.5s)
      final mid = base.copyWith(position: const Duration(milliseconds: 9500));
      expect(mid.effectivePosition, const Duration(milliseconds: 5500));
      expect(mid.progress, closeTo(0.5, 0.0001));

      // Range end -> 11s
      final end = base.copyWith(position: const Duration(seconds: 15));
      expect(end.effectivePosition, const Duration(seconds: 11));
      expect(end.progress, 1.0);

      // Past end -> clamped to 11s
      final past = base.copyWith(position: const Duration(seconds: 40));
      expect(past.effectivePosition, const Duration(seconds: 11));
      expect(past.progress, 1.0);

      // Scrub mapping
      final s0 = base.resolveSeekTargetForProgress(0.0);
      expect(s0.position, const Duration(seconds: 4));
      expect(s0.targetAyah, 2);

      final sMid = base.resolveSeekTargetForProgress(0.5);
      expect(sMid.position, const Duration(milliseconds: 9500));
      expect(sMid.targetAyah, 3);

      final s1 = base.resolveSeekTargetForProgress(1.0);
      expect(s1.position, const Duration(seconds: 15));
      expect(s1.targetAyah, 3);
    });

    test('maps non-contiguous playlist subset [1, 3] skipping ayah 2', () {
      // Ayah 1: 0..4 (4s), Ayah 3: 9..15 (6s) -> total 10s
      const base = AudioPlayerState(
        allowedAyahs: [1, 3],
        timestamps: timestamps,
        duration: Duration(seconds: 60),
      );

      expect(base.hasRestrictedRange, isTrue);
      expect(base.effectiveDuration, const Duration(seconds: 10));

      // Inside skipped ayah 2 (e.g. 6s) -> holds steady at 4s (end of ayah 1)
      final inGap = base.copyWith(position: const Duration(seconds: 6));
      expect(inGap.effectivePosition, const Duration(seconds: 4));
      expect(inGap.progress, closeTo(0.4, 0.0001));

      // Scrubbing to 0.5 (5s virtual) -> 1s into ayah 3 (raw 10s)
      final sMid = base.resolveSeekTargetForProgress(0.5);
      expect(sMid.position, const Duration(seconds: 10));
      expect(sMid.targetAyah, 3);
    });

    test('falls back to full duration when timestamps are missing', () {
      const state = AudioPlayerState(
        allowedAyahs: [2, 3],
        timestamps: <int, AyahTimestamp>{},
        position: Duration(seconds: 15),
        duration: Duration(seconds: 60),
      );

      expect(state.hasRestrictedRange, isFalse);
      expect(state.effectiveDuration, const Duration(seconds: 60));
      expect(state.effectivePosition, const Duration(seconds: 15));
      expect(state.progress, closeTo(0.25, 0.0001));
    });
  });

  group('AudioPlayerState wholePlaylist timeline', () {
    const s2Timestamps = <int, AyahTimestamp>{
      1: AyahTimestamp(startSeconds: 0.0, endSeconds: 5.0),
      2: AyahTimestamp(startSeconds: 5.0, endSeconds: 12.0),
      3: AyahTimestamp(startSeconds: 12.0, endSeconds: 20.0),
    };
    const s3Timestamps = <int, AyahTimestamp>{
      1: AyahTimestamp(startSeconds: 0.0, endSeconds: 6.0),
      2: AyahTimestamp(startSeconds: 6.0, endSeconds: 14.0),
    };

    // Track 0: surah 1 [2, 3] = 5 + 6 = 11s
    // Track 1: surah 2 [1, 2] = 5 + 7 = 12s
    // Track 2: surah 3 full   = 6 + 8 = 14s
    // Total whole playlist    = 37s
    const queue = <AudioQueueItem>[
      AudioQueueItem(
        surahId: 1,
        riwayahId: 'hafs',
        reciterId: 'rec_1',
        surahName: 'Аль-Фатиха',
        reciterName: 'Reciter 1',
        allowedAyahs: [2, 3],
        timestamps: timestamps,
      ),
      AudioQueueItem(
        surahId: 2,
        riwayahId: 'hafs',
        reciterId: 'rec_1',
        surahName: 'Аль-Бакара',
        reciterName: 'Reciter 1',
        allowedAyahs: [1, 2],
        timestamps: s2Timestamps,
      ),
      AudioQueueItem(
        surahId: 3,
        riwayahId: 'hafs',
        reciterId: 'rec_1',
        surahName: 'Аль Имран',
        reciterName: 'Reciter 1',
        timestamps: s3Timestamps,
      ),
    ];

    test('computes combined duration, position, and cross-track seek targets', () {
      const track0 = AudioPlayerState(
        surahId: 1,
        reciterId: 'rec_1',
        allowedAyahs: [2, 3],
        timestamps: timestamps,
        position: Duration(milliseconds: 9500), // 5.5s into track 0
        duration: Duration(seconds: 60),
        playlistId: 'pl',
        queue: queue,
        queueIndex: 0,
        timelineScope: PlaylistTimelineScope.wholePlaylist,
      );

      expect(track0.hasWholePlaylistTimeline, isTrue);
      expect(track0.effectiveDuration, const Duration(seconds: 37));
      expect(track0.effectivePosition, const Duration(milliseconds: 5500));
      expect(track0.progress, closeTo(5.5 / 37.0, 0.0001));

      // On Track 1 at 5s -> 11 + 5 = 16s
      final track1 = track0.copyWith(
        surahId: 2,
        allowedAyahs: const [1, 2],
        timestamps: s2Timestamps,
        position: const Duration(seconds: 5),
        queueIndex: 1,
      );
      expect(track1.effectivePosition, const Duration(seconds: 16));
      expect(track1.progress, closeTo(16.0 / 37.0, 0.0001));

      // On Track 2 (full surah) at 6s -> 11 + 12 + 6 = 29s
      final track2 = track0.copyWith(
        surahId: 3,
        clearAllowedAyahs: true,
        timestamps: s3Timestamps,
        position: const Duration(seconds: 6),
        queueIndex: 2,
      );
      expect(track2.effectivePosition, const Duration(seconds: 29));
      expect(track2.progress, closeTo(29.0 / 37.0, 0.0001));

      // Seek into Track 0 (5.5s / 37s) -> surah 1 ayah 3 at 9.5s
      final seek0 = track0.resolveSeekTargetForProgress(5.5 / 37.0);
      expect(seek0.queueIndex, 0);
      expect(seek0.targetAyah, 3);
      expect(seek0.position, const Duration(milliseconds: 9500));

      // Seek into Track 1 (18s / 37s = 7s into track 1) -> surah 2 ayah 2 at 7s
      final seek1 = track0.resolveSeekTargetForProgress(18.0 / 37.0);
      expect(seek1.queueIndex, 1);
      expect(seek1.targetAyah, 2);
      expect(seek1.position, const Duration(seconds: 7));

      // Seek into Track 2 (30s / 37s = 7s into track 2) -> surah 3 ayah 2 at 7s
      final seek2 = track0.resolveSeekTargetForProgress(30.0 / 37.0);
      expect(seek2.queueIndex, 2);
      expect(seek2.targetAyah, 2);
      expect(seek2.position, const Duration(seconds: 7));
    });

    test('contrasts with track scope which shows only active track segment duration', () {
      const track1Scoped = AudioPlayerState(
        surahId: 2,
        reciterId: 'rec_1',
        allowedAyahs: [1, 2],
        timestamps: s2Timestamps,
        position: Duration(seconds: 5),
        duration: Duration(seconds: 60),
        playlistId: 'pl',
        queue: queue,
        queueIndex: 1,
        timelineScope: PlaylistTimelineScope.track,
      );

      expect(track1Scoped.hasWholePlaylistTimeline, isFalse);
      expect(track1Scoped.effectiveDuration, const Duration(seconds: 12));
      expect(track1Scoped.effectivePosition, const Duration(seconds: 5));
      expect(track1Scoped.progress, closeTo(5.0 / 12.0, 0.0001));
    });
  });
}
