import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:material_ui/material_ui.dart';

/// Decorative header rendered at the top of a surah (title, revelation type, Audhubillah/Bismillah).
class SurahHeaderCard extends StatelessWidget {
  const SurahHeaderCard({required this.surah, super.key});

  static const _audhubillah = 'أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ';
  static const _bismillah = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';

  final UnifiedSurah surah;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final primary = Theme.of(context).colorScheme.primary;
    final revLabel = surah.revelationType == RevelationType.meccan
        ? l10n.quranMeccan
        : l10n.quranMedinan;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        child: Column(
          children: [
            Text(
              surah.nameArabic,
              textDirection: TextDirection.rtl,
              style: AppTheme.quranTextStyle(color: primary, fontSize: 32),
            ),
            const SizedBox(height: 4),
            Text(
              '${surah.id}. ${surah.name}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: colors.textHeading,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '$revLabel • ${l10n.quranVersesCount(surah.versesCount)}',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.textMuted),
            ),
            if (surah.showAudhubillah || surah.showBismillah) ...[
              const Divider(height: 28),
              Text(
                surah.showAudhubillah ? _audhubillah : _bismillah,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: AppTheme.quranTextStyle(
                  color: colors.textHeading,
                  fontSize: 24,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
