import 'dart:async';

import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/features/audio_player/data/file_audio_cache_repository.dart';
import 'package:al_qari_mobile/features/audio_player/data/just_audio_engine.dart';
import 'package:al_qari_mobile/features/audio_player/domain/ayah_sync_engine.dart';
import 'package:al_qari_mobile/features/audio_player/domain/entities/audio_player_state.dart';
import 'package:al_qari_mobile/features/audio_player/domain/repositories/audio_cache_repository.dart';
import 'package:al_qari_mobile/features/audio_player/domain/repositories/audio_engine.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:al_qari_mobile/features/quran/presentation/providers/quran_providers.dart';
import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'audio_player_provider.g.dart';

@Riverpod(keepAlive: true)
AudioEngine audioEngine(Ref ref) {
  final engine = JustAudioEngine();
  ref.onDispose(() => unawaited(engine.dispose()));
  return engine;
}

@Riverpod(keepAlive: true)
AudioCacheRepository audioCacheRepository(Ref ref) {
  // Dedicated clean Dio client for S3 presigned MP3 downloads (no AuthInterceptor,
  // no `Accept: application/json`, and generous receiveTimeout for long surahs).
  final downloadDio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(minutes: 5),
      sendTimeout: const Duration(seconds: 30),
      followRedirects: true,
    ),
  );
  ref.onDispose(downloadDio.close);
  return FileAudioCacheRepository(dio: downloadDio);
}

/// Snapshot of offline audio downloads and in-flight progress ratios.
final class AudioDownloadsState {
  const AudioDownloadsState({
    this.downloadedKeys = const <String>{},
    this.progressByKey = const <String, double>{},
  });

  final Set<String> downloadedKeys;
  final Map<String, double> progressByKey;

  bool isDownloaded({
    required String riwayahId,
    required String reciterId,
    required int surahId,
  }) {
    return downloadedKeys.contains(
      audioCacheKey(
        riwayahId: riwayahId,
        reciterId: reciterId,
        surahId: surahId,
      ),
    );
  }

  double? downloadProgress({
    required String riwayahId,
    required String reciterId,
    required int surahId,
  }) {
    return progressByKey[audioCacheKey(
      riwayahId: riwayahId,
      reciterId: reciterId,
      surahId: surahId,
    )];
  }
}

/// Coordinates offline surah MP3 downloads, deletions, and cache inspection.
@Riverpod(keepAlive: true)
class AudioDownloadsController extends _$AudioDownloadsController {
  @override
  AudioDownloadsState build() {
    unawaited(syncFromDisk());
    return const AudioDownloadsState();
  }

  Future<void> syncFromDisk() async {
    final keys = await ref
        .read(audioCacheRepositoryProvider)
        .listDownloadedKeys();
    if (!ref.mounted) return;
    state = AudioDownloadsState(
      downloadedKeys: keys,
      progressByKey: state.progressByKey,
    );
  }

  Future<Result<String>> downloadSurah({
    required String riwayahId,
    required String reciterId,
    required int surahId,
  }) async {
    final key = audioCacheKey(
      riwayahId: riwayahId,
      reciterId: reciterId,
      surahId: surahId,
    );
    if (state.progressByKey.containsKey(key)) {
      return const FailureResult(
        ValidationFailure(message: 'Download in progress'),
      );
    }

    state = AudioDownloadsState(
      downloadedKeys: state.downloadedKeys,
      progressByKey: {...state.progressByKey, key: 0.0},
    );

    try {
      final urlRes = await ref
          .read(quranRepositoryProvider)
          .getAudioUrl(
            riwayahId: riwayahId,
            reciterId: reciterId,
            surahId: surahId,
          );
      switch (urlRes) {
        case FailureResult(:final failure):
          return FailureResult(failure);
        case Success(:final data):
          final dlRes = await ref
              .read(audioCacheRepositoryProvider)
              .downloadSurahAudio(
                url: data,
                riwayahId: riwayahId,
                reciterId: reciterId,
                surahId: surahId,
                onProgress: (p) {
                  if (!ref.mounted) return;
                  if (!state.progressByKey.containsKey(key)) return;
                  state = AudioDownloadsState(
                    downloadedKeys: state.downloadedKeys,
                    progressByKey: {...state.progressByKey, key: p},
                  );
                },
              );
          if (dlRes is Success<String> && ref.mounted) {
            state = AudioDownloadsState(
              downloadedKeys: {...state.downloadedKeys, key},
              progressByKey: state.progressByKey,
            );
          }
          return dlRes;
      }
    } catch (e) {
      return FailureResult(UnknownFailure(cause: e));
    } finally {
      if (ref.mounted) {
        _clearProgress(key);
      }
    }
  }

