import 'dart:async';

import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/audio_player/domain/entities/audio_player_state.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/providers/audio_player_provider.dart';
import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';
import 'package:al_qari_mobile/features/playlists/presentation/providers/playlist_providers.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:al_qari_mobile/features/quran/presentation/providers/quran_providers.dart';
import 'package:al_qari_mobile/features/quran/presentation/widgets/ayah_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Renders one track block inside `PlaylistDetailScreen` with subset-aware audio playback.
///
/// When [offlineSurah] is supplied, renders 100% locally with zero network calls.
class PlaylistTrackSection extends ConsumerWidget {
  const PlaylistTrackSection({
    required this.track,
    this.offlineSurah,
    this.playlistId,
    this.playlistTitle,
    this.trackIndex,
    this.queueBuilder,
    super.key,
  });

  final PlaylistTrack track;
  final UnifiedSurah? offlineSurah;
  final String? playlistId;
  final String? playlistTitle;
  final int? trackIndex;
  final List<AudioQueueItem> Function()? queueBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final primary = Theme.of(context).colorScheme.primary;
    final readerSettings = ref.watch(quranReaderSettingsProvider);

    final activeAudio = ref.watch(
      globalAudioControllerProvider.select(
        (s) => (
          s.surahId,
          s.reciterId,
          s.activeAyahNumber,
          s.isPlaying,
          s.playlistId,
          s.queueIndex,
        ),
      ),
    );

    final effectiveRiwayah = track.riwayahId.isNotEmpty
        ? track.riwayahId
        : 'hafs';
    final effectiveReciter = track.reciterId.isNotEmpty
        ? track.reciterId
        : 'abdur_rashid_sufi_qdc_64k';

    Widget buildContent(UnifiedSurah surah) {
      final displayAyahs = track.ayahs.isEmpty
          ? surah.ayahs
          : surah.ayahs
                .where((a) => track.ayahs.contains(a.number))
                .toList(growable: false);
      final allowedAyahs = track.ayahs.isEmpty
          ? null
          : List<int>.of(track.ayahs);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${surah.id}. ${surah.name}',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: colors.textHeading,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${l10n.quranReciter}: ${effectiveReciter.replaceAll('_', ' ')}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          track.isFullSurah
                              ? l10n.playlistFullSurah
                              : '${l10n.playlistAyahsLabel}: ${formatAyahRanges(track.ayahs)}',
                          style: TextStyle(color: primary, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    surah.nameArabic,
                    textDirection: TextDirection.rtl,
                    style: AppTheme.quranTextStyle(
                      color: colors.textHeading,
                      fontSize: 22,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < displayAyahs.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            AyahCard(
              key: ValueKey('pl_${surah.id}_${displayAyahs[i].number}'),
              surahId: surah.id,
              surahName: surah.name,
              ayah: displayAyahs[i],
              arabicFontSize: readerSettings.arabicFontSize,
              showTranscription: readerSettings.showTranscription,
              showTranslation: readerSettings.showTranslation,
              isSelected: false,
              isPlaying:
                  activeAudio.$1 == surah.id &&
                  activeAudio.$2 == effectiveReciter &&
                  activeAudio.$3 == displayAyahs[i].number &&
                  activeAudio.$4 &&
                  (playlistId == null ||
                      trackIndex == null ||
                      (activeAudio.$5 == playlistId &&
                          activeAudio.$6 == trackIndex)),
              onPlay: () {
                final controller = ref.read(
                  globalAudioControllerProvider.notifier,
                );
                if (playlistId != null &&
                    trackIndex != null &&
                    queueBuilder != null) {
                  final items = List<AudioQueueItem>.of(queueBuilder!());
                  final tsMap = <int, AyahTimestamp>{
                    for (final ayah in surah.ayahs)
                      if (ayah.timestamp != null) ayah.number: ayah.timestamp!,
                  };
                  if (trackIndex! >= 0 && trackIndex! < items.length) {
                    items[trackIndex!] = items[trackIndex!].copyWith(
                      surahName: surah.name,
                      timestamps: tsMap.isEmpty ? null : tsMap,
                    );
                  }
                  unawaited(
                    controller.playPlaylistQueue(
                      playlistId: playlistId!,
                      playlistTitle: playlistTitle,
                      items: items,
                      startIndex: trackIndex!,
                      startAyahNumber: displayAyahs[i].number,
                      timelineScope: PlaylistTimelineScope.track,
                    ),
                  );
                  return;
                }
                unawaited(
                  controller.playAyah(
                    surah: surah,
                    ayahNumber: displayAyahs[i].number,
                    riwayahId: effectiveRiwayah,
                    reciterId: effectiveReciter,
                    reciterName: effectiveReciter.replaceAll('_', ' '),
                    allowedAyahs: allowedAyahs,
                  ),
                );
              },
            ),
          ],
        ],
      );
    }

    if (offlineSurah != null) {
      return buildContent(offlineSurah!);
    }

    final surahAsync = ref.watch(
      playlistTrackSurahProvider(
        surahNumber: track.surahNumber,
        riwayahId: track.riwayahId,
        reciterId: track.reciterId,
        translationId: track.translationId,
        tafsirId: track.tafsirId,
      ),
    );

    return surahAsync.when(
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (err, _) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            err is AppFailure
                ? err.toLocalizedMessage(l10n)
                : l10n.errorUnknown,
            style: TextStyle(color: colors.accentRed),
          ),
        ),
      ),
      data: buildContent,
    );
  }
}
