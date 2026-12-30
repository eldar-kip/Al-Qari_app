import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/home/presentation/providers/home_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Home dashboard card highlighting the daily recommended surah.
class SurahOfDayCard extends StatelessWidget {
  const SurahOfDayCard({required this.data, required this.onOpen, super.key});

  final SurahOfDayData data;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final primary = Theme.of(context).colorScheme.primary;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.homeSurahOfDayTitle,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: primary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Text(
                        l10n.homeSurahOfDaySubtitle,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.textMuted),
                      ),
                    ],
                  ),
                  Text(
                    data.arabicName,
                    textDirection: TextDirection.rtl,
                    style: AppTheme.quranTextStyle(
                      color: colors.textHeading,
                      fontSize: 24,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                data.title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: colors.textHeading,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (data.firstVerse.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  data.firstVerse,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.textBase, height: 1.5),
                ),
              ],
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  '${l10n.homeOpenSurah} →',
                  style: TextStyle(
                    color: primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
