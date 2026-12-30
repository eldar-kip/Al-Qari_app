import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/core/widgets/app_gradient_background.dart';
import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';
import 'package:al_qari_mobile/features/playlists/domain/playlist_dsl_codec.dart';
import 'package:al_qari_mobile/features/playlists/presentation/providers/playlist_providers.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:al_qari_mobile/features/quran/presentation/providers/quran_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Create or edit a playlist with multi-track Quran surah & ayah-range builder.
class PlaylistEditorScreen extends ConsumerStatefulWidget {
  const PlaylistEditorScreen({this.playlistId, super.key});

  final String? playlistId;

  @override
  ConsumerState<PlaylistEditorScreen> createState() =>
      _PlaylistEditorScreenState();
}

class _PlaylistEditorScreenState extends ConsumerState<PlaylistEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _ayahsController = TextEditingController();

  bool _isPublic = false;
  bool _isLoadingExisting = false;
  bool _isSaving = false;
  String? _error;

  final List<PlaylistTrack> _tracks = <PlaylistTrack>[];

  int _selectedSurah = 1;
  String _selectedRiwayah = 'hafs';
  String _selectedReciter = 'abdur_rashid_sufi_qdc_64k';
  String _selectedTranslation = 'ru';
  String _selectedTafsir = 'ru-tafseer-al-saddi';

  bool get _isEditMode => widget.playlistId != null;

  @override
  void initState() {
    super.initState();
    final defaults = ref.read(quranReaderSettingsProvider);
    _selectedRiwayah = defaults.riwayahId;
    _selectedReciter = defaults.reciterId;
    _selectedTranslation = defaults.languageId;
    _selectedTafsir = defaults.tafsirId;

    if (_isEditMode) {
      _loadExisting(widget.playlistId!);
    }
  }

  Future<void> _loadExisting(String id) async {
    setState(() => _isLoadingExisting = true);
    final result = await ref
        .read(playlistRepositoryProvider)
        .getPlaylist(id, forceRefresh: true);
    if (!mounted) return;

    setState(() {
      _isLoadingExisting = false;
      switch (result) {
        case Success(:final data):
          _titleController.text = data.title;
          _isPublic = data.isPublic;
          _tracks
            ..clear()
            ..addAll(data.tracks);
        case FailureResult(:final failure):
          _error = failure.toLocalizedMessage(context.l10n);
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _ayahsController.dispose();
    super.dispose();
  }

  void _addTrack() {
    final parsedAyahs = PlaylistDslCodec.parseAyahRanges(_ayahsController.text);
    setState(() {
      _error = null;
      _tracks.add(
        PlaylistTrack(
          surahNumber: _selectedSurah,
          riwayahId: _selectedRiwayah,
          reciterId: _selectedReciter,
          translationId: _selectedTranslation,
          tafsirId: _selectedTafsir,
          ayahs: parsedAyahs,
        ),
      );
      _ayahsController.clear();
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_tracks.isEmpty) {
      setState(() => _error = context.l10n.playlistNeedTrack);
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    final actions = ref.read(playlistActionsControllerProvider.notifier);
    try {
      if (_isEditMode) {
        final result = await actions.updatePlaylist(
          playlistId: widget.playlistId!,
          title: _titleController.text.trim(),
          tracks: _tracks,
          isPublic: _isPublic,
        );
        if (!mounted) return;

        switch (result) {
          case Success():
            final target = '/playlists/${widget.playlistId}';
            if (context.canPop()) {
              context.pushReplacement(target);
            } else {
              context.go(target);
            }
          case FailureResult(:final failure):
            setState(() => _error = failure.toLocalizedMessage(context.l10n));
        }
      } else {
        final result = await actions.createPlaylist(
          title: _titleController.text.trim(),
          tracks: _tracks,
          isPublic: _isPublic,
        );
        if (!mounted) return;

        switch (result) {
          case Success(:final data):
            ref.invalidate(playlistDetailProvider(data));
            final target = '/playlists/$data';
            if (context.canPop()) {
              context.pushReplacement(target);
            } else {
              context.go(target);
            }
          case FailureResult(:final failure):
            setState(() => _error = failure.toLocalizedMessage(context.l10n));
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = context.l10n.errorUnknown);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final metadata = ref.watch(quranMetadataProvider).value;
    final surahs = ref.watch(surahSummariesProvider).value ?? const [];

    final riwayahs = metadata?.riwayahList ?? const <RiwayahInfo>[];
    final currentRiwayah = metadata?.riwayahs[_selectedRiwayah];
    final reciters = currentRiwayah?.reciters ?? const <ReciterInfo>[];
    final translations = metadata?.translations ?? const <String>[];
    final tafsirs = metadata?.tafsirs ?? const <String>[];

    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(_isEditMode ? l10n.playlistEdit : l10n.playlistCreate),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton(
                onPressed: _isSaving || _isLoadingExisting ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.commonSave),
              ),
            ),
          ],
        ),
        body: _isLoadingExisting
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    if (_error != null) ...[
                      Card(
                        color: colors.accentRed.withValues(alpha: 0.14),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            _error!,
                            style: TextStyle(color: colors.accentRed),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _titleController,
                              maxLength: 32,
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
                              subtitle: Text(
                                l10n.playlistMakePublicDesc,
                                style: TextStyle(
                                  color: colors.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                              value: _isPublic,
                              onChanged: (v) => setState(() => _isPublic = v),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l10n.playlistAddTrack,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: colors.textHeading,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 14),
                            DropdownButtonFormField<int>(
                              initialValue: _selectedSurah,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: l10n.playlistSelectSurah,
                              ),
                              items: List<DropdownMenuItem<int>>.generate(114, (
                                idx,
                              ) {
                                final num = idx + 1;
                                final match = surahs.where((s) => s.id == num);
                                final label = match.isNotEmpty
                                    ? '$num. ${match.first.name}'
                                    : '${l10n.playlistSelectSurah} $num';
                                return DropdownMenuItem<int>(
                                  value: num,
                                  child: Text(
                                    label,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _selectedSurah = v);
                                }
                              },
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _ayahsController,
                              decoration: InputDecoration(
                                labelText: l10n.playlistAyahsLabel,
                                hintText: l10n.playlistAyahsHint,
                              ),
                            ),
                            if (riwayahs.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              DropdownButtonFormField<String>(
                                initialValue:
                                    riwayahs.any(
                                      (r) => r.id == _selectedRiwayah,
                                    )
                                    ? _selectedRiwayah
                                    : riwayahs.first.id,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: l10n.quranRiwayah,
                                ),
                                items: riwayahs
                                    .map(
                                      (r) => DropdownMenuItem<String>(
                                        value: r.id,
                                        child: Text(r.displayName),
                                      ),
                                    )
                                    .toList(growable: false),
                                onChanged: (v) {
                                  if (v == null) return;
                                  setState(() {
                                    _selectedRiwayah = v;
                                    final nextReciters =
                                        metadata?.riwayahs[v]?.reciters ??
                                        const [];
                                    if (nextReciters.isNotEmpty &&
                                        !nextReciters.any(
                                          (r) => r.id == _selectedReciter,
                                        )) {
                                      _selectedReciter = nextReciters.first.id;
                                    }
                                  });
                                },
                              ),
                            ],
                            if (reciters.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              DropdownButtonFormField<String>(
                                initialValue:
                                    reciters.any(
                                      (r) => r.id == _selectedReciter,
                                    )
                                    ? _selectedReciter
                                    : reciters.first.id,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: l10n.quranReciter,
                                ),
                                items: reciters
                                    .map(
                                      (r) => DropdownMenuItem<String>(
                                        value: r.id,
                                        child: Text(
                                          '${r.displayName} (${r.bitrate})',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(growable: false),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() => _selectedReciter = v);
                                  }
                                },
                              ),
                            ],
                            if (translations.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              DropdownButtonFormField<String>(
                                initialValue:
                                    translations.contains(_selectedTranslation)
                                    ? _selectedTranslation
                                    : translations.first,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: l10n.quranTranslation,
                                ),
                                items: translations
                                    .map(
                                      (t) => DropdownMenuItem<String>(
                                        value: t,
                                        child: Text(t.toUpperCase()),
                                      ),
                                    )
                                    .toList(growable: false),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() => _selectedTranslation = v);
                                  }
                                },
                              ),
                            ],
                            if (tafsirs.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              DropdownButtonFormField<String>(
                                initialValue: tafsirs.contains(_selectedTafsir)
                                    ? _selectedTafsir
                                    : tafsirs.first,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: l10n.quranTafsir,
                                ),
                                items: tafsirs
                                    .map(
                                      (t) => DropdownMenuItem<String>(
                                        value: t,
                                        child: Text(
                                          t.replaceAll('-', ' '),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(growable: false),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() => _selectedTafsir = v);
                                  }
                                },
                              ),
                            ],
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              onPressed: _addTrack,
                              icon: const Icon(Icons.add_rounded),
                              label: Text(l10n.playlistAddTrack),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${l10n.playlistTracksHeader} (${_tracks.length})',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colors.textHeading,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_tracks.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            l10n.playlistEmptyTracks,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: colors.textMuted),
                          ),
                        ),
                      )
                    else
                      for (var i = 0; i < _tracks.length; i++) ...[
                        if (i > 0) const SizedBox(height: 8),
                        Card(
                          key: ValueKey(
                            'ed_track_${_tracks[i].surahNumber}_$i',
                          ),
                          child: ListTile(
                            title: Text(
                              '${l10n.playlistSelectSurah} ${_tracks[i].surahNumber}',
                              style: TextStyle(
                                color: colors.textHeading,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${_tracks[i].isFullSurah ? l10n.playlistFullSurah : formatAyahRanges(_tracks[i].ayahs)} • ${_tracks[i].reciterId.replaceAll('_', ' ')}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.textMuted,
                                fontSize: 12,
                              ),
                            ),
                            trailing: IconButton(
                              tooltip: l10n.commonDelete,
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                color: colors.accentRed,
                              ),
                              onPressed: () =>
                                  setState(() => _tracks.removeAt(i)),
                            ),
                          ),
                        ),
                      ],
                  ],
                ),
              ),
      ),
    );
  }
}
