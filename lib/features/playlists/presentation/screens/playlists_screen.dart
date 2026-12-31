import 'dart:async';

import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/router/app_routes.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:al_qari_mobile/features/downloads/presentation/providers/offline_downloads_provider.dart';
import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';
import 'package:al_qari_mobile/features/playlists/domain/playlist_dsl_codec.dart';
import 'package:al_qari_mobile/features/playlists/presentation/providers/playlist_providers.dart';
import 'package:al_qari_mobile/features/playlists/presentation/widgets/playlist_card.dart';
import 'package:al_qari_mobile/features/playlists/presentation/widgets/playlist_share_helper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Main Playlists tab featuring My Playlists, Shared, and Discover (search + invite token join).
class PlaylistsScreen extends ConsumerStatefulWidget {
  const PlaylistsScreen({super.key});

  @override
  ConsumerState<PlaylistsScreen> createState() => _PlaylistsScreenState();
}

class _PlaylistsScreenState extends ConsumerState<PlaylistsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _searchController = TextEditingController();
  Timer? _debounce;
  String _searchQuery = '';
  bool _isJoining = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String raw) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      if (!PlaylistDslCodec.isUuidToken(raw)) {
        setState(() => _searchQuery = raw.trim());
      }
    });
  }

  Future<void> _onSearchSubmitted(String raw) async {
    final trimmed = raw.trim();
    if (PlaylistDslCodec.isUuidToken(trimmed)) {
      final session = ref.read(authSessionProvider);
      if (session == null) {
        if (mounted) unawaited(context.push(AppRoutes.login));
        return;
      }

      setState(() => _isJoining = true);
      final result = await ref
          .read(playlistActionsControllerProvider.notifier)
          .joinByToken(trimmed);
      if (!mounted) return;
      setState(() => _isJoining = false);

      switch (result) {
        case Success(:final data):
          _searchController.clear();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.playlistJoinSuccess)),
          );
          unawaited(context.push('/playlists/${data.playlistId}'));
        case FailureResult(:final failure):
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(failure.toLocalizedMessage(context.l10n))),
          );
      }
      return;
    }

    setState(() => _searchQuery = trimmed);
  }

  Future<void> _downloadPlaylist(PlaylistEntity playlist) async {
    final l10n = context.l10n;
    final res = await ref
        .read(offlineDownloadsControllerProvider.notifier)
        .downloadPlaylist(playlist);
    if (!mounted) return;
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

  Future<void> _confirmDeleteDownload(String playlistId) async {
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
        .deletePlaylistPack(playlistId);
  }

  Future<void> _confirmDelete(PlaylistEntity playlist) async {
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
    if (ok != true || !mounted) return;

    final result = await ref
        .read(playlistActionsControllerProvider.notifier)
        .deletePlaylist(playlist.id);
    if (result case FailureResult(:final failure) when mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failure.toLocalizedMessage(l10n))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = ref.watch(authSessionProvider);
    final offlineState = ref.watch(offlineDownloadsControllerProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (session == null) {
            unawaited(context.push(AppRoutes.login));
          } else {
            unawaited(context.push(AppRoutes.playlistCreate));
          }
        },
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.playlistCreate),
      ),
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            tabs: [
              Tab(text: l10n.playlistTabOwned),
              Tab(text: l10n.playlistTabShared),
              Tab(text: l10n.playlistTabDiscover),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOwnedTab(context, session != null, offlineState),
                _buildSharedTab(context, session?.userId, offlineState),
                _buildDiscoverTab(context, session?.userId, offlineState),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOwnedTab(
    BuildContext context,
    bool isSignedIn,
    OfflineDownloadsState offlineState,
  ) {
    final l10n = context.l10n;
    if (!isSignedIn) return const _PlaylistGuestCard();

    final ownedAsync = ref.watch(ownedPlaylistsProvider);
    return _PlaylistAsyncList(
      asyncValue: ownedAsync,
      emptyText: l10n.playlistOwnedEmpty,
      onRefresh: () => ref.read(ownedPlaylistsProvider.notifier).refresh(),
      itemBuilder: (playlist) => PlaylistCard(
        key: ValueKey('owned_${playlist.id}'),
        playlist: playlist,
        effectiveRole: PlaylistRole.owner,
        isDownloaded: offlineState.isPlaylistDownloaded(playlist.id),
        downloadProgress: offlineState.playlistProgress(playlist.id),
        onDownload: () => unawaited(_downloadPlaylist(playlist)),
        onCancelDownload: () => ref
            .read(offlineDownloadsControllerProvider.notifier)
            .cancelPlaylistDownload(playlist.id),
        onDeleteDownload: () => unawaited(_confirmDeleteDownload(playlist.id)),
        onTap: () => context.push('/playlists/${playlist.id}'),
        onEdit: () => context.push('/playlists/${playlist.id}/edit'),
        onShare: () => unawaited(
          sharePlaylistAction(context, playlist: playlist, isOwner: true),
        ),
        onDelete: () => _confirmDelete(playlist),
      ),
    );
  }

  Widget _buildSharedTab(
    BuildContext context,
    String? currentUserId,
    OfflineDownloadsState offlineState,
  ) {
    final l10n = context.l10n;
    if (currentUserId == null) return const _PlaylistGuestCard();

    final sharedAsync = ref.watch(sharedPlaylistsProvider);
    return _PlaylistAsyncList(
      asyncValue: sharedAsync,
      emptyText: l10n.playlistSharedEmpty,
      onRefresh: () => ref.read(sharedPlaylistsProvider.notifier).refresh(),
      itemBuilder: (playlist) {
        final isOwner = playlist.owner?.id == currentUserId;
        return PlaylistCard(
          key: ValueKey('shared_${playlist.id}'),
          playlist: playlist,
          isDownloaded: offlineState.isPlaylistDownloaded(playlist.id),
          downloadProgress: offlineState.playlistProgress(playlist.id),
          onDownload: () => unawaited(_downloadPlaylist(playlist)),
          onCancelDownload: () => ref
              .read(offlineDownloadsControllerProvider.notifier)
              .cancelPlaylistDownload(playlist.id),
          onDeleteDownload: () =>
              unawaited(_confirmDeleteDownload(playlist.id)),
          onTap: () => context.push('/playlists/${playlist.id}'),
          onEdit: playlist.role?.canEdit ?? false
              ? () => context.push('/playlists/${playlist.id}/edit')
              : null,
          onShare: () => unawaited(
            sharePlaylistAction(context, playlist: playlist, isOwner: isOwner),
          ),
        );
      },
    );
  }

  Widget _buildDiscoverTab(
    BuildContext context,
    String? currentUserId,
    OfflineDownloadsState offlineState,
  ) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final publicAsync = ref.watch(publicPlaylistsProvider(query: _searchQuery));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                onSubmitted: _onSearchSubmitted,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.playlistSearchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _isJoining
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : (_searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.playlistSearchTip,
                style: TextStyle(color: colors.textMuted, fontSize: 11),
              ),
            ],
          ),
        ),
        Expanded(
          child: _PlaylistAsyncList(
            asyncValue: publicAsync,
            emptyText: l10n.playlistDiscoverEmpty,
            onRefresh: () async {
              ref.invalidate(publicPlaylistsProvider(query: _searchQuery));
              await ref.read(
                publicPlaylistsProvider(query: _searchQuery).future,
              );
            },
            itemBuilder: (playlist) {
              final isOwner =
                  currentUserId != null && playlist.owner?.id == currentUserId;
              return PlaylistCard(
                key: ValueKey('pub_${playlist.id}'),
                playlist: playlist,
                isDownloaded: offlineState.isPlaylistDownloaded(playlist.id),
                downloadProgress: offlineState.playlistProgress(playlist.id),
                onDownload: () => unawaited(_downloadPlaylist(playlist)),
                onCancelDownload: () => ref
                    .read(offlineDownloadsControllerProvider.notifier)
                    .cancelPlaylistDownload(playlist.id),
                onDeleteDownload: () =>
                    unawaited(_confirmDeleteDownload(playlist.id)),
                onTap: () => context.push('/playlists/${playlist.id}'),
                onShare: () => unawaited(
                  sharePlaylistAction(
                    context,
                    playlist: playlist,
                    isOwner: isOwner,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PlaylistAsyncList extends StatelessWidget {
  const _PlaylistAsyncList({
    required this.asyncValue,
    required this.emptyText,
    required this.onRefresh,
    required this.itemBuilder,
  });

  final AsyncValue<List<PlaylistEntity>> asyncValue;
  final String emptyText;
  final Future<void> Function() onRefresh;
  final Widget Function(PlaylistEntity playlist) itemBuilder;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;

    return asyncValue.when(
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
              const SizedBox(height: 14),
              FilledButton(onPressed: onRefresh, child: Text(l10n.commonRetry)),
            ],
          ),
        ),
      ),
      data: (items) {
        if (items.isEmpty) {
          return RefreshIndicator(
            onRefresh: onRefresh,
            child: ListView(
              children: [
                const SizedBox(height: 80),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      emptyText,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.textMuted),
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 92),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, index) => itemBuilder(items[index]),
          ),
        );
      },
    );
  }
}

class _PlaylistGuestCard extends StatelessWidget {
  const _PlaylistGuestCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final primary = Theme.of(context).colorScheme.primary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.playlist_play_rounded, size: 52, color: primary),
                const SizedBox(height: 14),
                Text(
                  l10n.playlistGuestTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.textHeading,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.playlistGuestDesc,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.textMuted),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () => context.push(AppRoutes.login),
                  icon: const Icon(Icons.login_rounded),
                  label: Text(l10n.navLogin),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