  void cancelDownload({
    required String riwayahId,
    required String reciterId,
    required int surahId,
  }) {
    final key = audioCacheKey(
      riwayahId: riwayahId,
      reciterId: reciterId,
      surahId: surahId,
    );
    ref
        .read(audioCacheRepositoryProvider)
        .cancelDownload(
          riwayahId: riwayahId,
          reciterId: reciterId,
          surahId: surahId,
        );
    _clearProgress(key);
  }

  Future<void> deleteSurah({
    required String riwayahId,
    required String reciterId,
    required int surahId,
  }) async {
    await ref
        .read(audioCacheRepositoryProvider)
        .deleteDownloadedAudio(
          riwayahId: riwayahId,
          reciterId: reciterId,
          surahId: surahId,
        );
    final key = audioCacheKey(
      riwayahId: riwayahId,
      reciterId: reciterId,
      surahId: surahId,
    );
    state = AudioDownloadsState(
      downloadedKeys: Set<String>.of(state.downloadedKeys)..remove(key),
      progressByKey: state.progressByKey,
    );
  }

  Future<void> clearAll() async {
    await ref.read(audioCacheRepositoryProvider).clearAll();
    state = const AudioDownloadsState();
  }

  void _clearProgress(String key) {
    final next = Map<String, double>.of(state.progressByKey)..remove(key);
    state = AudioDownloadsState(
      downloadedKeys: state.downloadedKeys,
      progressByKey: next,
    );
  }
}

/// Global Quran audio playback controller with ayah timestamp sync, Hifz repeat,
/// playlist subset stepping, and presigned S3 URL TTL refresh.
@Riverpod(keepAlive: true)
class GlobalAudioController extends _$GlobalAudioController {
  /// Yandex S3 presigned URLs expire at 15 min; refresh proactively after 12 min.
  static const Duration _presignedRefreshThreshold = Duration(minutes: 12);

  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;
  StreamSubscription<EnginePlaybackEvent>? _playbackSub;

  DateTime? _urlLoadedAt;
  bool _isLocalFileSource = false;
  bool _isSyncSeeking = false;
  int _loadGeneration = 0;
  bool _isLoadingSource = false;
  bool _acceptDurationEvents = true;

  AudioEngine get _engine => ref.read(audioEngineProvider);

  @override
  AudioPlayerState build() {
    final engine = ref.watch(audioEngineProvider);

    _positionSub = engine.positionStream.listen(_onPosition);
    _durationSub = engine.durationStream.listen(_onDuration);
    _playbackSub = engine.playbackStream.listen(_onPlaybackEvent);

    ref.onDispose(() {
      unawaited(_positionSub?.cancel());
      unawaited(_durationSub?.cancel());
      unawaited(_playbackSub?.cancel());
    });

    return const AudioPlayerState();
  }

  void _onPosition(Duration position) {
    if (!state.hasTrack || _isLoadingSource) return;

    state = state.copyWith(position: position);
    if (!state.isPlaying || _isSyncSeeking) return;

    final effectiveRepeatMode =
        (state.hasQueue && state.repeatMode == AudioRepeatMode.surah)
        ? AudioRepeatMode.none
        : state.repeatMode;

    final action = resolveAyahSync(
      positionSeconds: position.inMilliseconds / 1000.0,
      currentAyah: state.activeAyahNumber,
      timestamps: state.timestamps,
      allowedAyahs: state.allowedAyahs,
      repeatMode: effectiveRepeatMode,
    );

    switch (action) {
      case AyahSyncNoOp():
        break;
      case AyahSyncActiveChanged(:final ayahNumber):
        state = state.copyWith(activeAyahNumber: ayahNumber);
      case AyahSyncSeekTo(:final seconds, :final targetAyah):
        state = state.copyWith(activeAyahNumber: targetAyah);
        unawaited(
          _guardedSeek(Duration(milliseconds: (seconds * 1000).round())),
        );
      case AyahSyncStop():
        _handleTrackCompleted();
    }
  }

