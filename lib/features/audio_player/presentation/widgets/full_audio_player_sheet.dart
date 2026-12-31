import 'dart:async';

import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/audio_player/domain/entities/audio_player_state.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/providers/audio_player_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Expanded modal BottomSheet audio player with scrubber, ayah stepping, speed, and Hifz repeat.
class FullAudioPlayerSheet extends ConsumerStatefulWidget {
  const FullAudioPlayerSheet({super.key});

  static const List<double> _speeds = [0.75, 1.0, 1.25, 1.5];

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const FullAudioPlayerSheet(),
    );
  }

  @override
  ConsumerState<FullAudioPlayerSheet> createState() =>
      _FullAudioPlayerSheetState();
}

class _FullAudioPlayerSheetState extends ConsumerState<FullAudioPlayerSheet> {
  double? _dragProgress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final primary = Theme.of(context).colorScheme.primary;
    final state = ref.watch(globalAudioControllerProvider);
    final controller = ref.read(globalAudioControllerProvider.notifier);

    final canScrub = state.effectiveDuration.inMilliseconds > 0;
    final displayProgress = canScrub
        ? (_dragProgress ?? state.progress).clamp(0.0, 1.0)
        : 0.0;
    final displayPosition = canScrub && _dragProgress != null
        ? Duration(
            milliseconds:
                (state.effectiveDuration.inMilliseconds * displayProgress)
                    .round(),
          )
        : state.effectivePosition;

    final hasTimestamps = state.orderedPlayableAyahs.isNotEmpty;
    final isWholePlaylist =
        state.timelineScope == PlaylistTimelineScope.wholePlaylist &&
        (state.playlistTitle?.isNotEmpty ?? false);
    final titleText = isWholePlaylist ? state.playlistTitle! : state.surahName;
    final trackLabel = state.hasQueue
        ? '${state.surahName} (${state.queueIndex + 1}/${state.queue.length})'
        : state.surahName;
    final subtitleText = isWholePlaylist
        ? (state.activeAyahNumber != null
              ? '$trackLabel • ${l10n.playerAyahLabel(state.activeAyahNumber!)} • ${state.reciterName}'
              : '$trackLabel • ${state.reciterName}')
        : (state.activeAyahNumber != null
              ? '${l10n.playerAyahLabel(state.activeAyahNumber!)} • ${state.reciterName}'
              : state.reciterName);
    final repeatInfo = switch (state.repeatMode) {
      AudioRepeatMode.none => (
        Icons.repeat_rounded,
        l10n.playerRepeatOff,
        false,
      ),
      AudioRepeatMode.ayah => (
        Icons.repeat_one_rounded,
        l10n.playerRepeatAyah,
        true,
      ),
      AudioRepeatMode.surah => (
        Icons.repeat_on_rounded,
        l10n.playerRepeatSurah,
        true,
      ),
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.graphic_eq_rounded, color: primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titleText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: colors.textHeading,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitleText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: colors.textMuted, fontSize: 13),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.playerClose,
                onPressed: () {
                  controller.stopAndClear();
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          if (state.status == AudioStatus.error) ...[
            const SizedBox(height: 12),
            Text(
              state.errorMessage ?? l10n.playerAudioError,
              style: TextStyle(color: colors.accentRed, fontSize: 13),
            ),
          ],
          const SizedBox(height: 20),
          Slider(
            value: displayProgress,
            onChanged: canScrub
                ? (ratio) => setState(() => _dragProgress = ratio)
                : null,
            onChangeEnd: canScrub
                ? (ratio) {
                    setState(() => _dragProgress = null);
                    unawaited(controller.seekToProgress(ratio));
                  }
                : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formatPlaybackTime(displayPosition),
                  style: TextStyle(color: colors.textMuted, fontSize: 12),
                ),
                Text(
                  formatPlaybackTime(state.effectiveDuration),
                  style: TextStyle(color: colors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                tooltip: repeatInfo.$2,
                onPressed: controller.cycleRepeatMode,
                icon: Icon(
                  repeatInfo.$1,
                  color: repeatInfo.$3 ? primary : colors.textMuted,
                ),
              ),
              IconButton(
                tooltip: l10n.playerPreviousAyah,
                iconSize: 32,
                onPressed: (hasTimestamps || state.hasPreviousTrack)
                    ? controller.seekToPreviousAyah
                    : null,
                icon: const Icon(Icons.skip_previous_rounded),
              ),
              SizedBox(
                width: 60,
                height: 60,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    shape: const CircleBorder(),
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: state.isLoading
                      ? null
                      : controller.togglePlayPause,
                  child: state.isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : Icon(
                          state.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 34,
                        ),
                ),
              ),
              IconButton(
                tooltip: l10n.playerNextAyah,
                iconSize: 32,
                onPressed: (hasTimestamps || state.hasNextTrack)
                    ? controller.seekToNextAyah
                    : null,
                icon: const Icon(Icons.skip_next_rounded),
              ),
              PopupMenuButton<double>(
                tooltip: l10n.playerSpeed,
                onSelected: controller.setSpeed,
                itemBuilder: (_) => FullAudioPlayerSheet._speeds
                    .map(
                      (s) =>
                          PopupMenuItem<double>(value: s, child: Text('${s}x')),
                    )
                    .toList(growable: false),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceHoverColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: colors.borderColor.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Text(
                    '${state.speed}x',
                    style: TextStyle(
                      color: colors.textHeading,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
