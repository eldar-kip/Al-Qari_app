import 'dart:async';

import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/router/app_routes.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/core/widgets/app_gradient_background.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/providers/audio_player_provider.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/widgets/global_mini_player.dart';
import 'package:al_qari_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:al_qari_mobile/features/downloads/domain/entities/offline_downloads.dart';
import 'package:al_qari_mobile/features/downloads/presentation/providers/offline_downloads_provider.dart';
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
/// expandable tafsir, scroll-aware last-read tracking, exact ayah auto-scroll,
/// ayah multi-selection, and offline bundle mode ([offlinePackId]).
class SurahReaderScreen extends ConsumerStatefulWidget {
  const SurahReaderScreen({
    required this.surahId,
    this.initialVerse,
    this.offlinePackId,
    super.key,
  });

  final int surahId;
  final int? initialVerse;
  final String? offlinePackId;

  @override
  ConsumerState<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends ConsumerState<SurahReaderScreen> {
  final ScrollController _scrollController = ScrollController();
  final Set<int> _selectedAyahs = <int>{};
  final Map<int, BuildContext> _mountedAyahContexts = <int, BuildContext>{};

  int? _lastSavedVerse;
  int? _highlightedVerse;
  bool _didRecordInitialLoad = false;
  bool _didScrollToInitialVerse = false;

  bool get _isOfflineMode => widget.offlinePackId != null;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleAyah(int ayahNumber) {
    setState(() {
      if (!_selectedAyahs.remove(ayahNumber)) {
        _selectedAyahs.add(ayahNumber);
      }
    });
  }

  void _onAyahMount(int ayahNumber, BuildContext ctx) {
    _mountedAyahContexts[ayahNumber] = ctx;
  }

  void _onAyahUnmount(int ayahNumber, BuildContext ctx) {
    if (identical(_mountedAyahContexts[ayahNumber], ctx)) {
      _mountedAyahContexts.remove(ayahNumber);
    }
  }

  void _recordLastRead(
    UnifiedSurah surah,
    int verseNumber, {
    String? riwayahId,
    String? languageId,
    String? tafsirId,
    String? reciterId,
  }) {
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
              riwayahId: riwayahId ?? settings.riwayahId,
              languageId: languageId ?? settings.languageId,
              tafsirId: tafsirId ?? settings.tafsirId,
              reciterId: reciterId ?? settings.reciterId,
            ),
          ),
    );
  }

  void _handleInitialSurahReady(
    UnifiedSurah surah, {
    String? riwayahId,
    String? languageId,
    String? tafsirId,
    String? reciterId,
  }) {
    if (_didRecordInitialLoad) return;
    _didRecordInitialLoad = true;
    final targetVerse = widget.initialVerse != null
        ? widget.initialVerse!.clamp(1, surah.versesCount)
        : 1;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _recordLastRead(
        surah,
        targetVerse,
        riwayahId: riwayahId,
        languageId: languageId,
        tafsirId: tafsirId,
        reciterId: reciterId,
      );
      if (targetVerse > 1 && !_didScrollToInitialVerse) {
        unawaited(_scrollToInitialVerse(targetVerse));
      }
    });
  }

  Future<void> _scrollToInitialVerse(int targetVerse) async {
    _didScrollToInitialVerse = true;
    if (mounted) {
      setState(() => _highlightedVerse = targetVerse);
    }

    for (var attempt = 0; attempt < 8; attempt++) {
      if (!mounted || !_scrollController.hasClients) return;

      final targetCtx = _mountedAyahContexts[targetVerse];
      if (targetCtx != null && targetCtx.mounted) {
        await Scrollable.ensureVisible(
          targetCtx,
          alignment: 0.06,
          duration: const Duration(milliseconds: 220),
        );
        return;
      }

      final pos = _scrollController.position;
      double nextOffset;
      if (_mountedAyahContexts.isEmpty) {
        nextOffset = (targetVerse - 1) * 260.0;
      } else {
        final entries = <({int number, double height})>[];
        for (final entry in _mountedAyahContexts.entries) {
          final ctx = entry.value;
          if (!ctx.mounted) continue;
          final ro = ctx.findRenderObject();
          if (ro is RenderBox && ro.hasSize) {
            entries.add((number: entry.key, height: ro.size.height + 12));
          }
        }
        if (entries.isEmpty) {
          nextOffset = (targetVerse - 1) * 260.0;
        } else {
          entries.sort((a, b) => a.number.compareTo(b.number));
          final avgHeight =
              entries.fold<double>(0, (sum, e) => sum + e.height) /
              entries.length;
          final midNumber = entries[entries.length ~/ 2].number;
          nextOffset =
              _scrollController.offset + (targetVerse - midNumber) * avgHeight;
        }
      }

      final clamped = nextOffset.clamp(0.0, pos.maxScrollExtent);
      if ((clamped - _scrollController.offset).abs() < 1.0 &&
          _mountedAyahContexts.isNotEmpty) {
        break;
      }
      _scrollController.jumpTo(clamped);
      await WidgetsBinding.instance.endOfFrame;
    }
  }

  void _updateVisibleLastRead(
    UnifiedSurah surah, {
    String? riwayahId,
    String? languageId,
    String? tafsirId,
    String? reciterId,
  }) {
    if (_mountedAyahContexts.isEmpty) return;
    const viewportTopThreshold = 56.0;
    int? bestVisibleAyah;
    double bestDistance = double.infinity;

    for (final entry in _mountedAyahContexts.entries) {
      final ctx = entry.value;
      if (!ctx.mounted) continue;
      final ro = ctx.findRenderObject();
      if (ro is! RenderBox || !ro.hasSize) continue;
      final topY = ro.localToGlobal(Offset.zero).dy;
      final bottomY = topY + ro.size.height;
      if (bottomY <= viewportTopThreshold) continue;

      final distance = (topY - viewportTopThreshold).abs();
      if (distance < bestDistance) {
        bestDistance = distance;
        bestVisibleAyah = entry.key;
      }
    }

    if (bestVisibleAyah != null) {
      _recordLastRead(
        surah,
        bestVisibleAyah,
        riwayahId: riwayahId,
        languageId: languageId,
        tafsirId: tafsirId,
        reciterId: reciterId,
      );
    }
  }

  Future<void> _confirmDeleteOfflinePack(String packId) async {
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
    if (mounted && _isOfflineMode) {
      final router = GoRouter.maybeOf(context);
      if (router != null && router.canPop()) {
        router.pop();
      } else {
        context.go(AppRoutes.downloads);
      }
    }
  }

  Widget _buildSurahList(
    BuildContext context, {
    required UnifiedSurah surah,
    required QuranReaderSettings settings,
    required String effectiveRiwayah,
    required String effectiveReciter,
    required String? effectiveLanguage,
    required String? effectiveTafsir,
    required (int?, int?, bool, bool) activeAudio,
  }) {
    _handleInitialSurahReady(
      surah,
      riwayahId: effectiveRiwayah,
      languageId: effectiveLanguage,
      tafsirId: effectiveTafsir,
      reciterId: effectiveReciter,
    );

    return NotificationListener<ScrollEndNotification>(
      onNotification: (_) {
        _updateVisibleLastRead(
          surah,
          riwayahId: effectiveRiwayah,
          languageId: effectiveLanguage,
          tafsirId: effectiveTafsir,
          reciterId: effectiveReciter,
        );
        return false;
      },
      child: ListView.separated(
        controller: _scrollController,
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

          return _TrackedAyahItem(
            key: ValueKey('track_${surah.id}:${ayah.number}'),
            ayahNumber: ayah.number,
            onMount: _onAyahMount,
            onUnmount: _onAyahUnmount,
            child: AyahCard(
              key: ValueKey('${surah.id}:${ayah.number}'),
              surahId: surah.id,
              surahName: surah.name,
              ayah: ayah,
              arabicFontSize: settings.arabicFontSize,
              showTranscription: settings.showTranscription,
              showTranslation: settings.showTranslation,
              isSelected: _selectedAyahs.contains(ayah.number),
              isPlaying: isAyahPlaying,
              isHighlighted: _highlightedVerse == ayah.number,
              onTapCard: () {
                if (_highlightedVerse != null) {
                  setState(() => _highlightedVerse = null);
                }
                _recordLastRead(
                  surah,
                  ayah.number,
                  riwayahId: effectiveRiwayah,
                  languageId: effectiveLanguage,
                  tafsirId: effectiveTafsir,
                  reciterId: effectiveReciter,
                );
              },
              onToggleSelect: _isOfflineMode
                  ? null
                  : () {
                      _recordLastRead(
                        surah,
                        ayah.number,
                        riwayahId: effectiveRiwayah,
                        languageId: effectiveLanguage,
                        tafsirId: effectiveTafsir,
                        reciterId: effectiveReciter,
                      );
                      _toggleAyah(ayah.number);
                    },
              onPlay: () {
                _recordLastRead(
                  surah,
                  ayah.number,
                  riwayahId: effectiveRiwayah,
                  languageId: effectiveLanguage,
                  tafsirId: effectiveTafsir,
                  reciterId: effectiveReciter,
                );
                unawaited(
                  ref
                      .read(globalAudioControllerProvider.notifier)
                      .playAyah(
                        surah: surah,
                        ayahNumber: ayah.number,
                        riwayahId: effectiveRiwayah,
                        reciterId: effectiveReciter,
                        reciterName: effectiveReciter.replaceAll('_', ' '),
                      ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final settings = ref.watch(quranReaderSettingsProvider);
    final offlineState = ref.watch(offlineDownloadsControllerProvider);
    final activeAudio = ref.watch(
      globalAudioControllerProvider.select(
        (s) => (s.surahId, s.activeAyahNumber, s.isPlaying, s.hasTrack),
      ),
    );

    if (_isOfflineMode) {
      final pack = offlineState.surahsByPackId[widget.offlinePackId!];
      final title = pack != null
          ? '${pack.surah.id}. ${pack.surah.name}'
          : l10n.navDownloads;

      return AppGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(title),
            actions: [
              if (pack != null)
                IconButton(
                  tooltip: l10n.downloadsDeleteSurahTitle,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: colors.accentRed,
                  ),
                  onPressed: () => _confirmDeleteOfflinePack(pack.packId),
                ),
              IconButton(
                tooltip: l10n.quranReaderSettings,
                icon: const Icon(Icons.tune_rounded),
                onPressed: () =>
                    ReaderSettingsSheet.show(context, offlineDisplayOnly: true),
              ),
            ],
          ),
          body: pack == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.errorNotFound,
                      style: TextStyle(color: colors.textMuted),
                    ),
                  ),
                )
              : _buildSurahList(
                  context,
                  surah: pack.surah,
                  settings: settings,
                  effectiveRiwayah: pack.riwayahId,
                  effectiveReciter: pack.reciterId,
                  effectiveLanguage: pack.languageId,
                  effectiveTafsir: pack.tafsirId,
                  activeAudio: activeAudio,
                ),
          bottomNavigationBar: const GlobalMiniPlayer(),
        ),
      );
    }

    final metadata = ref.watch(quranMetadataProvider).value;
    final transcriptionLang =
        metadata?.resolveTranscriptionLang(
          settings.riwayahId,
          settings.languageId,
        ) ??
        settings.languageId;
    final surahAsync = ref.watch(unifiedSurahProvider(widget.surahId));
    final packId = surahOfflinePackId(
      surahId: widget.surahId,
      riwayahId: settings.riwayahId,
      languageId: settings.languageId,
      tafsirId: settings.tafsirId,
      reciterId: settings.reciterId,
    );
    final isDownloaded = offlineState.isSurahDownloaded(
      surahId: widget.surahId,
      riwayahId: settings.riwayahId,
      languageId: settings.languageId,
      tafsirId: settings.tafsirId,
      reciterId: settings.reciterId,
    );
    final downloadProgress = offlineState.surahProgress(
      surahId: widget.surahId,
      riwayahId: settings.riwayahId,
      languageId: settings.languageId,
      tafsirId: settings.tafsirId,
      reciterId: settings.reciterId,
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
                      .read(offlineDownloadsControllerProvider.notifier)
                      .cancelSurahDownload(
                        surahId: widget.surahId,
                        riwayahId: settings.riwayahId,
                        languageId: settings.languageId,
                        tafsirId: settings.tafsirId,
                        reciterId: settings.reciterId,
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
                tooltip: l10n.offlineDownloaded,
                icon: Icon(
                  Icons.check_circle_rounded,
                  color: colors.accentGreen,
                ),
                onPressed: () => _confirmDeleteOfflinePack(packId),
              )
            else
              IconButton(
                tooltip: l10n.offlineDownloadSurah,
                icon: const Icon(Icons.download_outlined),
                onPressed: () async {
                  final res = await ref
                      .read(offlineDownloadsControllerProvider.notifier)
                      .downloadSurah(
                        surahId: widget.surahId,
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
                        SnackBar(content: Text(l10n.offlineDownloadComplete)),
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
          data: (surah) => _buildSurahList(
            context,
            surah: surah,
            settings: settings,
            effectiveRiwayah: settings.riwayahId,
            effectiveReciter: settings.reciterId,
            effectiveLanguage: settings.languageId,
            effectiveTafsir: settings.tafsirId,
            activeAudio: activeAudio,
          ),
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

class _TrackedAyahItem extends StatefulWidget {
  const _TrackedAyahItem({
    required this.ayahNumber,
    required this.onMount,
    required this.onUnmount,
    required this.child,
    super.key,
  });

  final int ayahNumber;
  final void Function(int ayahNumber, BuildContext context) onMount;
  final void Function(int ayahNumber, BuildContext context) onUnmount;
  final Widget child;

  @override
  State<_TrackedAyahItem> createState() => _TrackedAyahItemState();
}

class _TrackedAyahItemState extends State<_TrackedAyahItem> {
  @override
  void initState() {
    super.initState();
    widget.onMount(widget.ayahNumber, context);
  }

  @override
  void didUpdateWidget(covariant _TrackedAyahItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ayahNumber != widget.ayahNumber) {
      oldWidget.onUnmount(oldWidget.ayahNumber, context);
    }
    widget.onMount(widget.ayahNumber, context);
  }

  @override
  void dispose() {
    widget.onUnmount(widget.ayahNumber, context);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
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