  void _handleTrackCompleted() {
    if (state.hasNextTrack) {
      unawaited(_advanceToQueueIndex(state.queueIndex + 1));
      return;
    }

    if (state.hasQueue) {
      if (state.repeatMode == AudioRepeatMode.surah) {
        unawaited(_advanceToQueueIndex(0));
        return;
      }
      if (state.hasWholePlaylistTimeline) {
        final endPos = state.rangeEndPosition ?? state.duration;
        state = state.copyWith(
          status: AudioStatus.paused,
          position: endPos,
          clearActiveAyah: true,
        );
        unawaited(_engine.pause());
        return;
      }
      final startPos = state.rangeStartPosition;
      state = state.copyWith(
        status: AudioStatus.paused,
        position: startPos ?? Duration.zero,
        clearActiveAyah: true,
      );
      unawaited(_pauseAndResetTo(startPos));
      return;
    }

    if (state.repeatMode == AudioRepeatMode.surah) {
      final ordered = state.orderedPlayableAyahs;
      final startSeconds = ordered.isNotEmpty
          ? (state.timestamps[ordered.first]?.startSeconds ?? 0.0)
          : 0.0;
      final startPos = Duration(milliseconds: (startSeconds * 1000).round());
      state = state.copyWith(
        activeAyahNumber: ordered.isNotEmpty ? ordered.first : null,
        position: startPos,
      );
      unawaited(_restartFrom(startPos));
      return;
    }

    final startPos = state.rangeStartPosition;
    state = state.copyWith(
      status: AudioStatus.paused,
      position: startPos ?? Duration.zero,
      clearActiveAyah: true,
    );
    unawaited(_pauseAndResetTo(startPos));
  }

  Future<void> _pauseAndResetTo(Duration? startPos) async {
    await _engine.pause();
    if (startPos != null) {
      await _guardedSeek(startPos);
    }
  }

  void _onDuration(Duration? duration) {
    if (duration == null || !_acceptDurationEvents) return;
    state = state.copyWith(duration: duration);
    if (duration.inMilliseconds > 0 &&
        state.queueIndex >= 0 &&
        state.queueIndex < state.queue.length &&
        state.queue[state.queueIndex].estimatedDurationSeconds <= 0) {
      final secs = duration.inMilliseconds / 1000.0;
      final existingKnown = state.queue[state.queueIndex].knownDurationSeconds;
      if (existingKnown == null || (existingKnown - secs).abs() > 0.05) {
        final updatedQueue = List<AudioQueueItem>.of(state.queue);
        updatedQueue[state.queueIndex] = updatedQueue[state.queueIndex]
            .copyWith(knownDurationSeconds: secs);
        state = state.copyWith(queue: List.unmodifiable(updatedQueue));
      }
    }
  }

  void _onPlaybackEvent(EnginePlaybackEvent event) {
    if (!state.hasTrack || _isLoadingSource) return;

    if (event.completed) {
      _handleTrackCompleted();
      return;
    }

    if (event.buffering) {
      if (state.status != AudioStatus.loading) {
        state = state.copyWith(status: AudioStatus.loading);
      }
      return;
    }

    final nextStatus = event.playing ? AudioStatus.playing : AudioStatus.paused;
    if (state.status != nextStatus && state.status != AudioStatus.error) {
      state = state.copyWith(status: nextStatus);
    }
  }

  Future<void> _restartFrom(Duration target) async {
    await _guardedSeek(target);
    await _engine.play();
  }

  Future<void> _guardedSeek(Duration target) async {
    _isSyncSeeking = true;
    try {
      await _engine.seek(target);
    } finally {
      _isSyncSeeking = false;
    }
  }

  /// Starts or toggles playback of an entire surah (e.g. from Quran catalog).
  Future<void> playSurah({
    required int surahId,
    required String riwayahId,
    required String reciterId,
    required String surahName,
    required String reciterName,
    Map<int, AyahTimestamp>? timestamps,
    List<int>? allowedAyahs,
    int? startAyahNumber,
  }) async {
    final isSameTrack =
        state.playlistId == null &&
        state.surahId == surahId &&
        state.riwayahId == riwayahId &&
        state.reciterId == reciterId &&
        _sameAyahSubset(state.allowedAyahs, allowedAyahs);

    if (isSameTrack && startAyahNumber == null) {
      await togglePlayPause();
      return;
    }

    if (isSameTrack && startAyahNumber != null) {
      final ts = state.timestamps[startAyahNumber];
      if (state.activeAyahNumber == startAyahNumber) {
        await togglePlayPause();
        return;
      }
      if (ts != null) {
        final target = Duration(milliseconds: (ts.startSeconds * 1000).round());
        state = state.copyWith(
          activeAyahNumber: startAyahNumber,
          position: target,
        );
        await _guardedSeek(target);
        if (!state.isPlaying) {
          await _resumeOrRefresh();
        }
        return;
      }
    }

    // Preserve relative progress when only the reciter changed on the same surah.
    final preserveRatio =
        state.surahId == surahId &&
            state.reciterId != reciterId &&
            startAyahNumber == null
        ? state.progress
        : 0.0;

    await _loadTrackSource(
      surahId: surahId,
      riwayahId: riwayahId,
      reciterId: reciterId,
      surahName: surahName,
      reciterName: reciterName,
      timestamps: timestamps,
      allowedAyahs: allowedAyahs,
      startAyahNumber: startAyahNumber,
      preserveRatio: preserveRatio,
      clearQueue: true,
    );
  }

