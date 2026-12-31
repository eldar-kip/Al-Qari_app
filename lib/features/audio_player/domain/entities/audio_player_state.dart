import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';

typedef _AyahSegment = ({
  int ayahNumber,
  double startSeconds,
  double endSeconds,
  double duration,
});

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

/// Controls whether the progress bar and scrubber span the active track segment
/// or the entire multi-track playlist across all surahs.
enum PlaylistTimelineScope { track, wholePlaylist }

List<_AyahSegment> _buildSegments({
  required Map<int, AyahTimestamp> timestamps,
  List<int>? allowedAyahs,
}) {
  if (timestamps.isEmpty) return const [];
  final ordered = (allowedAyahs != null && allowedAyahs.isNotEmpty)
      ? allowedAyahs.where(timestamps.containsKey).toList(growable: false)
      : (timestamps.keys.toList()..sort());
  final seen = <int>{};
  final segments = <_AyahSegment>[];
  for (final ayah in ordered) {
    if (!seen.add(ayah)) continue;
    final ts = timestamps[ayah];
    if (ts == null || ts.endSeconds <= ts.startSeconds) continue;
    segments.add((
      ayahNumber: ayah,
      startSeconds: ts.startSeconds,
      endSeconds: ts.endSeconds,
      duration: ts.endSeconds - ts.startSeconds,
    ));
  }
  return segments;
}

double _sumSegmentDurations(List<_AyahSegment> segments) {
  var total = 0.0;
  for (final seg in segments) {
    total += seg.duration;
  }
  return total;
}

double _elapsedInSegments(
  List<_AyahSegment> segments,
  double posSec,
  double totalSec,
) {
  var elapsed = 0.0;
  for (final seg in segments) {
    if (posSec >= seg.endSeconds) {
      elapsed += seg.duration;
    } else if (posSec > seg.startSeconds) {
      elapsed += posSec - seg.startSeconds;
      break;
    } else {
      break;
    }
  }
  return elapsed.clamp(0.0, totalSec);
}

({Duration position, int? targetAyah}) _mapOffsetInSegments(
  List<_AyahSegment> segments,
  double targetOffsetSeconds,
) {
  var accumulated = 0.0;
  for (var i = 0; i < segments.length; i++) {
    final seg = segments[i];
    final isLast = i == segments.length - 1;
    if (targetOffsetSeconds < accumulated + seg.duration || isLast) {
      final offset = (targetOffsetSeconds - accumulated).clamp(
        0.0,
        seg.duration,
      );
      final absSeconds = seg.startSeconds + offset;
      return (
        position: Duration(milliseconds: (absSeconds * 1000).round()),
        targetAyah: seg.ayahNumber,
      );
    }
    accumulated += seg.duration;
  }

  final first = segments.first;
  return (
    position: Duration(milliseconds: (first.startSeconds * 1000).round()),
    targetAyah: first.ayahNumber,
  );
}

/// Immutable playback queue item representing one track (surah + ayah subset) in a playlist.
final class AudioQueueItem {
  const AudioQueueItem({
    required this.surahId,
    required this.riwayahId,
    required this.reciterId,
    required this.surahName,
    required this.reciterName,
    this.allowedAyahs,
    this.timestamps,
    this.knownDurationSeconds,
  });

  final int surahId;
  final String riwayahId;
  final String reciterId;
  final String surahName;
  final String reciterName;
  final List<int>? allowedAyahs;
  final Map<int, AyahTimestamp>? timestamps;
  final double? knownDurationSeconds;

  List<_AyahSegment> get _segments {
    final tsMap = timestamps;
    if (tsMap == null || tsMap.isEmpty) return const [];
    return _buildSegments(timestamps: tsMap, allowedAyahs: allowedAyahs);
  }

  double get estimatedDurationSeconds => _sumSegmentDurations(_segments);

  double get resolvedDurationSeconds {
    final est = estimatedDurationSeconds;
    if (est > 0) return est;
    final known = knownDurationSeconds;
    if (known != null && known > 0) return known;
    return 0.0;
  }

  Duration get estimatedDuration =>
      Duration(milliseconds: (estimatedDurationSeconds * 1000).round());

