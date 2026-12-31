import 'dart:async';

import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/features/audio_player/domain/repositories/audio_cache_repository.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/providers/audio_player_provider.dart';
import 'package:al_qari_mobile/features/downloads/data/file_offline_downloads_repository.dart';
import 'package:al_qari_mobile/features/downloads/domain/entities/offline_downloads.dart';
import 'package:al_qari_mobile/features/downloads/domain/repositories/offline_downloads_repository.dart';
import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';
import 'package:al_qari_mobile/features/playlists/presentation/providers/playlist_providers.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:al_qari_mobile/features/quran/presentation/providers/quran_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'offline_downloads_provider.g.dart';

@Riverpod(keepAlive: true)
OfflineDownloadsRepository offlineDownloadsRepository(Ref ref) {
  return FileOfflineDownloadsRepository();
}

/// Snapshot of all private offline surah packs, playlist packs, audio keys, and progress.
final class OfflineDownloadsState {
  const OfflineDownloadsState({
    this.surahsByPackId = const <String, DownloadedSurahPack>{},
    this.playlistsById = const <String, DownloadedPlaylistPack>{},
    this.availableAudioKeys = const <String>{},
    this.surahProgressByPackId = const <String, double>{},
    this.playlistProgressById = const <String, double>{},
  });

  final Map<String, DownloadedSurahPack> surahsByPackId;
  final Map<String, DownloadedPlaylistPack> playlistsById;
  final Set<String> availableAudioKeys;
  final Map<String, double> surahProgressByPackId;
  final Map<String, double> playlistProgressById;

  List<DownloadedSurahPack> get sortedSurahs {
    final list = surahsByPackId.values
        .where((p) => availableAudioKeys.contains(p.audioKey))
        .toList();
    list.sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));
    return list;
  }

  List<DownloadedPlaylistPack> get sortedPlaylists {
    final list = playlistsById.values.toList();
    list.sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));
    return list;
  }

  /// A surah is considered downloaded ONLY when BOTH its text/tafsir pack AND its MP3 exist.
  bool isSurahDownloaded({
    required int surahId,
    required String riwayahId,
    required String languageId,
    required String tafsirId,
    required String reciterId,
  }) {
    final packId = surahOfflinePackId(
      surahId: surahId,
      riwayahId: riwayahId,
      languageId: languageId,
      tafsirId: tafsirId,
      reciterId: reciterId,
    );
    if (!surahsByPackId.containsKey(packId)) return false;
    final key = audioCacheKey(
      riwayahId: riwayahId,
      reciterId: reciterId,
      surahId: surahId,
    );
    return availableAudioKeys.contains(key);
  }

  /// A playlist is considered downloaded ONLY when its snapshot AND every track MP3 exist.
  bool isPlaylistDownloaded(String playlistId) {
    final pack = playlistsById[playlistId];
    if (pack == null || pack.tracks.isEmpty) return false;
    return pack.tracks.every((t) => availableAudioKeys.contains(t.audioKey));
  }

  double? surahProgress({
    required int surahId,
    required String riwayahId,
    required String languageId,
    required String tafsirId,
    required String reciterId,
  }) {
    return surahProgressByPackId[surahOfflinePackId(
      surahId: surahId,
      riwayahId: riwayahId,
      languageId: languageId,
      tafsirId: tafsirId,
      reciterId: reciterId,
    )];
  }

  double? playlistProgress(String playlistId) =>
      playlistProgressById[playlistId];

  OfflineDownloadsState copyWith({
    Map<String, DownloadedSurahPack>? surahsByPackId,
    Map<String, DownloadedPlaylistPack>? playlistsById,
    Set<String>? availableAudioKeys,
    Map<String, double>? surahProgressByPackId,
    Map<String, double>? playlistProgressById,
  }) {
    return OfflineDownloadsState(
      surahsByPackId: surahsByPackId ?? this.surahsByPackId,
      playlistsById: playlistsById ?? this.playlistsById,
      availableAudioKeys: availableAudioKeys ?? this.availableAudioKeys,
      surahProgressByPackId:
          surahProgressByPackId ?? this.surahProgressByPackId,
      playlistProgressById: playlistProgressById ?? this.playlistProgressById,
    );
  }
}

