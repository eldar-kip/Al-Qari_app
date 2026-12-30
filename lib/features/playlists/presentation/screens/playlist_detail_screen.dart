import 'dart:async';

import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/router/app_routes.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/core/widgets/app_gradient_background.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/widgets/global_mini_player.dart';
import 'package:al_qari_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:al_qari_mobile/features/playlists/presentation/providers/playlist_providers.dart';
import 'package:al_qari_mobile/features/playlists/presentation/widgets/playlist_members_sheet.dart';
import 'package:al_qari_mobile/features/playlists/presentation/widgets/playlist_track_section.dart';
import 'package:al_qari_mobile/features/playlists/presentation/widgets/share_playlist_dialog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Displays a playlist's metadata, actions (Edit/Share/Fork/Members/Delete), and tracks.
class PlaylistDetailScreen extends ConsumerWidget {
  const PlaylistDetailScreen({required this.playlistId, super.key});

  final String playlistId;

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final primary = Theme.of(context).colorScheme.primary;
    final session = ref.watch(authSessionProvider);
    final detailAsync = ref.watch(playlistDetailProvider(playlistId));

    final playlist = detailAsync.value;
    final isOwner =
        session != null &&
        playlist != null &&
        playlist.owner?.id == session.userId;
    final canEdit = isOwner || (playlist?.role?.canEdit ?? false);

    final router = GoRouter.maybeOf(context);
    final canPop = router?.canPop() ?? Navigator.of(context).canPop();

    void handleBack() {
      if (router != null) {
        if (router.canPop()) {
          router.pop();
        } else {
          router.go(AppRoutes.playlists);
        }
      } else {
        Navigator.of(context).maybePop();
      }
    }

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
              if (playlist != null && canEdit)
                IconButton(
                  tooltip: l10n.commonEdit,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => context.push('/playlists/$playlistId/edit'),
                ),
              if (playlist != null && isOwner) ...[
                IconButton(
                  tooltip: l10n.commonShare,
                  icon: const Icon(Icons.share_outlined),
                  onPressed: () => SharePlaylistDialog.show(
                    context,
                    playlistId: playlistId,
                    playlistTitle: playlist.title,
                  ),
                ),
                IconButton(
                  tooltip: l10n.playlistMembersTitle,
                  icon: const Icon(Icons.group_outlined),
                  onPressed: () => PlaylistMembersSheet.show(
                    context,
                    playlistId: playlistId,
                    canManageMembers: true,
                  ),
                ),
              ],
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
              return RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(playlistDetailProvider(playlistId));
                  await ref.read(playlistDetailProvider(playlistId).future);
                },
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    pl.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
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
                                    pl.isPublic
                                        ? l10n.playlistPublic
                                        : l10n.playlistPrivate,
                                    style: TextStyle(
                                      color: primary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (pl.owner != null) ...[
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: () =>
                                    context.push('/profile/${pl.owner!.id}'),
                                child: Text(
                                  l10n.playlistByOwner(pl.owner!.username),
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
