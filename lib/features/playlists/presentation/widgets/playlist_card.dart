import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';
import 'package:material_ui/material_ui.dart';

/// Compact playlist card for Owned, Shared, and Discover lists.
class PlaylistCard extends StatelessWidget {
  const PlaylistCard({
    required this.playlist,
    required this.onTap,
    this.effectiveRole,
    this.onEdit,
    this.onShare,
    this.onDelete,
    this.isDownloaded = false,
    this.downloadProgress,
    this.onDownload,
    this.onCancelDownload,
    this.onDeleteDownload,
    super.key,
  });

  final PlaylistEntity playlist;
  final PlaylistRole? effectiveRole;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onShare;
  final VoidCallback? onDelete;
  final bool isDownloaded;
  final double? downloadProgress;
  final VoidCallback? onDownload;
  final VoidCallback? onCancelDownload;
  final VoidCallback? onDeleteDownload;

  String _badgeLabel(BuildContext context) {
    final l10n = context.l10n;
    if (playlist.isPublic) return l10n.playlistPublic;
    return switch (effectiveRole ?? playlist.role) {
      PlaylistRole.owner => l10n.playlistRoleOwner,
      PlaylistRole.editor => l10n.playlistRoleEditor,
      PlaylistRole.viewer => l10n.playlistRoleViewer,
      null => l10n.playlistPrivate,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final primary = Theme.of(context).colorScheme.primary;
    final role = effectiveRole ?? playlist.role;
    final tracksCount = playlist.tracks.length;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          playlist.title,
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
                                _badgeLabel(context),
                                style: TextStyle(
                                  color: primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${l10n.playlistTracksHeader}: $tracksCount',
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
                  if (downloadProgress != null)
                    IconButton(
                      tooltip: l10n.commonCancel,
                      visualDensity: VisualDensity.compact,
                      onPressed: onCancelDownload,
                      icon: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              value: downloadProgress! > 0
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
                      visualDensity: VisualDensity.compact,
                      onPressed: onDeleteDownload,
                      icon: Icon(
                        Icons.check_circle_rounded,
                        size: 20,
                        color: colors.accentGreen,
                      ),
                    )
                  else if (onDownload != null)
                    IconButton(
                      tooltip: l10n.offlineDownloadPlaylist,
                      visualDensity: VisualDensity.compact,
                      onPressed: onDownload,
                      icon: Icon(
                        Icons.download_outlined,
                        size: 20,
                        color: colors.textMuted,
                      ),
                    ),
                  if (role != null && role.canEdit && onEdit != null)
                    IconButton(
                      tooltip: l10n.commonEdit,
                      visualDensity: VisualDensity.compact,
                      onPressed: onEdit,
                      icon: Icon(
                        Icons.edit_outlined,
                        size: 20,
                        color: colors.textMuted,
                      ),
                    ),
                  if (onShare != null)
                    IconButton(
                      tooltip: l10n.commonShare,
                      visualDensity: VisualDensity.compact,
                      onPressed: onShare,
                      icon: Icon(
                        Icons.share_outlined,
                        size: 20,
                        color: colors.textMuted,
                      ),
                    ),
                  if (role == PlaylistRole.owner && onDelete != null)
                    IconButton(
                      tooltip: l10n.commonDelete,
                      visualDensity: VisualDensity.compact,
                      onPressed: onDelete,
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        size: 20,
                        color: colors.accentRed,
                      ),
                    ),
                ],
              ),
              if (playlist.owner != null) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.playlistByOwner(playlist.owner!.username),
                  style: TextStyle(color: colors.textMuted, fontSize: 12),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
