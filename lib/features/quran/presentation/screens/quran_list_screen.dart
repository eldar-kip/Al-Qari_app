import 'dart:async';

import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/providers/audio_player_provider.dart';
import 'package:al_qari_mobile/features/downloads/domain/entities/offline_downloads.dart';
import 'package:al_qari_mobile/features/downloads/presentation/providers/offline_downloads_provider.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:al_qari_mobile/features/quran/presentation/providers/quran_providers.dart';
import 'package:al_qari_mobile/features/quran/presentation/widgets/reader_settings_sheet.dart';
import 'package:al_qari_mobile/features/quran/presentation/widgets/surah_list_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Quran catalog screen displaying all 114 surahs with instant search, playback,
/// offline download controls, and reader settings.
class QuranListScreen extends ConsumerStatefulWidget {
  const QuranListScreen({super.key});

  @override
  ConsumerState<QuranListScreen> createState() => _QuranListScreenState();
}

class _QuranListScreenState extends ConsumerState<QuranListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SurahSummary> _filter(List<SurahSummary> items) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items
        .where((s) {
          return '${s.id}' == q ||
              s.name.toLowerCase().contains(q) ||
              s.nameArabic.contains(q);
        })
        .toList(growable: false);
  }

  Future<void> _confirmDeleteSurahDownload(String packId) async {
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
        .deleteSurahPack(packId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final settings = ref.watch(quranReaderSettingsProvider);
    final metadata = ref.watch(quranMetadataProvider).value;
    final surahsAsync = ref.watch(surahSummariesProvider);
    final offlineState = ref.watch(offlineDownloadsControllerProvider);
    final activeAudio = ref.watch(
      globalAudioControllerProvider.select((s) => (s.surahId, s.isPlaying)),
    );
    final transcriptionLang =
        metadata?.resolveTranscriptionLang(
          settings.riwayahId,
          settings.languageId,
        ) ??
        settings.languageId;

    ref.listen<QuranReaderSettings>(quranReaderSettingsProvider, (prev, next) {
      if (prev != null &&
          (prev.reciterId != next.reciterId ||
              prev.riwayahId != next.riwayahId)) {
        unawaited(
          ref
              .read(globalAudioControllerProvider.notifier)
              .switchReciterIfActive(
                riwayahId: next.riwayahId,
                reciterId: next.reciterId,
                reciterName: next.reciterId.replaceAll('_', ' '),
              ),
        );
      }
    });

    ref.listen<AsyncValue<QuranMetadata>>(quranMetadataProvider, (_, next) {
      final meta = next.value;
      if (meta != null) {
        unawaited(
          ref
              .read(quranReaderSettingsProvider.notifier)
              .reconcileWithMetadata(meta),
        );
      }
    });

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: l10n.quranSearchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: l10n.quranReaderSettings,
                onPressed: () => ReaderSettingsSheet.show(context),
                icon: const Icon(Icons.tune_rounded),
              ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              ActionChip(
                avatar: const Icon(Icons.book_outlined, size: 16),
                label: Text(settings.riwayahId.toUpperCase()),
                onPressed: () => ReaderSettingsSheet.show(context),
              ),
              const SizedBox(width: 8),
              ActionChip(
                avatar: const Icon(Icons.translate_rounded, size: 16),
                label: Text(settings.languageId.toUpperCase()),
                onPressed: () => ReaderSettingsSheet.show(context),
              ),
              const SizedBox(width: 8),
              ActionChip(
                avatar: const Icon(Icons.record_voice_over_outlined, size: 16),
                label: Text(
                  settings.reciterId.replaceAll('_', ' '),
                  overflow: TextOverflow.ellipsis,
                ),
                onPressed: () => ReaderSettingsSheet.show(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: surahsAsync.when(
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
                      const SizedBox(height: 14),
                      FilledButton(
                        onPressed: () => ref.invalidate(surahSummariesProvider),
                        child: Text(l10n.commonRetry),
                      ),
                    ],
                  ),
                ),
              );
            },
            data: (surahs) {
              final filtered = _filter(surahs);
              if (filtered.isEmpty) {
                return Center(
                  child: Text(
                    l10n.quranNoResults,
                    style: TextStyle(color: colors.textMuted),
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(quranMetadataProvider);
                  ref.invalidate(surahSummariesProvider);
                  await ref.read(surahSummariesProvider.future);
                },
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final surah = filtered[index];
                    final packId = surahOfflinePackId(
                      surahId: surah.id,
                      riwayahId: settings.riwayahId,
                      languageId: settings.languageId,
                      tafsirId: settings.tafsirId,
                      reciterId: settings.reciterId,
                    );
                    final isDownloaded = offlineState.isSurahDownloaded(
                      surahId: surah.id,
                      riwayahId: settings.riwayahId,
                      languageId: settings.languageId,
                      tafsirId: settings.tafsirId,
                      reciterId: settings.reciterId,
                    );
                    final progress = offlineState.surahProgress(
                      surahId: surah.id,
                      riwayahId: settings.riwayahId,
                      languageId: settings.languageId,
                      tafsirId: settings.tafsirId,
                      reciterId: settings.reciterId,
                    );

                    return SurahListTile(
                      key: ValueKey(surah.id),
                      surah: surah,
                      isPlaying: activeAudio.$1 == surah.id && activeAudio.$2,
                      isDownloaded: isDownloaded,
                      downloadProgress: progress,
                      onTap: () => context.push('/quran/${surah.id}'),
                      onPlayTap: () {
                        unawaited(
                          ref
                              .read(globalAudioControllerProvider.notifier)
                              .playSurah(
                                surahId: surah.id,
                                riwayahId: settings.riwayahId,
                                reciterId: settings.reciterId,
                                surahName: surah.name,
                                reciterName: settings.reciterId.replaceAll(
                                  '_',
                                  ' ',
                                ),
                              ),
                        );
                      },
                      onDownloadTap: () async {
                        final res = await ref
                            .read(offlineDownloadsControllerProvider.notifier)
                            .downloadSurah(
                              surahId: surah.id,
                              riwayahId: settings.riwayahId,
                              languageId: settings.languageId,
                              tafsirId: settings.tafsirId,
                              reciterId: settings.reciterId,
                              transcriptionLang: transcriptionLang,
                            );
                        if (!context.mounted) return;
                        switch (res) {
                          case Success():
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l10n.offlineDownloadComplete),
                              ),
                            );
                          case FailureResult(:final failure):
                            if (failure.message == 'Cancelled') return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(failure.toLocalizedMessage(l10n)),
                              ),
                            );
                        }
                      },
                      onCancelDownloadTap: () {
                        ref
                            .read(offlineDownloadsControllerProvider.notifier)
                            .cancelSurahDownload(
                              surahId: surah.id,
                              riwayahId: settings.riwayahId,
                              languageId: settings.languageId,
                              tafsirId: settings.tafsirId,
                              reciterId: settings.reciterId,
                            );
                      },
                      onDeleteDownloadTap: () =>
                          _confirmDeleteSurahDownload(packId),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
