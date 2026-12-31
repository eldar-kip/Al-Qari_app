import 'dart:async';

import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/providers/audio_player_provider.dart';
import 'package:al_qari_mobile/features/downloads/domain/entities/offline_downloads.dart';
import 'package:al_qari_mobile/features/downloads/presentation/providers/offline_downloads_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Offline Downloads hub containing private app-sandboxed surahs and playlists.
class DownloadsScreen extends ConsumerStatefulWidget {
  const DownloadsScreen({super.key});

  @override
  ConsumerState<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends ConsumerState<DownloadsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _confirmDeleteSurah(DownloadedSurahPack pack) async {
    final l10n = context.l10n;
    final colors = context.appColors;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.downloadsDeleteSurahTitle),
        content: Text(l10n.downloadsDeleteSurahBody),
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
    if (ok != true || !mounted) return;
    await ref
        .read(offlineDownloadsControllerProvider.notifier)
        .deleteSurahPack(pack.packId);
  }

  Future<void> _confirmDeletePlaylist(DownloadedPlaylistPack pack) async {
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
    if (ok != true || !mounted) return;
    await ref
        .read(offlineDownloadsControllerProvider.notifier)
        .deletePlaylistPack(pack.playlist.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final offlineState = ref.watch(offlineDownloadsControllerProvider);
    final activeAudio = ref.watch(
      globalAudioControllerProvider.select(
        (s) => (s.surahId, s.reciterId, s.isPlaying),
      ),
    );

    return Column(
      children: [
        TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.downloadsTabSurahs),
            Tab(text: l10n.downloadsTabPlaylists),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildSurahsTab(offlineState.sortedSurahs, activeAudio),
              _buildPlaylistsTab(offlineState.sortedPlaylists),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSurahsTab(
    List<DownloadedSurahPack> surahs,
    (int?, String?, bool) activeAudio,
  ) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final primary = Theme.of(context).colorScheme.primary;

    if (surahs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.download_for_offline_outlined,
                size: 52,
                color: colors.textMuted,
              ),
              const SizedBox(height: 14),
              Text(
                l10n.downloadsSurahsEmpty,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.textMuted),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(offlineDownloadsControllerProvider.notifier).syncFromDisk(),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: surahs.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final pack = surahs[index];
          final isPlaying =
              activeAudio.$1 == pack.surah.id &&
              activeAudio.$2 == pack.reciterId &&
              activeAudio.$3;

          return Card(
            key: ValueKey('dl_surah_${pack.packId}'),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.push('/downloads/surah/${pack.packId}'),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: primary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        '${pack.surah.id}',
                        style: TextStyle(
                          color: primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pack.surah.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: colors.textHeading,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${pack.riwayahId.toUpperCase()} • '
                            '${pack.languageId.toUpperCase()} • '
                            '${pack.reciterId.replaceAll('_', ' ')}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: colors.textMuted,
                              fontSize: 12,
                            ),
                          ),
                          if (pack.tafsirId.isNotEmpty)
                            Text(
                              pack.tafsirId.replaceAll('-', ' '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: primary, fontSize: 11),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      pack.surah.nameArabic,
                      textDirection: TextDirection.rtl,
                      style: AppTheme.quranTextStyle(
                        color: colors.textHeading,
                        fontSize: 19,
                      ),
                    ),
                    IconButton(
                      tooltip: isPlaying ? l10n.playerPause : l10n.playerPlay,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        isPlaying
                            ? Icons.pause_circle_filled_rounded
                            : Icons.play_circle_outline_rounded,
                        color: primary,
                      ),
                      onPressed: () {
                        final tsMap = {
                          for (final ayah in pack.surah.ayahs)
                            if (ayah.timestamp != null)
                              ayah.number: ayah.timestamp!,
                        };
                        unawaited(
                          ref
                              .read(globalAudioControllerProvider.notifier)
                              .playSurah(
                                surahId: pack.surah.id,
                                riwayahId: pack.riwayahId,
                                reciterId: pack.reciterId,
                                surahName: pack.surah.name,
                                reciterName: pack.reciterId.replaceAll(
                                  '_',
                                  ' ',
                                ),
                                timestamps: tsMap.isEmpty ? null : tsMap,
                              ),
                        );
                      },
                    ),
                    IconButton(
                      tooltip: l10n.commonDelete,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: colors.accentRed,
                        size: 20,
                      ),
                      onPressed: () => unawaited(_confirmDeleteSurah(pack)),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlaylistsTab(List<DownloadedPlaylistPack> playlists) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final primary = Theme.of(context).colorScheme.primary;

    if (playlists.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.playlist_add_check_rounded,
                size: 52,
                color: colors.textMuted,
              ),
              const SizedBox(height: 14),
              Text(
                l10n.downloadsPlaylistsEmpty,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.textMuted),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(offlineDownloadsControllerProvider.notifier).syncFromDisk(),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: playlists.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final pack = playlists[index];
          return Card(
            key: ValueKey('dl_playlist_${pack.playlist.id}'),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () =>
                  context.push('/downloads/playlist/${pack.playlist.id}'),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.accentGreen.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.offline_pin_rounded,
                        color: colors.accentGreen,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pack.playlist.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: colors.textHeading,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: primary.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  l10n.offlineModeBadge,
                                  style: TextStyle(
                                    color: primary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${l10n.playlistTracksHeader}: ${pack.tracks.length}',
                                style: TextStyle(
                                  color: colors.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.commonDelete,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: colors.accentRed,
                        size: 20,
                      ),
                      onPressed: () => unawaited(_confirmDeletePlaylist(pack)),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
