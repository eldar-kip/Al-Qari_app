import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/home/presentation/providers/home_providers.dart';
import 'package:al_qari_mobile/features/home/presentation/widgets/last_read_card.dart';
import 'package:al_qari_mobile/features/home/presentation/widgets/quote_card.dart';
import 'package:al_qari_mobile/features/home/presentation/widgets/surah_of_day_card.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:al_qari_mobile/features/quran/presentation/providers/quran_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Main Home dashboard featuring Continue Reading, Surah of the Day, and Daily Quotes.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(surahOfDayProvider);
    ref.invalidate(dailyQuotesProvider);
    await Future.wait([
      ref
          .read(surahOfDayProvider.future)
          .catchError(
            (_) => const SurahOfDayData(
              surahId: 1,
              title: '',
              arabicName: '',
              firstVerse: '',
            ),
          ),
      ref
          .read(dailyQuotesProvider.future)
          .catchError((_) => const <QuranQuote>[]),
    ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final primary = Theme.of(context).colorScheme.primary;
    final lastRead = ref.watch(lastReadProvider);
    final surahOfDayAsync = ref.watch(surahOfDayProvider);
    final quotesAsync = ref.watch(dailyQuotesProvider);

    return RefreshIndicator(
      onRefresh: () => _refresh(ref),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (lastRead != null) ...[
            LastReadCard(
              progress: lastRead,
              onContinue: () => context.push(
                '/quran/${lastRead.surahId}?verse=${lastRead.verseNumber}',
              ),
            ),
            const SizedBox(height: 16),
          ],
          surahOfDayAsync.when(
            loading: () => const _LoadingCard(height: 168),
            error: (err, _) => _SectionErrorCard(
              message: err is AppFailure
                  ? err.toLocalizedMessage(l10n)
                  : l10n.errorUnknown,
              onRetry: () => ref.invalidate(surahOfDayProvider),
            ),
            data: (data) => SurahOfDayCard(
              data: data,
              onOpen: () => context.push('/quran/${data.surahId}'),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.homeQuotesTitle,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: primary, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          quotesAsync.when(
            loading: () => const Column(
              children: [
                _LoadingCard(height: 132),
                SizedBox(height: 12),
                _LoadingCard(height: 132),
              ],
            ),
            error: (err, _) => _SectionErrorCard(
              message: err is AppFailure
                  ? err.toLocalizedMessage(l10n)
                  : l10n.errorUnknown,
              onRetry: () => ref.invalidate(dailyQuotesProvider),
            ),
            data: (quotes) {
              if (quotes.isEmpty) {
                return Text(
                  l10n.errorNotFound,
                  style: TextStyle(color: colors.textMuted),
                );
              }
              return Column(
                children: [
                  for (var i = 0; i < quotes.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    QuoteCard(key: ValueKey(quotes[i].id), quote: quotes[i]),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SizedBox(
        height: height,
        child: const Center(
          child: SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      ),
    );
  }
}

class _SectionErrorCard extends StatelessWidget {
  const _SectionErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.textMuted),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: onRetry,
              child: Text(context.l10n.commonRetry),
            ),
          ],
        ),
      ),
    );
  }
}
