import 'dart:async';

import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/router/app_routes.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/core/widgets/app_gradient_background.dart';
import 'package:al_qari_mobile/features/audio_player/domain/entities/audio_player_state.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/providers/audio_player_provider.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/widgets/global_mini_player.dart';
import 'package:al_qari_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:al_qari_mobile/features/downloads/presentation/providers/offline_downloads_provider.dart';
import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';
import 'package:al_qari_mobile/features/playlists/presentation/providers/playlist_providers.dart';
import 'package:al_qari_mobile/features/playlists/presentation/widgets/playlist_share_helper.dart';
import 'package:al_qari_mobile/features/playlists/presentation/widgets/playlist_track_section.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:al_qari_mobile/features/quran/presentation/providers/quran_providers.dart';
import 'package:al_qari_mobile/features/quran/presentation/widgets/reader_settings_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Displays a playlist's metadata, actions (Download/Edit/Share/Fork/Members/Delete),
/// and tracks. When [isOfflineMode] is `true`, reads strictly from private local storage.
class PlaylistDetailScreen extends ConsumerWidget {
  const PlaylistDetailScreen({
    required this.playlistId,
    this.isOfflineMode = false,
    super.key,
  });

  final String playlistId;
  final bool isOfflineMode;

  Future<void> _fork(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final result = await ref
        .read(playlistActionsControllerProvider.notifier)
        .forkPlaylist(playlistId);
    if (!context.mounted) return;
    switch (result) {
      case Success(:final data):
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.playlistForkSuccess)));
        unawaited(context.push('/playlists/$data'));
      case FailureResult(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.toLocalizedMessage(l10n))),
        );
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final colors = context.appColors;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.playlistDeleteTitle),
        content: Text(l10n.playlistDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: colors.accentRed),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    final result = await ref
        .read(playlistActionsControllerProvider.notifier)
        .deletePlaylist(playlistId);
    if (!context.mounted) return;
    switch (result) {
      case Success():
        context.go(AppRoutes.playlists);
      case FailureResult(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.toLocalizedMessage(l10n))),
        );
    }
  }

  Future<void> _confirmDeleteOfflinePack(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l10n = context.l10n;
    final colors = context.appColors;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.downloadsDeletePlaylistTitle),
        content: Text(l10n.downloadsDeletePlaylistBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: colors.accentRed),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await ref
        .read(offlineDownloadsControllerProvider.notifier)
        .deletePlaylistPack(playlistId);
    if (isOfflineMode && context.mounted) {
      final router = GoRouter.maybeOf(context);
      if (router != null && router.canPop()) {
        router.pop();
      } else {
        context.go(AppRoutes.downloads);
      }
    }
  }

  Future<void> _downloadPlaylist(
    BuildContext context,
    WidgetRef ref,
    PlaylistEntity playlist,
  ) async {
    final l10n = context.l10n;
    final res = await ref
        .read(offlineDownloadsControllerProvider.notifier)
        .downloadPlaylist(playlist);
    if (!context.mounted) return;
    switch (res) {
      case Success():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.offlinePlaylistDownloadComplete)),
        );
      case FailureResult(:final failure):
        if (failure.message == 'Cancelled') return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.toLocalizedMessage(l10n))),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final primary = Theme.of(context).colorScheme.primary;
    final session = ref.watch(authSessionProvider);
    final offlineState = ref.watch(offlineDownloadsControllerProvider);
    final activePlaylistAudio = ref.watch(
      globalAudioControllerProvider.select(
        (s) => (s.playlistId, s.isPlaying, s.timelineScope),
      ),
    );

    final router = GoRouter.maybeOf(context);
    final canPop = router?.canPop() ?? Navigator.of(context).canPop();

    void handleBack() {
      if (router != null) {
        if (router.canPop()) {
          router.pop();
        } else {
          router.go(isOfflineMode ? AppRoutes.downloads : AppRoutes.playlists);
        }
      } else {
        Navigator.of(context).maybePop();
      }
    }

    if (isOfflineMode) {
      final pack = offlineState.playlistsById[playlistId];
      final pl = pack?.playlist;
      List<AudioQueueItem> buildOfflineQueue() {
        if (pack == null) return const <AudioQueueItem>[];
        return pack.tracks
            .map((snapshot) {
              final tsMap = <int, AyahTimestamp>{
                for (final ayah in snapshot.surah.ayahs)
                  if (ayah.timestamp != null) ayah.number: ayah.timestamp!,
              };
              return AudioQueueItem(
                surahId: snapshot.surah.id,
                riwayahId: snapshot.effectiveRiwayah,
                reciterId: snapshot.effectiveReciter,
                surahName: snapshot.surah.name,
                reciterName: snapshot.effectiveReciter.replaceAll('_', ' '),
                allowedAyahs: snapshot.track.ayahs.isEmpty
                    ? null
                    : List<int>.of(snapshot.track.ayahs),
                timestamps: tsMap.isEmpty ? null : tsMap,
              );
            })
            .toList(growable: false);
      }

      final isThisPlaylistPlaying =
          pl != null &&
          activePlaylistAudio.$1 == pl.id &&
          activePlaylistAudio.$2 &&
          activePlaylistAudio.$3 == PlaylistTimelineScope.wholePlaylist;

      return PopScope(
        canPop: canPop,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) handleBack();
        },
        child: AppGradientBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              leading: IconButton(
                tooltip: l10n.commonBack,
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: handleBack,
              ),
              title: Text(pl?.title ?? l10n.navDownloads),
              actions: [
                if (pl != null)
                  IconButton(
                    tooltip: l10n.commonShare,
                    icon: const Icon(Icons.share_outlined),
                    onPressed: () => unawaited(
                      sharePlaylistAction(
                        context,
                        playlist: pl,
                        isOwner: false,
                      ),
                    ),
                  ),
                if (pack != null)
                  IconButton(
                    tooltip: l10n.downloadsDeletePlaylistTitle,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: colors.accentRed,
                    ),
                    onPressed: () =>
                        unawaited(_confirmDeleteOfflinePack(context, ref)),
                  ),
                IconButton(
                  tooltip: l10n.quranReaderSettings,
                  icon: const Icon(Icons.tune_rounded),
                  onPressed: () => ReaderSettingsSheet.show(
                    context,
                    offlineDisplayOnly: true,
                  ),
                ),
              ],
            ),
            body: pack == null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.errorNotFound,
                        style: TextStyle(color: colors.textMuted),
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    children: [
                      _PlaylistHeaderCard(
                        playlist: pack.playlist,
                        badgeText: l10n.offlineModeBadge,
                        primary: primary,
                        colors: colors,
                        isPlaying: isThisPlaylistPlaying,
                        onPlayToggle: pack.tracks.isEmpty
                            ? null
                            : () {
                                final controller = ref.read(
                                  globalAudioControllerProvider.notifier,
                                );
                                if (activePlaylistAudio.$1 ==
                                        pack.playlist.id &&
                                    activePlaylistAudio.$3 ==
                                        PlaylistTimelineScope.wholePlaylist) {
                                  unawaited(controller.togglePlayPause());
                                } else {
                                  unawaited(
                                    controller.playPlaylistQueue(
                                      playlistId: pack.playlist.id,
                                      playlistTitle: pack.playlist.title,
                                      items: buildOfflineQueue(),
                                      startIndex: 0,
                                      timelineScope:
                                          PlaylistTimelineScope.wholePlaylist,
                                    ),
                                  );
                                }
                              },
                      ),
                      const SizedBox(height: 16),
                      if (pack.tracks.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              l10n.playlistEmptyTracks,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: colors.textMuted),
                            ),
                          ),
                        )
                      else
                        for (var i = 0; i < pack.tracks.length; i++) ...[
                          if (i > 0) const SizedBox(height: 16),
                          PlaylistTrackSection(
                            key: ValueKey(
                              'off_track_${pack.tracks[i].track.surahNumber}_$i',
                            ),
                            track: pack.tracks[i].track,
                            offlineSurah: pack.tracks[i].surah,
                            playlistId: pack.playlist.id,
                            playlistTitle: pack.playlist.title,
                            trackIndex: i,
                            queueBuilder: buildOfflineQueue,
                          ),
                        ],
                    ],
                  ),
            bottomNavigationBar: const GlobalMiniPlayer(),
          ),
        ),
      );
    }

    final detailAsync = ref.watch(playlistDetailProvider(playlistId));
    final playlist = detailAsync.value;
    final isOwner =
        session != null &&
        playlist != null &&
        playlist.owner?.id == session.userId;
    final sharedMatch = session == null
        ? null
        : ref
              .watch(sharedPlaylistsProvider)
              .value
              ?.where((p) => p.id == playlistId)
              .firstOrNull;
    final effectiveRole = playlist?.role ?? sharedMatch?.role;
    final canEdit = isOwner || (effectiveRole?.canEdit ?? false);
    final isDownloaded = offlineState.isPlaylistDownloaded(playlistId);
    final downloadProgress = offlineState.playlistProgress(playlistId);

    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) handleBack();
      },
      child: AppGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            leading: IconButton(
              tooltip: l10n.commonBack,
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: handleBack,
            ),
            title: Text(playlist?.title ?? l10n.navPlaylists),
            actions: [
              if (playlist != null) ...[
                if (downloadProgress != null)
                  IconButton(
                    tooltip: l10n.commonCancel,
                    onPressed: () => ref
                        .read(offlineDownloadsControllerProvider.notifier)
                        .cancelPlaylistDownload(playlistId),
                    icon: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            value: downloadProgress > 0
                                ? downloadProgress
                                : null,
                            strokeWidth: 2.2,
                          ),
                        ),
                        const Icon(Icons.close_rounded, size: 11),
                      ],
                    ),
                  )
                else if (isDownloaded)
                  IconButton(
                    tooltip: l10n.downloadsDeletePlaylistTitle,
                    icon: Icon(
                      Icons.check_circle_rounded,
                      color: colors.accentGreen,
                    ),
                    onPressed: () =>
                        unawaited(_confirmDeleteOfflinePack(context, ref)),
                  )
                else
                  IconButton(
                    tooltip: l10n.offlineDownloadPlaylist,
                    icon: const Icon(Icons.download_outlined),
                    onPressed: () =>
                        unawaited(_downloadPlaylist(context, ref, playlist)),
                  ),
              ],
              if (playlist != null && canEdit)
                IconButton(
                  tooltip: l10n.commonEdit,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => context.push('/playlists/$playlistId/edit'),
                ),
              if (playlist != null)
                IconButton(
                  tooltip: l10n.commonShare,
                  icon: const Icon(Icons.share_outlined),
                  onPressed: () => unawaited(
                    sharePlaylistAction(
                      context,
                      playlist: playlist,
                      isOwner: isOwner,
                    ),
                  ),
                ),
              if (playlist != null && session != null && !isOwner)
                IconButton(
                  tooltip: l10n.playlistFork,
                  icon: const Icon(Icons.copy_all_rounded),
                  onPressed: () => _fork(context, ref),
                ),
              if (playlist != null && isOwner)
                IconButton(
                  tooltip: l10n.commonDelete,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: colors.accentRed,
                  ),
                  onPressed: () => _delete(context, ref),
                ),
            ],
          ),
          body: detailAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      err is AppFailure
                          ? err.toLocalizedMessage(l10n)
                          : l10n.errorUnknown,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.textMuted),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () =>
                          ref.invalidate(playlistDetailProvider(playlistId)),
                      child: Text(l10n.commonRetry),
                    ),
                  ],
                ),
              ),
            ),
            data: (pl) {
              final tracks = pl.tracks;
              List<AudioQueueItem> buildOnlineQueue() {
                final summaries = ref.read(surahSummariesProvider).value;
                final surahNames = <int, String>{
                  if (summaries != null)
                    for (final s in summaries) s.id: s.name,
                };
                return tracks
                    .map((track) {
                      final effRiwayah = track.riwayahId.isNotEmpty
                          ? track.riwayahId
                          : 'hafs';
                      final effReciter = track.reciterId.isNotEmpty
                          ? track.reciterId
                          : 'abdur_rashid_sufi_qdc_64k';
                      final loadedSurah = ref
                          .read(
                            playlistTrackSurahProvider(
                              surahNumber: track.surahNumber,
                              riwayahId: track.riwayahId,
                              reciterId: track.reciterId,
                              translationId: track.translationId,
                              tafsirId: track.tafsirId,
                            ),
                          )
                          .value;
                      final tsMap = loadedSurah == null
                          ? null
                          : <int, AyahTimestamp>{
                              for (final ayah in loadedSurah.ayahs)
                                if (ayah.timestamp != null)
                                  ayah.number: ayah.timestamp!,
                            };
                      return AudioQueueItem(
                        surahId: track.surahNumber,
                        riwayahId: effRiwayah,
                        reciterId: effReciter,
                        surahName:
                            loadedSurah?.name ??
                            surahNames[track.surahNumber] ??
                            '${l10n.playlistSelectSurah} ${track.surahNumber}',
                        reciterName: effReciter.replaceAll('_', ' '),
                        allowedAyahs: track.ayahs.isEmpty
                            ? null
                            : List<int>.of(track.ayahs),
                        timestamps: (tsMap != null && tsMap.isNotEmpty)
                            ? tsMap
                            : null,
                      );
                    })
                    .toList(growable: false);
              }

              final isThisPlaylistPlaying =
                  activePlaylistAudio.$1 == pl.id &&
                  activePlaylistAudio.$2 &&
                  activePlaylistAudio.$3 == PlaylistTimelineScope.wholePlaylist;

              return RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(playlistDetailProvider(playlistId));
                  await ref.read(playlistDetailProvider(playlistId).future);
                },
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    _PlaylistHeaderCard(
                      playlist: pl,
                      badgeText: pl.isPublic
                          ? l10n.playlistPublic
                          : l10n.playlistPrivate,
                      primary: primary,
                      colors: colors,
                      isPlaying: isThisPlaylistPlaying,
                      onPlayToggle: tracks.isEmpty
                          ? null
                          : () {
                              final controller = ref.read(
                                globalAudioControllerProvider.notifier,
                              );
                              if (activePlaylistAudio.$1 == pl.id &&
                                  activePlaylistAudio.$3 ==
                                      PlaylistTimelineScope.wholePlaylist) {
                                unawaited(controller.togglePlayPause());
                              } else {
                                unawaited(
                                  controller.playPlaylistQueue(
                                    playlistId: pl.id,
                                    playlistTitle: pl.title,
                                    items: buildOnlineQueue(),
                                    startIndex: 0,
                                    timelineScope:
                                        PlaylistTimelineScope.wholePlaylist,
                                  ),
                                );
                              }
                            },
                      onOwnerTap: pl.owner != null
                          ? () => context.push('/profile/${pl.owner!.id}')
                          : null,
                    ),
                    const SizedBox(height: 16),
                    if (tracks.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            l10n.playlistEmptyTracks,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: colors.textMuted),
                          ),
                        ),
                      )
                    else
                      for (var i = 0; i < tracks.length; i++) ...[
                        if (i > 0) const SizedBox(height: 16),
                        PlaylistTrackSection(
                          key: ValueKey('track_${tracks[i].surahNumber}_$i'),
                          track: tracks[i],
                          playlistId: pl.id,
                          playlistTitle: pl.title,
                          trackIndex: i,
                          queueBuilder: buildOnlineQueue,
                        ),
                      ],
                  ],
                ),
              );
            },
          ),
          bottomNavigationBar: const GlobalMiniPlayer(),
        ),
      ),
    );
  }
}

class _PlaylistHeaderCard extends StatelessWidget {
  const _PlaylistHeaderCard({
    required this.playlist,
    required this.badgeText,
    required this.primary,
    required this.colors,
    this.isPlaying = false,
    this.onPlayToggle,
    this.onOwnerTap,
  });

  final PlaylistEntity playlist;
  final String badgeText;
  final Color primary;
  final AppThemeExtension colors;
  final bool isPlaying;
  final VoidCallback? onPlayToggle;
  final VoidCallback? onOwnerTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (onPlayToggle != null) ...[
                  IconButton.filled(
                    tooltip: isPlaying ? l10n.playerPause : l10n.playerPlay,
                    onPressed: onPlayToggle,
                    icon: Icon(
                      isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Text(
                    playlist.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: colors.textHeading,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      color: primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (playlist.owner != null) ...[
              const SizedBox(height: 8),
              InkWell(
                onTap: onOwnerTap,
                child: Text(
                  l10n.playlistByOwner(playlist.owner!.username),
                  style: TextStyle(
                    color: primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
