import 'dart:async';

import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/providers/audio_player_provider.dart';
import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';
import 'package:al_qari_mobile/features/playlists/presentation/providers/playlist_providers.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:al_qari_mobile/features/quran/presentation/providers/quran_providers.dart';
import 'package:al_qari_mobile/features/quran/presentation/widgets/ayah_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Renders one track block inside `PlaylistDetailScreen` with subset-aware audio playback.
class PlaylistTrackSection extends ConsumerWidget {
  const PlaylistTrackSection({required this.track, super.key});

  final PlaylistTrack track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final primary = Theme.of(context).colorScheme.primary;
    final readerSettings = ref.watch(quranReaderSettingsProvider);

    final surahAsync = ref.watch(
      playlistTrackSurahProvider(
        surahNumber: track.surahNumber,
        riwayahId: track.riwayahId,
        reciterId: track.reciterId,
        translationId: track.translationId,
        tafsirId: track.tafsirId,
      ),
    );
    final activeAudio = ref.watch(
      globalAudioControllerProvider.select(
        (s) => (s.surahId, s.reciterId, s.activeAyahNumber, s.isPlaying),
      ),
    );

    final effectiveRiwayah = track.riwayahId.isNotEmpty
        ? track.riwayahId
        : 'hafs';
    final effectiveReciter = track.reciterId.isNotEmpty
        ? track.reciterId
        : 'abdur_rashid_sufi_qdc_64k';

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
      data: (surah) {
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
                    activeAudio.$4,
                onToggleSelect: () {},
                onPlay: () {
                  unawaited(
                    ref
                        .read(globalAudioControllerProvider.notifier)
                        .playAyah(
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
      },
    );
  }
}
