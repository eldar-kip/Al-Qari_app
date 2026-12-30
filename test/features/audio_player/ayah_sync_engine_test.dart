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
  });
}
