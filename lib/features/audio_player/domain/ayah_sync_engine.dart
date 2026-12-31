import 'package:al_qari_mobile/features/audio_player/domain/entities/audio_player_state.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';

/// Action emitted by [resolveAyahSync] on each audio position tick.
sealed class AyahSyncAction {
  const AyahSyncAction();
}

final class AyahSyncNoOp extends AyahSyncAction {
  const AyahSyncNoOp();
}

final class AyahSyncActiveChanged extends AyahSyncAction {
  const AyahSyncActiveChanged(this.ayahNumber);

  final int ayahNumber;
}

final class AyahSyncSeekTo extends AyahSyncAction {
  const AyahSyncSeekTo({required this.seconds, required this.targetAyah});

  final double seconds;
  final int targetAyah;
}

final class AyahSyncStop extends AyahSyncAction {
  const AyahSyncStop();
}

/// Pure synchronization resolver matching playback position against ayah timestamps,
/// supporting Hifz single-ayah repeat and non-contiguous playlist ayah subsets.
AyahSyncAction resolveAyahSync({
  required double positionSeconds,
  required int? currentAyah,
  required Map<int, AyahTimestamp> timestamps,
  required List<int>? allowedAyahs,
  required AudioRepeatMode repeatMode,
}) {
  if (timestamps.isEmpty) return const AyahSyncNoOp();

  final ordered = (allowedAyahs != null && allowedAyahs.isNotEmpty)
      ? allowedAyahs.where(timestamps.containsKey).toList(growable: false)
      : (timestamps.keys.toList()..sort());

  if (ordered.isEmpty) return const AyahSyncNoOp();

  // 1. Single-ayah repeat (Hifz mode): loop back as soon as current ayah ends.
  if (repeatMode == AudioRepeatMode.ayah && currentAyah != null) {
    final currentTs = timestamps[currentAyah];
    if (currentTs != null && positionSeconds >= currentTs.endSeconds) {
      return AyahSyncSeekTo(
        seconds: currentTs.startSeconds,
        targetAyah: currentAyah,
      );
    }
  }

  // 2. Enforce restricted playlist subset boundaries before advancing across ayahs.
  if (allowedAyahs != null && allowedAyahs.isNotEmpty) {
    final firstAyah = ordered.first;
    final lastAyah = ordered.last;
    final firstTs = timestamps[firstAyah]!;
    final lastTs = timestamps[lastAyah]!;

    if (positionSeconds > lastTs.endSeconds) {
      if (repeatMode == AudioRepeatMode.surah) {
        return AyahSyncSeekTo(
          seconds: firstTs.startSeconds,
          targetAyah: firstAyah,
        );
      }
      return const AyahSyncStop();
    }

    if (positionSeconds < firstTs.startSeconds) {
      return AyahSyncSeekTo(
        seconds: firstTs.startSeconds,
        targetAyah: firstAyah,
      );
    }
  }

  // 3. Check if position falls inside an allowed ayah's interval.
  for (final ayahNumber in ordered) {
    final ts = timestamps[ayahNumber]!;
    if (positionSeconds >= ts.startSeconds &&
        positionSeconds <= ts.endSeconds) {
      if (currentAyah != ayahNumber) {
        return AyahSyncActiveChanged(ayahNumber);
      }
      return const AyahSyncNoOp();
    }
  }

  // 4. Position moved past current ayah's end (gap or non-contiguous playlist subset).
  if (currentAyah != null) {
    final currentTs = timestamps[currentAyah];
    if (currentTs != null && positionSeconds > currentTs.endSeconds) {
      final idx = ordered.indexOf(currentAyah);
      if (idx != -1 && idx + 1 < ordered.length) {
        final nextAyah = ordered[idx + 1];
        final nextTs = timestamps[nextAyah]!;
        // Only actively jump if there is a gap / skipped ayahs.
        if (nextTs.startSeconds > positionSeconds + 0.15) {
          return AyahSyncSeekTo(
            seconds: nextTs.startSeconds,
            targetAyah: nextAyah,
          );
        }
        return AyahSyncActiveChanged(nextAyah);
      }

      // Reached end of allowed subset.
      if (allowedAyahs != null && allowedAyahs.isNotEmpty) {
        if (repeatMode == AudioRepeatMode.surah) {
          final firstAyah = ordered.first;
          return AyahSyncSeekTo(
            seconds: timestamps[firstAyah]!.startSeconds,
            targetAyah: firstAyah,
          );
        }
        return const AyahSyncStop();
      }
    }
  }

  // 5. Jump out of skipped gaps inside restricted subsets even when currentAyah is null.
  if (allowedAyahs != null && allowedAyahs.isNotEmpty) {
    for (final ayahNumber in ordered) {
      final ts = timestamps[ayahNumber]!;
      if (ts.startSeconds > positionSeconds) {
        return AyahSyncSeekTo(seconds: ts.startSeconds, targetAyah: ayahNumber);
      }
    }
  }

  return const AyahSyncNoOp();
}