  /// Starts or toggles playback of a multi-track playlist queue across surahs.
  Future<void> playPlaylistQueue({
    required String playlistId,
    required List<AudioQueueItem> items,
    String? playlistTitle,
    int startIndex = 0,
    int? startAyahNumber,
    PlaylistTimelineScope timelineScope = PlaylistTimelineScope.track,
  }) async {
    if (items.isEmpty) return;
    final safeIndex = startIndex.clamp(0, items.length - 1);
    final item = items[safeIndex];
    final immutableQueue = List<AudioQueueItem>.unmodifiable(items);
    final resolvedTitle = (playlistTitle != null && playlistTitle.isNotEmpty)
        ? playlistTitle
        : (state.playlistId == playlistId ? state.playlistTitle : null);

    final isSameTrackSource =
        state.playlistId == playlistId &&
        state.queueIndex == safeIndex &&
        state.surahId == item.surahId &&
        state.riwayahId == item.riwayahId &&
        state.reciterId == item.reciterId &&
        _sameAyahSubset(state.allowedAyahs, item.allowedAyahs);

    if (isSameTrackSource) {
      if (state.timelineScope != timelineScope) {
        state = state.copyWith(
          timelineScope: timelineScope,
          playlistTitle: resolvedTitle,
          queue: immutableQueue,
        );
        if (timelineScope == PlaylistTimelineScope.wholePlaylist) {
          final hydrated = await _hydrateQueueTimestamps(immutableQueue);
          if (!ref.mounted || state.playlistId != playlistId) return;
          state = state.copyWith(queue: hydrated);
        }
        if (startAyahNumber != null &&
            state.activeAyahNumber != startAyahNumber) {
          final ts = state.timestamps[startAyahNumber];
          if (ts != null) {
            final target = Duration(
              milliseconds: (ts.startSeconds * 1000).round(),
            );
            state = state.copyWith(
              activeAyahNumber: startAyahNumber,
              position: target,
            );
            await _guardedSeek(target);
          }
        } else if (startAyahNumber == null &&
            timelineScope == PlaylistTimelineScope.wholePlaylist) {
          final ordered = state.orderedPlayableAyahs;
          final target = state.rangeStartPosition ?? Duration.zero;
          state = state.copyWith(
            activeAyahNumber: ordered.isNotEmpty
                ? ordered.first
                : state.activeAyahNumber,
            position: target,
          );
          await _guardedSeek(target);
        }
        if (!state.isPlaying) {
          await _resumeOrRefresh();
        }
        return;
      }

      if (resolvedTitle != null && resolvedTitle != state.playlistTitle) {
        state = state.copyWith(playlistTitle: resolvedTitle);
      }

      if (startAyahNumber == null) {
        await togglePlayPause();
        return;
      }

      final ts = state.timestamps[startAyahNumber];
      if (state.activeAyahNumber == startAyahNumber) {
        await togglePlayPause();
        return;
      }
      if (ts != null) {
        final target = Duration(milliseconds: (ts.startSeconds * 1000).round());
        state = state.copyWith(
          activeAyahNumber: startAyahNumber,
          position: target,
        );
        await _guardedSeek(target);
        if (!state.isPlaying) {
          await _resumeOrRefresh();
        }
        return;
      }
    }

    await _loadTrackSource(
      surahId: item.surahId,
      riwayahId: item.riwayahId,
      reciterId: item.reciterId,
      surahName: item.surahName,
      reciterName: item.reciterName,
      timestamps: item.timestamps,
      allowedAyahs: item.allowedAyahs,
      startAyahNumber: startAyahNumber,
      playlistId: playlistId,
      playlistTitle: resolvedTitle,
      queue: immutableQueue,
      queueIndex: safeIndex,
      timelineScope: timelineScope,
    );
  }

  Future<void> _advanceToQueueIndex(
    int index, {
    bool startAtLastAyah = false,
    Duration? startPositionOverride,
    int? startAyahOverride,
    bool autoPlay = true,
  }) async {
    if (index < 0 || index >= state.queue.length) return;
    final item = state.queue[index];
    await _loadTrackSource(
      surahId: item.surahId,
      riwayahId: item.riwayahId,
      reciterId: item.reciterId,
      surahName: item.surahName,
      reciterName: item.reciterName,
      timestamps: item.timestamps,
      allowedAyahs: item.allowedAyahs,
      startAtLastAyah: startAtLastAyah,
      startPositionOverride: startPositionOverride,
      startAyahOverride: startAyahOverride,
      autoPlay: autoPlay,
      playlistId: state.playlistId,
      playlistTitle: state.playlistTitle,
      queue: state.queue,
      queueIndex: index,
      timelineScope: state.timelineScope,
    );
  }

