import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/audio_player/domain/entities/audio_player_state.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/providers/audio_player_provider.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/widgets/full_audio_player_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Persistent compact audio bar anchored above bottom navigation / reader footer.
class GlobalMiniPlayer extends ConsumerWidget {
  const GlobalMiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(globalAudioControllerProvider);
    if (!state.hasTrack) return const SizedBox.shrink();

    final l10n = context.l10n;
    final colors = context.appColors;
    final primary = Theme.of(context).colorScheme.primary;
    final controller = ref.read(globalAudioControllerProvider.notifier);

    final isWholePlaylist =
        state.timelineScope == PlaylistTimelineScope.wholePlaylist &&
        (state.playlistTitle?.isNotEmpty ?? false);
    final titleText = isWholePlaylist ? state.playlistTitle! : state.surahName;
    final trackLabel = state.hasQueue
        ? '${state.surahName} (${state.queueIndex + 1}/${state.queue.length})'
        : state.surahName;
    final subtitle = state.status == AudioStatus.error
        ? (state.errorMessage ?? l10n.playerAudioError)
        : isWholePlaylist
        ? (state.activeAyahNumber != null
              ? '$trackLabel • ${l10n.playerAyahLabel(state.activeAyahNumber!)} • ${state.reciterName}'
              : '$trackLabel • ${state.reciterName}')
        : (state.activeAyahNumber != null
              ? '${l10n.playerAyahLabel(state.activeAyahNumber!)} • ${state.reciterName}'
              : state.reciterName);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Material(
        color: colors.surfaceColor,
        elevation: 6,
        shadowColor: Colors.black38,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: colors.borderColor.withValues(alpha: 0.75)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => FullAudioPlayerSheet.show(context),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearProgressIndicator(
                value: state.isLoading ? null : state.progress,
                minHeight: 3,
                backgroundColor: colors.borderColor.withValues(alpha: 0.35),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: state.isPlaying
                          ? l10n.playerPause
                          : l10n.playerPlay,
                      visualDensity: VisualDensity.compact,
                      onPressed: state.isLoading
                          ? null
                          : controller.togglePlayPause,
                      icon: state.isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              state.isPlaying
                                  ? Icons.pause_circle_filled_rounded
                                  : Icons.play_circle_filled_rounded,
                              color: primary,
                              size: 32,
                            ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            titleText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: colors.textHeading,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: state.status == AudioStatus.error
                                  ? colors.accentRed
                                  : colors.textMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      formatPlaybackTime(state.effectivePosition),
                      style: TextStyle(
                        color: colors.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.playerClose,
                      visualDensity: VisualDensity.compact,
                      onPressed: controller.stopAndClear,
                      icon: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
