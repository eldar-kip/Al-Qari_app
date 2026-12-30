import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:material_ui/material_ui.dart';

/// Home dashboard widget showing last reading progress with quick resume CTA.
class LastReadCard extends StatelessWidget {
  const LastReadCard({
    required this.progress,
    required this.onContinue,
    super.key,
  });

  final LastReadProgress progress;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final primary = Theme.of(context).colorScheme.primary;
    final percent = progress.progressPercent;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.auto_stories_rounded, color: primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.homeLastReadTitle,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: colors.textHeading,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Text(
                        l10n.homeLastReadSubtitle,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    progress.surahName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(color: primary, fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  '${progress.surahId}:${progress.verseNumber}  •  $percent%',
                  style: TextStyle(
                    color: colors.textMuted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: percent / 100,
                minHeight: 7,
                backgroundColor: colors.borderColor.withValues(alpha: 0.45),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onContinue,
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(l10n.homeLastReadContinue),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
