import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';

/// Lifecycle states for the global Quran audio player.
enum AudioStatus { idle, loading, playing, paused, error }

/// Loop modes supporting both continuous recitation and Hifz ayah memorization.
enum AudioRepeatMode {
  none,
  ayah,
  surah;

  AudioRepeatMode get next => switch (this) {
    AudioRepeatMode.none => AudioRepeatMode.ayah,
    AudioRepeatMode.ayah => AudioRepeatMode.surah,
    AudioRepeatMode.surah => AudioRepeatMode.none,
  };
}

/// Immutable state snapshot exposed by [GlobalAudioController].
final class AudioPlayerState {
  const AudioPlayerState({
    this.status = AudioStatus.idle,
    this.surahId,
    this.riwayahId,
    this.reciterId,
    this.surahName = '',
    this.reciterName = '',
    this.activeAyahNumber,
    this.allowedAyahs,
    this.timestamps = const <int, AyahTimestamp>{},
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.speed = 1.0,
    this.repeatMode = AudioRepeatMode.none,
    this.errorMessage,
  });

  final AudioStatus status;
  final int? surahId;
  final String? riwayahId;
  final String? reciterId;
  final String surahName;
  final String reciterName;
  final int? activeAyahNumber;

  /// Optional ordered subset of ayahs when playing a playlist track.
  final List<int>? allowedAyahs;

  /// Verse start/end timestamps (seconds) keyed by ayah number.
  final Map<int, AyahTimestamp> timestamps;

  final Duration position;
  final Duration duration;
  final double speed;
  final AudioRepeatMode repeatMode;
  final String? errorMessage;

  bool get hasTrack => surahId != null && reciterId != null;
  bool get isPlaying => status == AudioStatus.playing;
  bool get isLoading => status == AudioStatus.loading;

  double get progress {
    final totalMs = duration.inMilliseconds;
    if (totalMs <= 0) return 0.0;
    return (position.inMilliseconds / totalMs).clamp(0.0, 1.0);
  }

  /// Ordered list of playable ayah numbers that have timestamps.
  List<int> get orderedPlayableAyahs {
    if (timestamps.isEmpty) return const [];
    if (allowedAyahs != null && allowedAyahs!.isNotEmpty) {
      return allowedAyahs!
          .where(timestamps.containsKey)
          .toList(growable: false);
    }
    final keys = timestamps.keys.toList()..sort();
    return keys;
  }

  AudioPlayerState copyWith({
    AudioStatus? status,
    int? surahId,
    bool clearSurahId = false,
    String? riwayahId,
    bool clearRiwayahId = false,
    String? reciterId,
    bool clearReciterId = false,
    String? surahName,
    String? reciterName,
    int? activeAyahNumber,
    bool clearActiveAyah = false,
    List<int>? allowedAyahs,
    bool clearAllowedAyahs = false,
    Map<int, AyahTimestamp>? timestamps,
    Duration? position,
    Duration? duration,
    double? speed,
    AudioRepeatMode? repeatMode,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AudioPlayerState(
      status: status ?? this.status,
      surahId: clearSurahId ? null : (surahId ?? this.surahId),
      riwayahId: clearRiwayahId ? null : (riwayahId ?? this.riwayahId),
      reciterId: clearReciterId ? null : (reciterId ?? this.reciterId),
      surahName: surahName ?? this.surahName,
      reciterName: reciterName ?? this.reciterName,
      activeAyahNumber: clearActiveAyah
          ? null
          : (activeAyahNumber ?? this.activeAyahNumber),
      allowedAyahs: clearAllowedAyahs
          ? null
          : (allowedAyahs ?? this.allowedAyahs),
      timestamps: timestamps ?? this.timestamps,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      speed: speed ?? this.speed,
      repeatMode: repeatMode ?? this.repeatMode,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Formats a [Duration] into compact `m:ss` (or `h:mm:ss` when >= 1 hour).
String formatPlaybackTime(Duration duration) {
  final totalSeconds = duration.inSeconds.clamp(0, 86400);
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;
  final s = seconds.toString().padLeft(2, '0');
  if (hours > 0) {
    final m = minutes.toString().padLeft(2, '0');
    return '$hours:$m:$s';
  }
  return '$minutes:$s';
}