  Future<List<AudioQueueItem>> _hydrateQueueTimestamps(
    List<AudioQueueItem> items,
  ) async {
    final missingPairs = <({String riwayahId, String reciterId})>{};
    for (final item in items) {
      if (item.estimatedDurationSeconds <= 0) {
        missingPairs.add((
          riwayahId: item.riwayahId,
          reciterId: item.reciterId,
        ));
      }
    }
    if (missingPairs.isEmpty) return items;

    final repo = ref.read(quranRepositoryProvider);
    final pairsList = missingPairs.toList(growable: false);
    final results = await Future.wait(
      pairsList.map(
        (pair) => repo.getTimestamps(
          riwayahId: pair.riwayahId,
          reciterId: pair.reciterId,
        ),
      ),
    );

    final lookup = <String, Map<int, AyahTimestamp>>{};
    for (var i = 0; i < pairsList.length; i++) {
      final pair = pairsList[i];
      final res = results[i];
      if (res case Success(:final data)) {
        for (final surahTs in data) {
          lookup['${pair.riwayahId}|${pair.reciterId}|${surahTs.surahId}'] =
              surahTs.verses;
        }
      }
    }

    if (lookup.isEmpty) return items;

    var changed = false;
    final updated = List<AudioQueueItem>.of(items);
    for (var i = 0; i < updated.length; i++) {
      final item = updated[i];
      if (item.estimatedDurationSeconds > 0) continue;
      final fetched =
          lookup['${item.riwayahId}|${item.reciterId}|${item.surahId}'];
      if (fetched != null && fetched.isNotEmpty) {
        updated[i] = item.copyWith(timestamps: fetched);
        changed = true;
      }
    }
    return changed ? List<AudioQueueItem>.unmodifiable(updated) : items;
  }

