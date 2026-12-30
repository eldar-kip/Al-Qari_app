import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';
import 'package:al_qari_mobile/features/playlists/presentation/providers/playlist_providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

/// Dialog allowing a playlist owner to generate and copy/share a timed invite token.
class SharePlaylistDialog extends ConsumerStatefulWidget {
  const SharePlaylistDialog({
    required this.playlistId,
    required this.playlistTitle,
    super.key,
  });

  final String playlistId;
  final String playlistTitle;

  static Future<void> show(
    BuildContext context, {
    required String playlistId,
    required String playlistTitle,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => SharePlaylistDialog(
        playlistId: playlistId,
        playlistTitle: playlistTitle,
      ),
    );
  }

  @override
  ConsumerState<SharePlaylistDialog> createState() =>
      _SharePlaylistDialogState();
}

class _SharePlaylistDialogState extends ConsumerState<SharePlaylistDialog> {
  PlaylistRole _role = PlaylistRole.viewer;
  int _expiresInHours = 24;
  bool _isGenerating = false;
  String? _generatedToken;
  String? _error;

  Future<void> _generate() async {
    setState(() {
      _isGenerating = true;
      _error = null;
    });

    final result = await ref
        .read(playlistActionsControllerProvider.notifier)
        .generateShareToken(
          playlistId: widget.playlistId,
          role: _role,
          expiresInHours: _expiresInHours,
        );

    if (!mounted) return;
    setState(() {
      _isGenerating = false;
      switch (result) {
        case Success(:final data):
          _generatedToken = data;
        case FailureResult(:final failure):
          _error = failure.toLocalizedMessage(context.l10n);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;

    return AlertDialog(
      title: Text(l10n.playlistShareTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.playlistShareRole,
            style: TextStyle(color: colors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 6),
          SegmentedButton<PlaylistRole>(
            segments: [
              ButtonSegment<PlaylistRole>(
                value: PlaylistRole.viewer,
                label: Text(l10n.playlistRoleViewer),
              ),
              ButtonSegment<PlaylistRole>(
                value: PlaylistRole.editor,
                label: Text(l10n.playlistRoleEditor),
              ),
            ],
            selected: {_role},
            onSelectionChanged: (sel) => setState(() => _role = sel.first),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.playlistShareExpires,
            style: TextStyle(color: colors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 6),
          SegmentedButton<int>(
            segments: [
              ButtonSegment<int>(
                value: 24,
                label: Text(l10n.playlistShareHours(24)),
              ),
              ButtonSegment<int>(
                value: 72,
                label: Text(l10n.playlistShareHours(72)),
              ),
              ButtonSegment<int>(
                value: 168,
                label: Text(l10n.playlistShareHours(168)),
              ),
            ],
            selected: {_expiresInHours},
            onSelectionChanged: (sel) =>
                setState(() => _expiresInHours = sel.first),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(color: colors.accentRed, fontSize: 13),
            ),
          ],
          if (_generatedToken != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surfaceHoverColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colors.borderColor.withValues(alpha: 0.6),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.playlistShareTokenReady,
                    style: TextStyle(
                      color: colors.accentGreen,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    _generatedToken!,
                    style: TextStyle(
                      color: colors.textHeading,
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        if (_generatedToken != null) ...[
          IconButton(
            tooltip: l10n.commonCopied,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: _generatedToken!));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(l10n.commonCopied)));
            },
            icon: const Icon(Icons.copy_rounded),
          ),
          FilledButton.icon(
            onPressed: () => SharePlus.instance.share(
              ShareParams(
                text: '${widget.playlistTitle}\nToken: $_generatedToken',
              ),
            ),
            icon: const Icon(Icons.share_rounded, size: 18),
            label: Text(l10n.commonShare),
          ),
        ] else
          FilledButton(
            onPressed: _isGenerating ? null : _generate,
            child: _isGenerating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.playlistShareGenerate),
          ),
      ],
    );
  }
}