  AudioQueueItem copyWith({
    String? surahName,
    Map<int, AyahTimestamp>? timestamps,
    double? knownDurationSeconds,
  }) {
    return AudioQueueItem(
      surahId: surahId,
      riwayahId: riwayahId,
      reciterId: reciterId,
      surahName: surahName ?? this.surahName,
      reciterName: reciterName,
      allowedAyahs: allowedAyahs,
      timestamps: timestamps ?? this.timestamps,
      knownDurationSeconds: knownDurationSeconds ?? this.knownDurationSeconds,
    );
  }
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
    this.playlistId,
    this.playlistTitle,
    this.queue = const <AudioQueueItem>[],
    this.queueIndex = -1,
    this.timelineScope = PlaylistTimelineScope.track,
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
  final String? playlistId;
  final String? playlistTitle;
  final List<AudioQueueItem> queue;
  final int queueIndex;
  final PlaylistTimelineScope timelineScope;

  bool get hasTrack => surahId != null && reciterId != null;
  bool get isPlaying => status == AudioStatus.playing;
  bool get isLoading => status == AudioStatus.loading;
  bool get isWholePlaylistMode =>
      timelineScope == PlaylistTimelineScope.wholePlaylist;
  bool get hasQueue =>
      isWholePlaylistMode &&
      queue.length > 1 &&
      queueIndex >= 0 &&
      queueIndex < queue.length;
  bool get hasNextTrack =>
      isWholePlaylistMode && queueIndex >= 0 && queueIndex + 1 < queue.length;
  bool get hasPreviousTrack =>
      isWholePlaylistMode && queueIndex > 0 && queueIndex < queue.length;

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

  List<_AyahSegment> get _restrictedSegments {
    if (allowedAyahs == null || allowedAyahs!.isEmpty || timestamps.isEmpty) {
      return const [];
    }
    return _buildSegments(timestamps: timestamps, allowedAyahs: allowedAyahs);
  }

  double get _restrictedTotalSeconds =>
      _sumSegmentDurations(_restrictedSegments);

  double _trackDurationSeconds(int index) {
    final resolved = queue[index].resolvedDurationSeconds;
    if (resolved > 0) return resolved;
    if (index == queueIndex && duration.inMilliseconds > 0) {
      return duration.inMilliseconds / 1000.0;
    }
    return 0.0;
  }

  double get _wholePlaylistTotalSeconds {
    var total = 0.0;
    for (var i = 0; i < queue.length; i++) {
      total += _trackDurationSeconds(i);
    }
    return total;
  }

  /// Whether the progress bar and scrubber span the entire playlist across all tracks.
  bool get hasWholePlaylistTimeline =>
      timelineScope == PlaylistTimelineScope.wholePlaylist &&
      queue.isNotEmpty &&
      queueIndex >= 0 &&
      queueIndex < queue.length &&
      _wholePlaylistTotalSeconds > 0;

  double _currentTrackElapsedSeconds() {
    final posSec = position.inMilliseconds / 1000.0;
    if (hasRestrictedRange) {
      return _elapsedInSegments(
        _restrictedSegments,
        posSec,
        _restrictedTotalSeconds,
      );
    }
    if (queueIndex >= 0 && queueIndex < queue.length) {
      final segments = queue[queueIndex]._segments;
      if (segments.isNotEmpty) {
        return _elapsedInSegments(
          segments,
          posSec,
          queue[queueIndex].estimatedDurationSeconds,
        );
      }
    }
    return posSec;
  }

  /// Whether playback is scoped to a playlist ayah subset with valid timestamps.
  bool get hasRestrictedRange =>
      allowedAyahs != null &&
      allowedAyahs!.isNotEmpty &&
      _restrictedTotalSeconds > 0;

  /// Absolute start position of the restricted playlist range, or `null` for full surah.
  Duration? get rangeStartPosition {
    if (!hasRestrictedRange) return null;
    return Duration(
      milliseconds: (_restrictedSegments.first.startSeconds * 1000).round(),
    );
  }

  /// Absolute end position of the restricted playlist range, or `null` for full surah.
  Duration? get rangeEndPosition {
    if (!hasRestrictedRange) return null;
    return Duration(
      milliseconds: (_restrictedSegments.last.endSeconds * 1000).round(),
    );
  }

  /// Total duration shown by the player (whole playlist or active track segment).
  Duration get effectiveDuration {
    if (hasWholePlaylistTimeline) {
      return Duration(
        milliseconds: (_wholePlaylistTotalSeconds * 1000).round(),
      );
    }
    if (hasRestrictedRange) {
      return Duration(milliseconds: (_restrictedTotalSeconds * 1000).round());
    }
    return duration;
  }

