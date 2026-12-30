import 'dart:async';

import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/router/app_routes.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/core/widgets/app_gradient_background.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/providers/audio_player_provider.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/widgets/global_mini_player.dart';
import 'package:al_qari_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:al_qari_mobile/features/playlists/presentation/widgets/quick_save_playlist_dialog.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:al_qari_mobile/features/quran/presentation/providers/quran_providers.dart';
import 'package:al_qari_mobile/features/quran/presentation/widgets/ayah_card.dart';
import 'package:al_qari_mobile/features/quran/presentation/widgets/reader_settings_sheet.dart';
import 'package:al_qari_mobile/features/quran/presentation/widgets/surah_header_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Virtualized Surah reader with Arabic RTL script, transcription, translation,
/// expandable tafsir, last-read tracking, and ayah multi-selection.
class SurahReaderScreen extends ConsumerStatefulWidget {
  const SurahReaderScreen({
    required this.surahId,
    this.initialVerse,
    super.key,
  });

  final int surahId;
  final int? initialVerse;

  @override
  ConsumerState<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends ConsumerState<SurahReaderScreen> {
  final Set<int> _selectedAyahs = <int>{};
  int? _lastSavedVerse;

  void _toggleAyah(int ayahNumber) {
    setState(() {
      if (!_selectedAyahs.remove(ayahNumber)) {
        _selectedAyahs.add(ayahNumber);
      }
    });
  }

  void _recordLastRead(UnifiedSurah surah, int verseNumber) {
    if (_lastSavedVerse == verseNumber) return;
    _lastSavedVerse = verseNumber;
    final settings = ref.read(quranReaderSettingsProvider);
    unawaited(
      ref
          .read(lastReadProvider.notifier)
          .save(
            LastReadProgress(
              surahId: surah.id,
              surahName: surah.name,
              verseNumber: verseNumber,
              totalVerses: surah.versesCount,
              riwayahId: settings.riwayahId,
              languageId: settings.languageId,
              tafsirId: settings.tafsirId,
              reciterId: settings.reciterId,
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final settings = ref.watch(quranReaderSettingsProvider);
    final surahAsync = ref.watch(unifiedSurahProvider(widget.surahId));
    final activeAudio = ref.watch(
      globalAudioControllerProvider.select(
        (s) => (s.surahId, s.activeAyahNumber, s.isPlaying, s.hasTrack),
      ),
    );
    final downloadsState = ref.watch(audioDownloadsControllerProvider);
    final isDownloaded = downloadsState.isDownloaded(
      riwayahId: settings.riwayahId,
      reciterId: settings.reciterId,
      surahId: widget.surahId,
    );
    final downloadProgress = downloadsState.downloadProgress(
      riwayahId: settings.riwayahId,
      reciterId: settings.reciterId,
      surahId: widget.surahId,
    );

    final title = surahAsync.value != null
        ? '${surahAsync.value!.id}. ${surahAsync.value!.name}'
        : '${l10n.navQuran} ${widget.surahId}';

    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(title),
          actions: [
            if (downloadProgress != null)
              IconButton(
                tooltip: l10n.commonCancel,
                onPressed: () {
                  ref
                      .read(audioDownloadsControllerProvider.notifier)
                      .cancelDownload(
                        riwayahId: settings.riwayahId,
                        reciterId: settings.reciterId,
                        surahId: widget.surahId,
                      );
                },
                icon: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        value: downloadProgress > 0 ? downloadProgress : null,
                        strokeWidth: 2.4,
                      ),
                    ),
                    const Icon(Icons.close_rounded, size: 12),
                  ],
                ),
              )
            else if (isDownloaded)
              IconButton(
                tooltip: l10n.offlineDeleteAudio,
                icon: Icon(
                  Icons.download_done_rounded,
                  color: colors.accentGreen,
                ),
                onPressed: () async {
                  await ref
                      .read(audioDownloadsControllerProvider.notifier)
                      .deleteSurah(
                        riwayahId: settings.riwayahId,
                        reciterId: settings.reciterId,
                        surahId: widget.surahId,
                      );
                },
              )
            else
              IconButton(
                tooltip: l10n.offlineDownloadSurah,
                icon: const Icon(Icons.download_outlined),
                onPressed: () async {
                  final res = await ref
                      .read(audioDownloadsControllerProvider.notifier)
                      .downloadSurah(
                        riwayahId: settings.riwayahId,
                        reciterId: settings.reciterId,
                        surahId: widget.surahId,
                      );
                  if (!context.mounted) return;
                  switch (res) {
                    case Success():
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.offlineDownloadComplete)),
                      );
                    case FailureResult(:final failure):
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(failure.toLocalizedMessage(l10n)),
                        ),
                      );
                  }
                },
              ),
            IconButton(
              tooltip: l10n.quranReaderSettings,
              icon: const Icon(Icons.tune_rounded),
              onPressed: () => ReaderSettingsSheet.show(context),
            ),
          ],
        ),
        body: surahAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) {
            final message = err is AppFailure
                ? err.toLocalizedMessage(l10n)
                : l10n.errorUnknown;
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.textMuted),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () =>
                          ref.invalidate(unifiedSurahProvider(widget.surahId)),
                      child: Text(l10n.commonRetry),
                    ),
                  ],
                ),
              ),
            );
          },
          data: (surah) {
            return ListView.separated(
              padding: EdgeInsets.fromLTRB(
                16,
                8,
                16,
                (_selectedAyahs.isNotEmpty || activeAudio.$4) ? 104 : 28,
              ),
              itemCount: surah.ayahs.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return SurahHeaderCard(surah: surah);
                }

                final ayah = surah.ayahs[index - 1];
                final isAyahPlaying =
                    activeAudio.$1 == surah.id &&
                    activeAudio.$2 == ayah.number &&
                    activeAudio.$3;

                return AyahCard(
                  key: ValueKey('${surah.id}:${ayah.number}'),
                  surahId: surah.id,
                  surahName: surah.name,
                  ayah: ayah,
                  arabicFontSize: settings.arabicFontSize,
                  showTranscription: settings.showTranscription,
                  showTranslation: settings.showTranslation,
                  isSelected: _selectedAyahs.contains(ayah.number),
                  isPlaying: isAyahPlaying,
                  onTapCard: () => _recordLastRead(surah, ayah.number),
                  onToggleSelect: () {
                    _recordLastRead(surah, ayah.number);
                    _toggleAyah(ayah.number);
                  },
                  onPlay: () {
                    _recordLastRead(surah, ayah.number);
                    unawaited(
                      ref
                          .read(globalAudioControllerProvider.notifier)
                          .playAyah(
                            surah: surah,
                            ayahNumber: ayah.number,
                            riwayahId: settings.riwayahId,
                            reciterId: settings.reciterId,
                            reciterName: settings.reciterId.replaceAll(
                              '_',
                              ' ',
                            ),
                          ),
                    );
                  },
                );
              },
            );
          },
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GlobalMiniPlayer(),
            if (_selectedAyahs.isNotEmpty)
              _SelectionActionBar(
                count: _selectedAyahs.length,
                rangeText: formatAyahRanges(_selectedAyahs),
                onClear: () => setState(_selectedAyahs.clear),
                onQuickSave: () async {
                  final session = ref.read(authSessionProvider);
                  if (session == null) {
                    unawaited(context.push(AppRoutes.login));
                    return;
                  }
                  final surah = surahAsync.value;
                  if (surah == null) return;

                  final createdId = await QuickSavePlaylistDialog.show(
                    context,
                    surahId: surah.id,
                    surahName: surah.name,
                    selectedAyahs: _selectedAyahs.toList(growable: false),
                    settings: settings,
                  );
                  if (createdId != null && context.mounted) {
                    setState(_selectedAyahs.clear);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.playlistQuickSaveSuccess)),
                    );
                    unawaited(context.push('/playlists/$createdId'));
                  }
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _SelectionActionBar extends StatelessWidget {
  const _SelectionActionBar({
    required this.count,
    required this.rangeText,
    required this.onClear,
    required this.onQuickSave,
  });

  final int count;
  final String rangeText;
  final VoidCallback onClear;
  final VoidCallback onQuickSave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: colors.surfaceColor,
          border: Border(
            top: BorderSide(color: colors.borderColor.withValues(alpha: 0.7)),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.quranSelectedCount(count),
                    style: TextStyle(
                      color: colors.textHeading,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    rangeText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: colors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
            TextButton(onPressed: onClear, child: Text(l10n.commonClear)),
            const SizedBox(width: 6),
            FilledButton.icon(
              onPressed: onQuickSave,
              icon: const Icon(Icons.playlist_add_rounded, size: 18),
              label: Text(l10n.commonSave),
            ),
          ],
        ),
      ),
    );
  }
}