  Future<void> _loadTrackSource({
    required int surahId,
    required String riwayahId,
    required String reciterId,
    required String surahName,
    required String reciterName,
    Map<int, AyahTimestamp>? timestamps,
    List<int>? allowedAyahs,
    int? startAyahNumber,
    bool startAtLastAyah = false,
    Duration? startPositionOverride,
    int? startAyahOverride,
    bool autoPlay = true,
    double preserveRatio = 0.0,
    String? playlistId,
    String? playlistTitle,
    List<AudioQueueItem>? queue,
    int? queueIndex,
    bool clearQueue = false,
    PlaylistTimelineScope timelineScope = PlaylistTimelineScope.track,
  }) async {
    final gen = ++_loadGeneration;
    _isLoadingSource = true;
    _acceptDurationEvents = false;

    final effectiveScope = clearQueue
        ? PlaylistTimelineScope.track
        : timelineScope;

    state = state.copyWith(
      status: AudioStatus.loading,
      surahId: surahId,
      riwayahId: riwayahId,
      reciterId: reciterId,
      surahName: surahName,
      reciterName: reciterName,
      allowedAyahs: allowedAyahs,
      clearAllowedAyahs: allowedAyahs == null,
      activeAyahNumber: startAyahOverride ?? startAyahNumber,
      clearActiveAyah: (startAyahOverride ?? startAyahNumber) == null,
      timestamps: timestamps ?? const <int, AyahTimestamp>{},
      position: startPositionOverride ?? Duration.zero,
      duration: Duration.zero,
      clearError: true,
      playlistId: playlistId,
      playlistTitle: playlistTitle,
      queue: queue,
      queueIndex: queueIndex,
      clearQueue: clearQueue,
      timelineScope: effectiveScope,
    );

    try {
      try {
        await _engine.pause();
      } catch (_) {
        // Ignore pause errors when switching away from an uninitialized source.
      }
      if (gen != _loadGeneration || !ref.mounted) return;

      var resolvedTimestamps = (timestamps != null && timestamps.isNotEmpty)
          ? timestamps
          : const <int, AyahTimestamp>{};

      if (effectiveScope == PlaylistTimelineScope.wholePlaylist &&
          state.queue.isNotEmpty) {
        final hydrated = await _hydrateQueueTimestamps(state.queue);
        if (gen != _loadGeneration || !ref.mounted) return;
        if (!identical(hydrated, state.queue)) {
          state = state.copyWith(queue: hydrated);
        }
        if (resolvedTimestamps.isEmpty &&
            state.queueIndex >= 0 &&
            state.queueIndex < hydrated.length) {
          final hydratedTs = hydrated[state.queueIndex].timestamps;
          if (hydratedTs != null && hydratedTs.isNotEmpty) {
            resolvedTimestamps = hydratedTs;
          }
        }
      }

      if (resolvedTimestamps.isEmpty) {
        resolvedTimestamps = await _loadTimestampsForSurah(
          riwayahId: riwayahId,
          reciterId: reciterId,
          surahId: surahId,
        );
      }
      if (gen != _loadGeneration || !ref.mounted) return;

      // Cache lazily loaded timestamps back onto the active queue entry.
      if (resolvedTimestamps.isNotEmpty &&
          state.queueIndex >= 0 &&
          state.queueIndex < state.queue.length &&
          (state.queue[state.queueIndex].timestamps == null ||
              state.queue[state.queueIndex].timestamps!.isEmpty)) {
        final updatedQueue = List<AudioQueueItem>.of(state.queue);
        updatedQueue[state.queueIndex] = updatedQueue[state.queueIndex]
            .copyWith(timestamps: resolvedTimestamps);
        state = state.copyWith(queue: List.unmodifiable(updatedQueue));
      }

      Duration? initialPosition;
      int? initialAyah;
      if (startPositionOverride != null) {
        initialPosition = startPositionOverride;
        initialAyah = startAyahOverride ?? startAyahNumber;
      } else {
        initialAyah = startAyahNumber;
        if (initialAyah == null) {
          final ordered = (allowedAyahs != null && allowedAyahs.isNotEmpty)
              ? allowedAyahs
                    .where(resolvedTimestamps.containsKey)
                    .toList(growable: false)
              : (resolvedTimestamps.keys.toList()..sort());
          if (startAtLastAyah && ordered.isNotEmpty) {
            initialAyah = ordered.last;
          } else if (allowedAyahs != null && allowedAyahs.isNotEmpty) {
            initialAyah = ordered.isNotEmpty
                ? ordered.first
                : allowedAyahs.first;
          }
        }
        if (initialAyah != null) {
          final ts = resolvedTimestamps[initialAyah];
          if (ts != null) {
            initialPosition = Duration(
              milliseconds: (ts.startSeconds * 1000).round(),
            );
          }
        }
      }

      final localPath = await ref
          .read(audioCacheRepositoryProvider)
          .getLocalFilePath(
            riwayahId: riwayahId,
            reciterId: reciterId,
            surahId: surahId,
          );
      if (gen != _loadGeneration || !ref.mounted) return;

      if (localPath != null) {
        _acceptDurationEvents = true;
        state = state.copyWith(
          timestamps: resolvedTimestamps,
          activeAyahNumber: initialAyah,
          clearActiveAyah: initialAyah == null,
          position: initialPosition ?? Duration.zero,
        );
        try {
          await _engine.setFilePath(
            localPath,
            initialPosition: initialPosition,
          );
          if (gen != _loadGeneration || !ref.mounted) return;
          _isLocalFileSource = true;
          _urlLoadedAt = null;
          await _engine.setSpeed(state.speed);
          await _applyPreservedRatio(preserveRatio);
          if (gen != _loadGeneration || !ref.mounted) return;
          _isLoadingSource = false;
          if (autoPlay) {
            state = state.copyWith(status: AudioStatus.playing);
            await _engine.play();
          } else {
            state = state.copyWith(status: AudioStatus.paused);
          }
        } catch (e) {
          if (gen != _loadGeneration || !ref.mounted) return;
          state = state.copyWith(
            status: AudioStatus.error,
            errorMessage: e.toString(),
          );
        }
        return;
      }

      final urlResult = await ref
          .read(quranRepositoryProvider)
          .getAudioUrl(
            riwayahId: riwayahId,
            reciterId: reciterId,
            surahId: surahId,
          );
      if (gen != _loadGeneration || !ref.mounted) return;

      switch (urlResult) {
        case FailureResult(:final failure):
          state = state.copyWith(
            status: AudioStatus.error,
            errorMessage: failure.message,
          );
          return;
        case Success(:final data):
          _acceptDurationEvents = true;
          state = state.copyWith(
            timestamps: resolvedTimestamps,
            activeAyahNumber: initialAyah,
            clearActiveAyah: initialAyah == null,
            position: initialPosition ?? Duration.zero,
          );

          try {
            await _engine.setUrl(data, initialPosition: initialPosition);
            if (gen != _loadGeneration || !ref.mounted) return;
            _isLocalFileSource = false;
            _urlLoadedAt = DateTime.now();
            await _engine.setSpeed(state.speed);
            await _applyPreservedRatio(preserveRatio);
            if (gen != _loadGeneration || !ref.mounted) return;
            _isLoadingSource = false;
            if (autoPlay) {
              state = state.copyWith(status: AudioStatus.playing);
              await _engine.play();
            } else {
              state = state.copyWith(status: AudioStatus.paused);
            }
          } catch (e) {
            if (gen != _loadGeneration || !ref.mounted) return;
            state = state.copyWith(
              status: AudioStatus.error,
              errorMessage: e.toString(),
            );
          }
      }
    } finally {
      if (gen == _loadGeneration) {
        _isLoadingSource = false;
        _acceptDurationEvents = true;
      }
    }
  }