  /// Elapsed position shown by the player (virtual offset within active timeline scope).
  Duration get effectivePosition {
    if (hasWholePlaylistTimeline) {
      var prefix = 0.0;
      for (var i = 0; i < queueIndex; i++) {
        prefix += _trackDurationSeconds(i);
      }
      final currentTrackDur = _trackDurationSeconds(queueIndex);
      final currentElapsed = _currentTrackElapsedSeconds().clamp(
        0.0,
        currentTrackDur,
      );
      final totalElapsed = (prefix + currentElapsed).clamp(
        0.0,
        _wholePlaylistTotalSeconds,
      );
      return Duration(milliseconds: (totalElapsed * 1000).round());
    }
    if (hasRestrictedRange) {
      final elapsed = _elapsedInSegments(
        _restrictedSegments,
        position.inMilliseconds / 1000.0,
        _restrictedTotalSeconds,
      );
      return Duration(milliseconds: (elapsed * 1000).round());
    }
    return position;
  }

  double get progress {
    final totalMs = effectiveDuration.inMilliseconds;
    if (totalMs <= 0) return 0.0;
    return (effectivePosition.inMilliseconds / totalMs).clamp(0.0, 1.0);
  }

  /// Finds the playable ayah whose timestamp interval contains [pos], if any.
  int? ayahAtPosition(Duration pos) {
    final posSec = pos.inMilliseconds / 1000.0;
    for (final ayah in orderedPlayableAyahs) {
      final ts = timestamps[ayah];
      if (ts != null && posSec >= ts.startSeconds && posSec <= ts.endSeconds) {
        return ayah;
      }
    }
    return null;
  }

  /// Maps a normalized scrubber [ratio] (`0.0..1.0`) to an absolute audio position,
  /// target ayah number, and target queue index within the active playback timeline.
  ({Duration position, int? targetAyah, int? queueIndex})
  resolveSeekTargetForProgress(double ratio) {
    final clampedRatio = ratio.clamp(0.0, 1.0);
    if (hasWholePlaylistTimeline) {
      final targetVirtualSeconds = clampedRatio * _wholePlaylistTotalSeconds;
      var lastPositiveIndex = -1;
      for (var i = 0; i < queue.length; i++) {
        if (_trackDurationSeconds(i) > 0) {
          lastPositiveIndex = i;
        }
      }

      var accumulated = 0.0;
      for (var i = 0; i < queue.length; i++) {
        final trackDur = _trackDurationSeconds(i);
        if (trackDur <= 0) continue;
        final isLast = i == lastPositiveIndex;
        if (targetVirtualSeconds < accumulated + trackDur || isLast) {
          final offsetInTrack = (targetVirtualSeconds - accumulated).clamp(
            0.0,
            trackDur,
          );
          final segments = queue[i]._segments;
          if (segments.isNotEmpty) {
            final mapped = _mapOffsetInSegments(segments, offsetInTrack);
            return (
              position: mapped.position,
              targetAyah: mapped.targetAyah,
              queueIndex: i,
            );
          }
          return (
            position: Duration(milliseconds: (offsetInTrack * 1000).round()),
            targetAyah: null,
            queueIndex: i,
          );
        }
        accumulated += trackDur;
      }
    }

    final resolvedQueueIndex = queueIndex >= 0 ? queueIndex : null;
    if (!hasRestrictedRange) {
      if (duration.inMilliseconds <= 0) {
        return (
          position: Duration.zero,
          targetAyah: activeAyahNumber,
          queueIndex: resolvedQueueIndex,
        );
      }
      final targetPos = Duration(
        milliseconds: (duration.inMilliseconds * clampedRatio).round(),
      );
      return (
        position: targetPos,
        targetAyah: ayahAtPosition(targetPos),
        queueIndex: resolvedQueueIndex,
      );
    }

    final mapped = _mapOffsetInSegments(
      _restrictedSegments,
      clampedRatio * _restrictedTotalSeconds,
    );
    return (
      position: mapped.position,
      targetAyah: mapped.targetAyah,
      queueIndex: resolvedQueueIndex,
    );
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
    String? playlistId,
    bool clearPlaylistId = false,
    String? playlistTitle,
    bool clearPlaylistTitle = false,
    List<AudioQueueItem>? queue,
    int? queueIndex,
    bool clearQueue = false,
    PlaylistTimelineScope? timelineScope,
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
      playlistId: (clearQueue || clearPlaylistId)
          ? null
          : (playlistId ?? this.playlistId),
      playlistTitle: (clearQueue || clearPlaylistId || clearPlaylistTitle)
          ? null
          : (playlistTitle ?? this.playlistTitle),
      queue: clearQueue ? const <AudioQueueItem>[] : (queue ?? this.queue),
      queueIndex: clearQueue ? -1 : (queueIndex ?? this.queueIndex),
      timelineScope: clearQueue
          ? PlaylistTimelineScope.track
          : (timelineScope ?? this.timelineScope),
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
