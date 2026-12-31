import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';
import 'package:al_qari_mobile/features/playlists/presentation/widgets/share_playlist_dialog.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Smart share action:
/// - Owner's private playlist -> opens invite-token dialog (`SharePlaylistDialog`).
/// - Public playlist or non-owned private playlist -> copies the playlist title to clipboard.
Future<void> sharePlaylistAction(
  BuildContext context, {
  required PlaylistEntity playlist,
  required bool isOwner,
}) async {
  if (isOwner && !playlist.isPublic) {
    await SharePlaylistDialog.show(
      context,
      playlistId: playlist.id,
      playlistTitle: playlist.title,
    );
    return;
  }

  await Clipboard.setData(ClipboardData(text: playlist.title));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(context.l10n.playlistTitleCopied(playlist.title)),
      duration: const Duration(seconds: 2),
    ),
  );
}