  Future<void> _applyPreservedRatio(double preserveRatio) async {
    if (preserveRatio <= 0 || state.effectiveDuration <= Duration.zero) return;
    final target = state.resolveSeekTargetForProgress(preserveRatio);
    state = state.copyWith(
      position: target.position,
      activeAyahNumber: target.targetAyah ?? state.activeAyahNumber,
    );
    await _guardedSeek(target.position);
  }

  /// Convenience helper for playing a single ayah inside [SurahReaderScreen] or playlists.
  Future<void> playAyah({
    required UnifiedSurah surah,
    required int ayahNumber,
    required String riwayahId,
    required String reciterId,
    required String reciterName,
    List<int>? allowedAyahs,
  }) {
    final tsMap = <int, AyahTimestamp>{
      for (final ayah in surah.ayahs)
        if (ayah.timestamp != null) ayah.number: ayah.timestamp!,
    };

    return playSurah(
      surahId: surah.id,
      riwayahId: riwayahId,
      reciterId: reciterId,
      surahName: surah.name,
      reciterName: reciterName,
      timestamps: tsMap.isEmpty ? null : tsMap,
      allowedAyahs: allowedAyahs,
      startAyahNumber: ayahNumber,
    );
  }

  Future<void> togglePlayPause() async {
    if (!state.hasTrack) return;
    if (state.isPlaying) {
      await _engine.pause();
      state = state.copyWith(status: AudioStatus.paused);
    } else {
      await _resumeOrRefresh();
    }
  }

  Future<void> _resumeOrRefresh() async {
    if (state.hasWholePlaylistTimeline &&
        !state.hasNextTrack &&
        state.effectiveDuration > Duration.zero &&
        state.effectivePosition.inMilliseconds >=
            state.effectiveDuration.inMilliseconds - 100) {
      await _advanceToQueueIndex(0);
      return;
    }

    var resumePos = state.position;
    var rewoundToRangeStart = false;
    if (state.hasRestrictedRange) {
      final startPos = state.rangeStartPosition!;
      final endPos = state.rangeEndPosition!;
      final posMs = state.position.inMilliseconds;
      final startMs = startPos.inMilliseconds;
      final endMs = endPos.inMilliseconds;
      if (posMs < startMs - 50 || posMs >= endMs - 50) {
        resumePos = startPos;
        rewoundToRangeStart = true;
        final ordered = state.orderedPlayableAyahs;
        state = state.copyWith(
          position: startPos,
          activeAyahNumber: ordered.isNotEmpty
              ? ordered.first
              : state.activeAyahNumber,
        );
      }
    }

    final loadedAt = _urlLoadedAt;
    final needsRefresh =
        !_isLocalFileSource &&
        (loadedAt == null ||
            DateTime.now().difference(loadedAt) >= _presignedRefreshThreshold);

    if (needsRefresh &&
        state.surahId != null &&
        state.riwayahId != null &&
        state.reciterId != null) {
      state = state.copyWith(status: AudioStatus.loading, clearError: true);
      final urlResult = await ref
          .read(quranRepositoryProvider)
          .getAudioUrl(
            riwayahId: state.riwayahId!,
            reciterId: state.reciterId!,
            surahId: state.surahId!,
          );
      switch (urlResult) {
        case FailureResult(:final failure):
          state = state.copyWith(
            status: AudioStatus.error,
            errorMessage: failure.message,
          );
          return;
        case Success(:final data):
          try {
            await _engine.setUrl(data, initialPosition: resumePos);
            _urlLoadedAt = DateTime.now();
            await _engine.setSpeed(state.speed);
          } catch (e) {
            state = state.copyWith(
              status: AudioStatus.error,
              errorMessage: e.toString(),
            );
            return;
          }
      }
    } else if (rewoundToRangeStart) {
      await _guardedSeek(resumePos);
    }

    state = state.copyWith(status: AudioStatus.playing);
    await _engine.play();
  }

  /// Seeks within the effective playback timeline (whole playlist or active track segment).
  Future<void> seekToProgress(double ratio) async {
    if (!state.hasTrack || state.effectiveDuration <= Duration.zero) return;
    final target = state.resolveSeekTargetForProgress(ratio);
    if (state.hasWholePlaylistTimeline &&
        target.queueIndex != null &&
        target.queueIndex != state.queueIndex) {
      await _advanceToQueueIndex(
        target.queueIndex!,
        startPositionOverride: target.position,
        startAyahOverride: target.targetAyah,
        autoPlay: state.isPlaying,
      );
      return;
    }
    state = state.copyWith(
      position: target.position,
      activeAyahNumber: target.targetAyah ?? state.activeAyahNumber,
    );
    await _guardedSeek(target.position);
  }

