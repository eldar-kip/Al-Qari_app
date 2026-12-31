import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:material_ui/material_ui.dart';

/// Compact surah catalog tile displaying number badge, localized & Arabic titles,
/// play control, and offline download / progress / checkmark button.
class SurahListTile extends StatelessWidget {
  const SurahListTile({
    required this.surah,
    required this.onTap,
    this.onPlayTap,
    this.isPlaying = false,
    this.isDownloaded = false,
    this.downloadProgress,
    this.onDownloadTap,
    this.onCancelDownloadTap,
    this.onDeleteDownloadTap,
    super.key,
  });

  final SurahSummary surah;
  final VoidCallback onTap;
  final VoidCallback? onPlayTap;
  final bool isPlaying;
  final bool isDownloaded;
  final double? downloadProgress;
  final VoidCallback? onDownloadTap;
  final VoidCallback? onCancelDownloadTap;
  final VoidCallback? onDeleteDownloadTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final primary = Theme.of(context).colorScheme.primary;
    final revLabel = surah.revelationType == RevelationType.meccan
        ? l10n.quranMeccan
        : l10n.quranMedinan;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isPlaying
              ? primary
              : colors.borderColor.withValues(alpha: 0.6),
          width: isPlaying ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: primary.withValues(alpha: 0.3)),
                ),
                child: Text(
                  '${surah.id}',
                  style: TextStyle(
                    color: primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      surah.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colors.textHeading,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$revLabel • ${l10n.quranVersesCount(surah.versesCount)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Text(
                surah.nameArabic,
                textDirection: TextDirection.rtl,
                style: AppTheme.quranTextStyle(
                  color: colors.textHeading,
                  fontSize: 19,
                ),
              ),
              if (onPlayTap != null)
                IconButton(
                  tooltip: isPlaying ? l10n.playerPause : l10n.playerPlay,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 34,
                    minHeight: 34,
                  ),
                  icon: Icon(
                    isPlaying
                        ? Icons.pause_circle_filled_rounded
                        : Icons.play_circle_outline_rounded,
                    color: primary,
                  ),
                  onPressed: onPlayTap,
                ),
              if (downloadProgress != null)
                IconButton(
                  tooltip: l10n.commonCancel,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 34,
                    minHeight: 34,
                  ),
                  onPressed: onCancelDownloadTap,
                  icon: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          value: downloadProgress! > 0
                              ? downloadProgress
                              : null,
                          strokeWidth: 2.2,
                        ),
                      ),
                      const Icon(Icons.close_rounded, size: 11),
                    ],
                  ),
                )
              else if (isDownloaded)
                IconButton(
                  tooltip: l10n.offlineDownloaded,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 34,
                    minHeight: 34,
                  ),
                  icon: Icon(
                    Icons.check_circle_rounded,
                    color: colors.accentGreen,
                  ),
                  onPressed: onDeleteDownloadTap,
                )
              else if (onDownloadTap != null)
                IconButton(
                  tooltip: l10n.offlineDownloadSurah,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 34,
                    minHeight: 34,
                  ),
                  icon: Icon(Icons.download_outlined, color: colors.textMuted),
                  onPressed: onDownloadTap,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