/// Coordinates atomic offline downloads (text + tafsir + reciter audio) for surahs and playlists.
@Riverpod(keepAlive: true)
class OfflineDownloadsController extends _$OfflineDownloadsController {
  final Set<String> _cancelledPlaylistIds = <String>{};
  final Map<String, ({String riwayahId, String reciterId, int surahId})>
  _activePlaylistAudioById =
      <String, ({String riwayahId, String reciterId, int surahId})>{};

  @override
  OfflineDownloadsState build() {
    unawaited(syncFromDisk());
    return const OfflineDownloadsState();
  }

  Future<void> syncFromDisk() async {
    final repo = ref.read(offlineDownloadsRepositoryProvider);
    final audioRepo = ref.read(audioCacheRepositoryProvider);
    final results = await Future.wait([
      repo.listDownloadedSurahs(),
      repo.listDownloadedPlaylists(),
      audioRepo.listDownloadedKeys(),
    ]);
    if (!ref.mounted) return;

    final surahs = results[0] as List<DownloadedSurahPack>;
    final playlists = results[1] as List<DownloadedPlaylistPack>;
    final audioKeys = results[2] as Set<String>;

    state = state.copyWith(
      surahsByPackId: <String, DownloadedSurahPack>{
        for (final s in surahs) s.packId: s,
      },
      playlistsById: <String, DownloadedPlaylistPack>{
        for (final p in playlists) p.playlist.id: p,
      },
      availableAudioKeys: audioKeys,
    );
  }

  Future<Result<DownloadedSurahPack>> downloadSurah({
    required int surahId,
    required String riwayahId,
    required String languageId,
    required String tafsirId,
    required String reciterId,
    required String transcriptionLang,
  }) async {
    final packId = surahOfflinePackId(
      surahId: surahId,
      riwayahId: riwayahId,
      languageId: languageId,
      tafsirId: tafsirId,
      reciterId: reciterId,
    );
    if (state.surahProgressByPackId.containsKey(packId)) {
      return const FailureResult(
        ValidationFailure(message: 'Download in progress'),
      );
    }

    _setSurahProgress(packId, 0.02);

    try {
      // Step 1: Fetch full surah text, translation, transcription, selected tafsir, and timestamps.
      final surahRes = await ref
          .read(quranRepositoryProvider)
          .getUnifiedSurah(
            surahId: surahId,
            riwayahId: riwayahId,
            langId: languageId,
            tafsirId: tafsirId,
            transcriptionLang: transcriptionLang,
            reciterId: reciterId,
          );
      if (surahRes case FailureResult(:final failure)) {
        return FailureResult(failure);
      }
      final surah = (surahRes as Success<UnifiedSurah>).data;
      if (!ref.mounted || !state.surahProgressByPackId.containsKey(packId)) {
        return const FailureResult(NetworkFailure(message: 'Cancelled'));
      }
      _setSurahProgress(packId, 0.15);

      // Step 2: Ensure the MP3 audio for the selected riwayah & reciter is saved locally.
      final audioRepo = ref.read(audioCacheRepositoryProvider);
      final key = audioCacheKey(
        riwayahId: riwayahId,
        reciterId: reciterId,
        surahId: surahId,
      );
      final existingAudio = await audioRepo.getLocalFilePath(
        riwayahId: riwayahId,
        reciterId: reciterId,
        surahId: surahId,
      );
      if (existingAudio == null) {
        final urlRes = await ref
            .read(quranRepositoryProvider)
            .getAudioUrl(
              riwayahId: riwayahId,
              reciterId: reciterId,
              surahId: surahId,
            );
        if (urlRes case FailureResult(:final failure)) {
          return FailureResult(failure);
        }
        final url = (urlRes as Success<String>).data;
        final dlRes = await audioRepo.downloadSurahAudio(
          url: url,
          riwayahId: riwayahId,
          reciterId: reciterId,
          surahId: surahId,
          onProgress: (p) {
            if (!ref.mounted ||
                !state.surahProgressByPackId.containsKey(packId)) {
              return;
            }
            _setSurahProgress(packId, 0.15 + p * 0.80);
          },
        );
        if (dlRes case FailureResult(:final failure)) {
          return FailureResult(failure);
        }
      }

      if (!ref.mounted || !state.surahProgressByPackId.containsKey(packId)) {
        return const FailureResult(NetworkFailure(message: 'Cancelled'));
      }
      _setSurahProgress(packId, 0.96);

      // Step 3: Persist the text + tafsir pack atomically ONLY after audio succeeded.
      final pack = DownloadedSurahPack(
        packId: packId,
        surah: surah,
        riwayahId: riwayahId,
        languageId: languageId,
        tafsirId: tafsirId,
        reciterId: reciterId,
        downloadedAt: DateTime.now().toUtc(),
      );
      await ref
          .read(offlineDownloadsRepositoryProvider)
          .saveDownloadedSurah(pack);

      if (ref.mounted) {
        state = state.copyWith(
          surahsByPackId: {...state.surahsByPackId, packId: pack},
          availableAudioKeys: {...state.availableAudioKeys, key},
        );
        unawaited(
          ref.read(audioDownloadsControllerProvider.notifier).syncFromDisk(),
        );
      }
      return Success(pack);
    } catch (e) {
      return FailureResult(UnknownFailure(cause: e));
    } finally {
      if (ref.mounted) {
        _clearSurahProgress(packId);
      }
    }
  }