  Future<void> seek(Duration position) async {
    if (!state.hasTrack) return;
    final minMs = state.hasRestrictedRange
        ? state.rangeStartPosition!.inMilliseconds
        : 0;
    final maxMs = state.hasRestrictedRange
        ? state.rangeEndPosition!.inMilliseconds
        : (state.duration.inMilliseconds > 0
              ? state.duration.inMilliseconds
              : position.inMilliseconds);
    final upperMs = maxMs >= minMs ? maxMs : minMs;
    final clamped = Duration(
      milliseconds: position.inMilliseconds.clamp(minMs, upperMs),
    );
    final ayahAtPos = state.ayahAtPosition(clamped);
    state = state.copyWith(
      position: clamped,
      activeAyahNumber: ayahAtPos ?? state.activeAyahNumber,
    );
    await _guardedSeek(clamped);
  }

  Future<void> seekToNextAyah() async {
    final ordered = state.orderedPlayableAyahs;
    final current = state.activeAyahNumber;
    final idx = current == null ? -1 : ordered.indexOf(current);

    if (ordered.isNotEmpty && idx + 1 < ordered.length) {
      final nextAyah = ordered[idx + 1];
      final ts = state.timestamps[nextAyah];
      if (ts == null) return;
      final target = Duration(milliseconds: (ts.startSeconds * 1000).round());
      state = state.copyWith(activeAyahNumber: nextAyah, position: target);
      await _guardedSeek(target);
      return;
    }

    if (state.hasNextTrack) {
      await _advanceToQueueIndex(state.queueIndex + 1);
      return;
    }

    if (state.hasQueue && state.repeatMode == AudioRepeatMode.surah) {
      await _advanceToQueueIndex(0);
    }
  }

  Future<void> seekToPreviousAyah() async {
    final ordered = state.orderedPlayableAyahs;
    final current = state.activeAyahNumber;
    final idx = current == null ? 0 : ordered.indexOf(current);

    if (ordered.isNotEmpty && idx > 0) {
      final prevAyah = ordered[idx - 1];
      final ts = state.timestamps[prevAyah];
      if (ts == null) return;
      final target = Duration(milliseconds: (ts.startSeconds * 1000).round());
      state = state.copyWith(activeAyahNumber: prevAyah, position: target);
      await _guardedSeek(target);
      return;
    }

    if (state.hasPreviousTrack) {
      await _advanceToQueueIndex(state.queueIndex - 1, startAtLastAyah: true);
      return;
    }

    if (ordered.isNotEmpty) {
      final firstAyah = ordered.first;
      final ts = state.timestamps[firstAyah];
      if (ts == null) return;
      final target = Duration(milliseconds: (ts.startSeconds * 1000).round());
      state = state.copyWith(activeAyahNumber: firstAyah, position: target);
      await _guardedSeek(target);
    }
  }

  Future<void> setSpeed(double speed) async {
    final clamped = speed.clamp(0.5, 2.0);
    state = state.copyWith(speed: clamped);
    await _engine.setSpeed(clamped);
  }

  void cycleRepeatMode() {
    state = state.copyWith(repeatMode: state.repeatMode.next);
  }

  /// Switches the reciter seamlessly if a surah is currently loaded.
  Future<void> switchReciterIfActive({
    required String riwayahId,
    required String reciterId,
    required String reciterName,
  }) async {
    if (!state.hasTrack || state.surahId == null) return;
    if (state.riwayahId == riwayahId && state.reciterId == reciterId) return;

    await playSurah(
      surahId: state.surahId!,
      riwayahId: riwayahId,
      reciterId: reciterId,
      surahName: state.surahName,
      reciterName: reciterName,
      allowedAyahs: state.allowedAyahs,
    );
  }

  Future<void> stopAndClear() async {
    _loadGeneration++;
    _isLoadingSource = false;
    _acceptDurationEvents = true;
    await _engine.stop();
    _urlLoadedAt = null;
    _isLocalFileSource = false;
    state = AudioPlayerState(speed: state.speed, repeatMode: state.repeatMode);
  }

  Future<Map<int, AyahTimestamp>> _loadTimestampsForSurah({
    required String riwayahId,
    required String reciterId,
    required int surahId,
  }) async {
    final res = await ref
        .read(quranRepositoryProvider)
        .getTimestamps(riwayahId: riwayahId, reciterId: reciterId);
    if (res case Success(:final data)) {
      for (final surahTs in data) {
        if (surahTs.surahId == surahId) {
          return surahTs.verses;
        }
      }
    }
    return const <int, AyahTimestamp>{};
  }

  bool _sameAyahSubset(List<int>? a, List<int>? b) {
    if (a == null && b == null) return true;
    if (a == null || b == null || a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
