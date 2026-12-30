import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:material_ui/material_ui.dart';

/// Compact surah catalog tile displaying number badge, localized & Arabic titles, and metadata.
class SurahListTile extends StatelessWidget {
  const SurahListTile({
    required this.surah,
    required this.onTap,
    this.onPlayTap,
    this.isPlaying = false,
    super.key,
  });

  final SurahSummary surah;
  final VoidCallback onTap;
  final VoidCallback? onPlayTap;
  final bool isPlaying;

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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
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
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 14),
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
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                surah.nameArabic,
                textDirection: TextDirection.rtl,
                style: AppTheme.quranTextStyle(
                  color: colors.textHeading,
                  fontSize: 21,
                ),
              ),
              if (onPlayTap != null) ...[
                const SizedBox(width: 4),
                IconButton(
                  tooltip: surah.name,
                  icon: Icon(
                    isPlaying
                        ? Icons.pause_circle_filled_rounded
                        : Icons.play_circle_outline_rounded,
                    color: primary,
                  ),
                  onPressed: onPlayTap,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