  void cancelSurahDownload({
    required int surahId,
    required String riwayahId,
    required String languageId,
    required String tafsirId,
    required String reciterId,
  }) {
    final packId = surahOfflinePackId(
      surahId: surahId,
      riwayahId: riwayahId,
      languageId: languageId,
      tafsirId: tafsirId,
      reciterId: reciterId,
    );
    ref
        .read(audioCacheRepositoryProvider)
        .cancelDownload(
          riwayahId: riwayahId,
          reciterId: reciterId,
          surahId: surahId,
        );
    _clearSurahProgress(packId);
  }

  Future<void> deleteSurahPack(String packId) async {
    final pack = state.surahsByPackId[packId];
    await ref
        .read(offlineDownloadsRepositoryProvider)
        .deleteDownloadedSurah(packId);

    final nextSurahs = Map<String, DownloadedSurahPack>.of(state.surahsByPackId)
      ..remove(packId);
    final nextAudioKeys = Set<String>.of(state.availableAudioKeys);

    if (pack != null) {
      final stillReferenced = _isAudioKeyReferenced(
        pack.audioKey,
        surahs: nextSurahs,
        playlists: state.playlistsById,
      );
      if (!stillReferenced) {
        await ref
            .read(audioCacheRepositoryProvider)
            .deleteDownloadedAudio(
              riwayahId: pack.riwayahId,
              reciterId: pack.reciterId,
              surahId: pack.surah.id,
            );
        nextAudioKeys.remove(pack.audioKey);
      }
    }

    if (ref.mounted) {
      state = state.copyWith(
        surahsByPackId: nextSurahs,
        availableAudioKeys: nextAudioKeys,
      );
      unawaited(
        ref.read(audioDownloadsControllerProvider.notifier).syncFromDisk(),
      );
    }
  }

