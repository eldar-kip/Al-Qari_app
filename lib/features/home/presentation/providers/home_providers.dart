import 'dart:math';

import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/theme/app_settings_provider.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:al_qari_mobile/features/quran/presentation/providers/quran_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_providers.g.dart';

/// View data for the Home screen's "Surah of the Day" card.
final class SurahOfDayData {
  const SurahOfDayData({
    required this.surahId,
    required this.title,
    required this.arabicName,
    required this.firstVerse,
  });

  final int surahId;
  final String title;
  final String arabicName;
  final String firstVerse;
}

/// Computes a deterministic surah number (1..114) for the given calendar day.
int dailySurahIdForDate(DateTime date) {
  final seed = date.year * 10000 + date.month * 100 + date.day;
  return Random(seed).nextInt(114) + 1;
}

@riverpod
Future<SurahOfDayData> surahOfDay(Ref ref) async {
  final lang = ref.watch(appLocaleProvider).languageCode;
  final repo = ref.watch(quranRepositoryProvider);
  final surahId = dailySurahIdForDate(DateTime.now());

  final result = await repo.getSurahPreview(surahId: surahId, langId: lang);

  return switch (result) {
    Success(:final data) => SurahOfDayData(
      surahId: data.surahId,
      title: '${data.title} (${data.surahId})',
      arabicName: data.arabicName,
      firstVerse: data.firstVerse,
    ),
    FailureResult(:final failure) => throw failure,
  };
}

@riverpod
Future<List<QuranQuote>> dailyQuotes(Ref ref) async {
  final lang = ref.watch(appLocaleProvider).languageCode;
  final repo = ref.watch(quranRepositoryProvider);
  final result = await repo.getQuotes(lang);

  return switch (result) {
    Success(:final data) => _pickTwoQuotes(data, DateTime.now()),
    FailureResult(:final failure) => throw failure,
  };
}

List<QuranQuote> _pickTwoQuotes(List<QuranQuote> quotes, DateTime date) {
  if (quotes.length <= 2) return quotes;
  final seed = date.year * 10000 + date.month * 100 + date.day;
  final copy = List<QuranQuote>.of(quotes)..shuffle(Random(seed));
  return copy.take(2).toList(growable: false);
}
