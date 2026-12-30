import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';
import 'package:al_qari_mobile/features/playlists/presentation/providers/playlist_providers.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Quick-save dialog triggered from `SurahReaderScreen` when ayahs are selected.
class QuickSavePlaylistDialog extends ConsumerStatefulWidget {
  const QuickSavePlaylistDialog({
    required this.surahId,
    required this.surahName,
    required this.selectedAyahs,
    required this.settings,
    super.key,
  });

  final int surahId;
  final String surahName;
  final List<int> selectedAyahs;
  final QuranReaderSettings settings;

  static Future<String?> show(
    BuildContext context, {
    required int surahId,
    required String surahName,
    required List<int> selectedAyahs,
    required QuranReaderSettings settings,
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => QuickSavePlaylistDialog(
        surahId: surahId,
        surahName: surahName,
        selectedAyahs: selectedAyahs,
        settings: settings,
      ),
    );
  }

  @override
  ConsumerState<QuickSavePlaylistDialog> createState() =>
      _QuickSavePlaylistDialogState();
}

class _QuickSavePlaylistDialogState
    extends ConsumerState<QuickSavePlaylistDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  bool _isPublic = false;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final initial = widget.surahName.length > 32
        ? widget.surahName.substring(0, 32)
        : widget.surahName;
    _titleController = TextEditingController(text: initial);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });

    final sortedAyahs = List<int>.of(widget.selectedAyahs)..sort();
    final track = PlaylistTrack(
      surahNumber: widget.surahId,
      riwayahId: widget.settings.riwayahId,
      reciterId: widget.settings.reciterId,
      translationId: widget.settings.languageId,
      tafsirId: widget.settings.tafsirId,
      ayahs: sortedAyahs,
    );

    try {
      final result = await ref
          .read(playlistActionsControllerProvider.notifier)
          .createPlaylist(
            title: _titleController.text.trim(),
            tracks: [track],
            isPublic: _isPublic,
          );

      if (!mounted) return;
      switch (result) {
        case Success(:final data):
          Navigator.of(context).pop(data);
        case FailureResult(:final failure):
          setState(() {
            _isSaving = false;
            _error = failure.toLocalizedMessage(context.l10n);
          });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _error = context.l10n.errorUnknown;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;

    return AlertDialog(
      title: Text(l10n.playlistQuickSaveTitle),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${widget.surahName} (${formatAyahRanges(widget.selectedAyahs)})',
              style: TextStyle(color: colors.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _titleController,
              maxLength: 32,
              enabled: !_isSaving,
              decoration: InputDecoration(
                labelText: l10n.playlistTitleLabel,
                hintText: l10n.playlistTitleHint,
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? l10n.playlistTitleRequired
                  : null,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.playlistMakePublic),
              value: _isPublic,
              onChanged: _isSaving
                  ? null
                  : (v) => setState(() => _isPublic = v),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: colors.accentRed, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.commonSave),
        ),
      ],
    );
  }
}