  Future<Result<DownloadedPlaylistPack>> downloadPlaylist(
    PlaylistEntity playlist,
  ) async {
    final playlistId = playlist.id;
    if (state.playlistProgressById.containsKey(playlistId)) {
      return const FailureResult(
        ValidationFailure(message: 'Download in progress'),
      );
    }

    _cancelledPlaylistIds.remove(playlistId);
    _setPlaylistProgress(playlistId, 0.02);

    try {
      var targetPlaylist = playlist;
      if (targetPlaylist.tracks.isEmpty) {
        final detailRes = await ref
            .read(playlistRepositoryProvider)
            .getPlaylist(playlistId);
        if (detailRes case Success(:final data)) {
          targetPlaylist = data;
        } else if (detailRes case FailureResult(:final failure)) {
          return FailureResult(failure);
        }
      }

      final tracks = targetPlaylist.tracks;
      if (tracks.isEmpty) {
        return const FailureResult(
          ValidationFailure(message: 'Playlist has no tracks'),
        );
      }

      final metadata = ref.read(quranMetadataProvider).value;
      final quranRepo = ref.read(quranRepositoryProvider);
      final audioRepo = ref.read(audioCacheRepositoryProvider);
      final snapshots = <DownloadedPlaylistTrackSnapshot>[];
      final downloadedAudioKeys = <String>{};

      for (var i = 0; i < tracks.length; i++) {
        if (_cancelledPlaylistIds.contains(playlistId)) {
          return const FailureResult(NetworkFailure(message: 'Cancelled'));
        }
        final track = tracks[i];
        final baseRatio = i / tracks.length;
        final span = 1.0 / tracks.length;

        final effRiwayah = track.riwayahId.isNotEmpty
            ? track.riwayahId
            : 'hafs';
        final effLang = track.translationId.isNotEmpty
            ? track.translationId
            : 'ru';
        final effTafsir = track.tafsirId.isNotEmpty
            ? track.tafsirId
            : 'ru-tafseer-al-saddi';
        final effReciter = track.reciterId.isNotEmpty
            ? track.reciterId
            : 'abdur_rashid_sufi_qdc_64k';
        final transcriptionLang =
            metadata?.resolveTranscriptionLang(effRiwayah, effLang) ?? effLang;

        final surahRes = await quranRepo.getUnifiedSurah(
          surahId: track.surahNumber,
          riwayahId: effRiwayah,
          langId: effLang,
          tafsirId: effTafsir,
          transcriptionLang: transcriptionLang,
          reciterId: effReciter,
        );
        if (surahRes case FailureResult(:final failure)) {
          return FailureResult(failure);
        }
        final surah = (surahRes as Success<UnifiedSurah>).data;
        _setPlaylistProgress(playlistId, baseRatio + span * 0.2);

        if (_cancelledPlaylistIds.contains(playlistId)) {
          return const FailureResult(NetworkFailure(message: 'Cancelled'));
        }

        final key = audioCacheKey(
          riwayahId: effRiwayah,
          reciterId: effReciter,
          surahId: track.surahNumber,
        );
        final existingAudio = await audioRepo.getLocalFilePath(
          riwayahId: effRiwayah,
          reciterId: effReciter,
          surahId: track.surahNumber,
        );
        if (existingAudio == null) {
          final urlRes = await quranRepo.getAudioUrl(
            riwayahId: effRiwayah,
            reciterId: effReciter,
            surahId: track.surahNumber,
          );
          if (urlRes case FailureResult(:final failure)) {
            return FailureResult(failure);
          }
          final url = (urlRes as Success<String>).data;
          _activePlaylistAudioById[playlistId] = (
            riwayahId: effRiwayah,
            reciterId: effReciter,
            surahId: track.surahNumber,
          );
          final dlRes = await audioRepo.downloadSurahAudio(
            url: url,
            riwayahId: effRiwayah,
            reciterId: effReciter,
            surahId: track.surahNumber,
            onProgress: (p) {
              if (!ref.mounted || _cancelledPlaylistIds.contains(playlistId)) {
                return;
              }
              _setPlaylistProgress(
                playlistId,
                baseRatio + span * (0.2 + p * 0.8),
              );
            },
          );
          _activePlaylistAudioById.remove(playlistId);
          if (dlRes case FailureResult(:final failure)) {
            return FailureResult(failure);
          }
        }

        downloadedAudioKeys.add(key);
        snapshots.add(
          DownloadedPlaylistTrackSnapshot(track: track, surah: surah),
        );
        _setPlaylistProgress(playlistId, (i + 1) / tracks.length);
      }

      if (_cancelledPlaylistIds.contains(playlistId)) {
        return const FailureResult(NetworkFailure(message: 'Cancelled'));
      }

      final pack = DownloadedPlaylistPack(
        playlist: targetPlaylist,
        tracks: snapshots,
        downloadedAt: DateTime.now().toUtc(),
      );
      await ref
          .read(offlineDownloadsRepositoryProvider)
          .saveDownloadedPlaylist(pack);

      if (ref.mounted) {
        state = state.copyWith(
          playlistsById: {...state.playlistsById, playlistId: pack},
          availableAudioKeys: {
            ...state.availableAudioKeys,
            ...downloadedAudioKeys,
          },
        );
        unawaited(
          ref.read(audioDownloadsControllerProvider.notifier).syncFromDisk(),
        );
      }
      return Success(pack);
    } catch (e) {
      return FailureResult(UnknownFailure(cause: e));
    } finally {
      _activePlaylistAudioById.remove(playlistId);
      _cancelledPlaylistIds.remove(playlistId);
      if (ref.mounted) {
        _clearPlaylistProgress(playlistId);
      }
    }
  }

