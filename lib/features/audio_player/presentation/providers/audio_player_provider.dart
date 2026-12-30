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
    unawaited(_syncFromDisk());
    return const AudioDownloadsState();
  }

  Future<void> _syncFromDisk() async {
    final keys = await ref
        .read(audioCacheRepositoryProvider)
        .listDownloadedKeys();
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
    if (!state.hasTrack) return;

    state = state.copyWith(position: position);
    if (!state.isPlaying || _isSyncSeeking) return;

    final action = resolveAyahSync(
      positionSeconds: position.inMilliseconds / 1000.0,
      currentAyah: state.activeAyahNumber,
      timestamps: state.timestamps,
      allowedAyahs: state.allowedAyahs,
      repeatMode: state.repeatMode,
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
        unawaited(_engine.pause());
        state = state.copyWith(
          status: AudioStatus.paused,
          clearActiveAyah: true,
        );
    }
  }

  void _onDuration(Duration? duration) {
    if (duration == null) return;
    state = state.copyWith(duration: duration);
  }

  void _onPlaybackEvent(EnginePlaybackEvent event) {
    if (!state.hasTrack) return;

    if (event.completed) {
      if (state.repeatMode == AudioRepeatMode.surah) {
        final ordered = state.orderedPlayableAyahs;
        final startSeconds = ordered.isNotEmpty
            ? state.timestamps[ordered.first]?.startSeconds ?? 0.0
            : 0.0;
        state = state.copyWith(
          activeAyahNumber: ordered.isNotEmpty ? ordered.first : null,
          position: Duration(milliseconds: (startSeconds * 1000).round()),
        );
        unawaited(
          _restartFrom(Duration(milliseconds: (startSeconds * 1000).round())),
        );
        return;
      }

      state = state.copyWith(
        status: AudioStatus.paused,
        position: Duration.zero,
        clearActiveAyah: true,
      );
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
        state = state.copyWith(activeAyahNumber: startAyahNumber);
        await _guardedSeek(
          Duration(milliseconds: (ts.startSeconds * 1000).round()),
        );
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

    state = state.copyWith(
      status: AudioStatus.loading,
      surahId: surahId,
      riwayahId: riwayahId,
      reciterId: reciterId,
      surahName: surahName,
      reciterName: reciterName,
      allowedAyahs: allowedAyahs,
      clearAllowedAyahs: allowedAyahs == null,
      activeAyahNumber: startAyahNumber,
      clearActiveAyah: startAyahNumber == null,
      position: Duration.zero,
      clearError: true,
    );

    final repo = ref.read(quranRepositoryProvider);
    final resolvedTimestamps =
        timestamps ??
        await _loadTimestampsForSurah(
          riwayahId: riwayahId,
          reciterId: reciterId,
          surahId: surahId,
        );

    final localPath = await ref
        .read(audioCacheRepositoryProvider)
        .getLocalFilePath(
          riwayahId: riwayahId,
          reciterId: reciterId,
          surahId: surahId,
        );

    Duration? initialPosition;
    int? initialAyah = startAyahNumber;
    if (initialAyah == null &&
        allowedAyahs != null &&
        allowedAyahs.isNotEmpty) {
      initialAyah = allowedAyahs.first;
    }
    if (initialAyah != null) {
      final ts = resolvedTimestamps[initialAyah];
      if (ts != null) {
        initialPosition = Duration(
          milliseconds: (ts.startSeconds * 1000).round(),
        );
      }
    }

    if (localPath != null) {
      state = state.copyWith(
        timestamps: resolvedTimestamps,
        activeAyahNumber: initialAyah,
        clearActiveAyah: initialAyah == null,
      );
      try {
        await _engine.setFilePath(localPath, initialPosition: initialPosition);
        _isLocalFileSource = true;
        _urlLoadedAt = null;
        await _engine.setSpeed(state.speed);
        if (preserveRatio > 0 && state.duration > Duration.zero) {
          final targetMs = (state.duration.inMilliseconds * preserveRatio)
              .round();
          await _guardedSeek(Duration(milliseconds: targetMs));
        }
        state = state.copyWith(status: AudioStatus.playing);
        await _engine.play();
      } catch (e) {
        state = state.copyWith(
          status: AudioStatus.error,
          errorMessage: e.toString(),
        );
      }
      return;
    }

    final urlResult = await repo.getAudioUrl(
      riwayahId: riwayahId,
      reciterId: reciterId,
      surahId: surahId,
    );

    switch (urlResult) {
      case FailureResult(:final failure):
        state = state.copyWith(
          status: AudioStatus.error,
          errorMessage: failure.message,
        );
        return;
      case Success(:final data):
        state = state.copyWith(
          timestamps: resolvedTimestamps,
          activeAyahNumber: initialAyah,
          clearActiveAyah: initialAyah == null,
        );

        try {
          await _engine.setUrl(data, initialPosition: initialPosition);
          _isLocalFileSource = false;
          _urlLoadedAt = DateTime.now();
          await _engine.setSpeed(state.speed);

          if (preserveRatio > 0 && state.duration > Duration.zero) {
            final targetMs = (state.duration.inMilliseconds * preserveRatio)
                .round();
            await _guardedSeek(Duration(milliseconds: targetMs));
          }

          state = state.copyWith(status: AudioStatus.playing);
          await _engine.play();
        } catch (e) {
          state = state.copyWith(
            status: AudioStatus.error,
            errorMessage: e.toString(),
          );
        }
    }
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
    final loadedAt = _urlLoadedAt;
    final needsRefresh =
        !_isLocalFileSource &&
        (loadedAt == null ||
            DateTime.now().difference(loadedAt) >= _presignedRefreshThreshold);

    if (needsRefresh &&
        state.surahId != null &&
        state.riwayahId != null &&
        state.reciterId != null) {
      final resumePos = state.position;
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
    }

    state = state.copyWith(status: AudioStatus.playing);
    await _engine.play();
  }

  Future<void> seek(Duration position) async {
    if (!state.hasTrack) return;
    final clamped = Duration(
      milliseconds: position.inMilliseconds.clamp(
        0,
        state.duration.inMilliseconds > 0
            ? state.duration.inMilliseconds
            : position.inMilliseconds,
      ),
    );
    state = state.copyWith(position: clamped);
    await _guardedSeek(clamped);
  }

  Future<void> seekToNextAyah() async {
    final ordered = state.orderedPlayableAyahs;
    if (ordered.isEmpty) return;

    final current = state.activeAyahNumber;
    final idx = current == null ? -1 : ordered.indexOf(current);
    if (idx + 1 >= ordered.length) return;

    final nextAyah = ordered[idx + 1];
    final ts = state.timestamps[nextAyah];
    if (ts == null) return;

    state = state.copyWith(activeAyahNumber: nextAyah);
    await _guardedSeek(
      Duration(milliseconds: (ts.startSeconds * 1000).round()),
    );
  }

  Future<void> seekToPreviousAyah() async {
    final ordered = state.orderedPlayableAyahs;
    if (ordered.isEmpty) return;

    final current = state.activeAyahNumber;
    final idx = current == null ? 0 : ordered.indexOf(current);
    final prevIdx = idx > 0 ? idx - 1 : 0;
    final prevAyah = ordered[prevIdx];
    final ts = state.timestamps[prevAyah];
    if (ts == null) return;

    state = state.copyWith(activeAyahNumber: prevAyah);
    await _guardedSeek(
      Duration(milliseconds: (ts.startSeconds * 1000).round()),
    );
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
