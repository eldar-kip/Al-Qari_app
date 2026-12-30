import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:material_ui/material_ui.dart';

/// Displays a single inspirational quote card on the Home dashboard.
class QuoteCard extends StatelessWidget {
  const QuoteCard({required this.quote, super.key});

  final QuranQuote quote;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final primary = Theme.of(context).colorScheme.primary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.format_quote_rounded, color: primary, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    quote.title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: colors.textHeading,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              quote.body,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.textBase, height: 1.55),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                '— ${quote.source}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.textMuted,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