  void cancelPlaylistDownload(String playlistId) {
    _cancelledPlaylistIds.add(playlistId);
    final activeAudio = _activePlaylistAudioById.remove(playlistId);
    if (activeAudio != null) {
      ref
          .read(audioCacheRepositoryProvider)
          .cancelDownload(
            riwayahId: activeAudio.riwayahId,
            reciterId: activeAudio.reciterId,
            surahId: activeAudio.surahId,
          );
    }
    _clearPlaylistProgress(playlistId);
  }

  Future<void> deletePlaylistPack(String playlistId) async {
    final pack = state.playlistsById[playlistId];
    await ref
        .read(offlineDownloadsRepositoryProvider)
        .deleteDownloadedPlaylist(playlistId);

    final nextPlaylists = Map<String, DownloadedPlaylistPack>.of(
      state.playlistsById,
    )..remove(playlistId);
    final nextAudioKeys = Set<String>.of(state.availableAudioKeys);

    if (pack != null) {
      final audioRepo = ref.read(audioCacheRepositoryProvider);
      final checked = <String>{};
      for (final track in pack.tracks) {
        if (!checked.add(track.audioKey)) continue;
        final stillReferenced = _isAudioKeyReferenced(
          track.audioKey,
          surahs: state.surahsByPackId,
          playlists: nextPlaylists,
        );
        if (!stillReferenced) {
          await audioRepo.deleteDownloadedAudio(
            riwayahId: track.effectiveRiwayah,
            reciterId: track.effectiveReciter,
            surahId: track.surah.id,
          );
          nextAudioKeys.remove(track.audioKey);
        }
      }
    }

    if (ref.mounted) {
      state = state.copyWith(
        playlistsById: nextPlaylists,
        availableAudioKeys: nextAudioKeys,
      );
      unawaited(
        ref.read(audioDownloadsControllerProvider.notifier).syncFromDisk(),
      );
    }
  }

  Future<int> getTotalBytes() async {
    final results = await Future.wait([
      ref.read(offlineDownloadsRepositoryProvider).getTotalBytes(),
      ref.read(audioCacheRepositoryProvider).getTotalBytes(),
    ]);
    return results[0] + results[1];
  }

  Future<void> clearAll() async {
    await Future.wait([
      ref.read(offlineDownloadsRepositoryProvider).clearAll(),
      ref.read(audioCacheRepositoryProvider).clearAll(),
    ]);
    if (ref.mounted) {
      state = const OfflineDownloadsState();
      unawaited(
        ref.read(audioDownloadsControllerProvider.notifier).syncFromDisk(),
      );
    }
  }

  bool _isAudioKeyReferenced(
    String audioKey, {
    required Map<String, DownloadedSurahPack> surahs,
    required Map<String, DownloadedPlaylistPack> playlists,
  }) {
    if (surahs.values.any((s) => s.audioKey == audioKey)) return true;
    for (final pl in playlists.values) {
      if (pl.tracks.any((t) => t.audioKey == audioKey)) return true;
    }
    return false;
  }

  void _setSurahProgress(String packId, double progress) {
    state = state.copyWith(
      surahProgressByPackId: {...state.surahProgressByPackId, packId: progress},
    );
  }

  void _clearSurahProgress(String packId) {
    final next = Map<String, double>.of(state.surahProgressByPackId)
      ..remove(packId);
    state = state.copyWith(surahProgressByPackId: next);
  }

  void _setPlaylistProgress(String playlistId, double progress) {
    state = state.copyWith(
      playlistProgressById: {
        ...state.playlistProgressById,
        playlistId: progress,
      },
    );
  }

  void _clearPlaylistProgress(String playlistId) {
    final next = Map<String, double>.of(state.playlistProgressById)
      ..remove(playlistId);
    state = state.copyWith(playlistProgressById: next);
  }
}
