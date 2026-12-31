import 'dart:convert';

import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/network/dio_client.dart';
import 'package:al_qari_mobile/core/storage/cache_service.dart';
import 'package:al_qari_mobile/core/storage/shared_prefs_provider.dart';
import 'package:al_qari_mobile/core/theme/app_settings_provider.dart';
import 'package:al_qari_mobile/features/quran/data/datasources/quran_remote_datasource.dart';
import 'package:al_qari_mobile/features/quran/data/repositories/quran_repository_impl.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:al_qari_mobile/features/quran/domain/repositories/quran_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'quran_providers.g.dart';

const _keyReaderSettings = 'alqari_reader_settings';
const _keyLastRead = 'alqari_last_read';

@Riverpod(keepAlive: true)
QuranRemoteDataSource quranRemoteDataSource(Ref ref) {
  return DioQuranRemoteDataSource(ref.watch(dioProvider));
}

@Riverpod(keepAlive: true)
QuranRepository quranRepository(Ref ref) {
  return QuranRepositoryImpl(
    remoteDataSource: ref.watch(quranRemoteDataSourceProvider),
    cacheService: ref.watch(cacheServiceProvider),
  );
}

@Riverpod(keepAlive: true)
Future<QuranMetadata> quranMetadata(Ref ref) async {
  final result = await ref.watch(quranRepositoryProvider).getMetadata();
  return switch (result) {
    Success(:final data) => data,
    FailureResult(:final failure) => throw failure,
  };
}

/// Persistent user preferences for riwayah, reciter, translation, tafsir, and font size.
@Riverpod(keepAlive: true)
class QuranReaderSettingsNotifier extends _$QuranReaderSettingsNotifier {
  @override
  QuranReaderSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_keyReaderSettings);
    if (raw != null && raw.isNotEmpty) {
      try {
        final map = jsonDecode(raw);
        if (map is Map<String, Object?>) {
          return QuranReaderSettings(
            riwayahId: (map['riwayahId'] as String?) ?? 'hafs',
            reciterId:
                (map['reciterId'] as String?) ?? 'abdur_rashid_sufi_qdc_64k',
            languageId:
                (map['languageId'] as String?) ??
                ref.read(appLocaleProvider).languageCode,
            tafsirId: (map['tafsirId'] as String?) ?? 'ru-tafseer-al-saddi',
            arabicFontSize: (map['arabicFontSize'] as num?)?.toDouble() ?? 28,
            showTranscription: (map['showTranscription'] as bool?) ?? true,
            showTranslation: (map['showTranslation'] as bool?) ?? true,
          );
        }
      } catch (_) {
        // Fallback to defaults if stored settings are corrupted.
      }
    }

    return QuranReaderSettings(
      languageId: ref.read(appLocaleProvider).languageCode,
    );
  }

  /// Ensures stored choices exist inside loaded [metadata] (auto-corrects invalid defaults).
  Future<void> reconcileWithMetadata(QuranMetadata metadata) async {
    var next = state;

    if (metadata.riwayahs.isNotEmpty &&
        !metadata.riwayahs.containsKey(next.riwayahId)) {
      next = next.copyWith(riwayahId: metadata.riwayahs.keys.first);
    }

    final riwayah = metadata.riwayahs[next.riwayahId];
    if (riwayah != null && riwayah.reciters.isNotEmpty) {
      final hasReciter = riwayah.reciters.any((r) => r.id == next.reciterId);
      if (!hasReciter) {
        next = next.copyWith(reciterId: riwayah.reciters.first.id);
      }
    }

    if (metadata.translations.isNotEmpty &&
        !metadata.translations.contains(next.languageId)) {
      final fallback = metadata.translations.contains('en')
          ? 'en'
          : metadata.translations.first;
      next = next.copyWith(languageId: fallback);
    }

    if (metadata.tafsirs.isNotEmpty &&
        !metadata.tafsirs.contains(next.tafsirId)) {
      next = next.copyWith(tafsirId: metadata.tafsirs.first);
    }

    if (next != state) {
      await _persist(next);
    }
  }

  Future<void> setRiwayah(String riwayahId, QuranMetadata? metadata) async {
    var next = state.copyWith(riwayahId: riwayahId);
    final riwayah = metadata?.riwayahs[riwayahId];
    if (riwayah != null && riwayah.reciters.isNotEmpty) {
      final valid = riwayah.reciters.any((r) => r.id == next.reciterId);
      if (!valid) {
        next = next.copyWith(reciterId: riwayah.reciters.first.id);
      }
    }
    await _persist(next);
  }

  Future<void> setReciter(String reciterId) =>
      _persist(state.copyWith(reciterId: reciterId));

  Future<void> setLanguage(String languageId) =>
      _persist(state.copyWith(languageId: languageId));

  Future<void> setTafsir(String tafsirId) =>
      _persist(state.copyWith(tafsirId: tafsirId));

  Future<void> setArabicFontSize(double size) =>
      _persist(state.copyWith(arabicFontSize: size.clamp(20, 46)));

  Future<void> setShowTranscription(bool value) =>
      _persist(state.copyWith(showTranscription: value));

  Future<void> setShowTranslation(bool value) =>
      _persist(state.copyWith(showTranslation: value));

  Future<void> _persist(QuranReaderSettings next) async {
    state = next;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(
      _keyReaderSettings,
      jsonEncode(<String, Object?>{
        'riwayahId': next.riwayahId,
        'reciterId': next.reciterId,
        'languageId': next.languageId,
        'tafsirId': next.tafsirId,
        'arabicFontSize': next.arabicFontSize,
        'showTranscription': next.showTranscription,
        'showTranslation': next.showTranslation,
      }),
    );
  }
}

/// Fetches the lightweight 114-surah list for the active riwayah + language.
@riverpod
Future<List<SurahSummary>> surahSummaries(Ref ref) async {
  final settings = ref.watch(quranReaderSettingsProvider);
  final result = await ref
      .watch(quranRepositoryProvider)
      .getSurahSummaries(
        riwayahId: settings.riwayahId,
        langId: settings.languageId,
      );
  return switch (result) {
    Success(:final data) => data,
    FailureResult(:final failure) => throw failure,
  };
}

/// Fetches full consolidated surah content for [surahId] using active reader settings.
@riverpod
Future<UnifiedSurah> unifiedSurah(Ref ref, int surahId) async {
  final settings = ref.watch(quranReaderSettingsProvider);
  final metadata = ref.watch(quranMetadataProvider).value;
  final transcriptionLang =
      metadata?.resolveTranscriptionLang(
        settings.riwayahId,
        settings.languageId,
      ) ??
      settings.languageId;

  final result = await ref
      .watch(quranRepositoryProvider)
      .getUnifiedSurah(
        surahId: surahId,
        riwayahId: settings.riwayahId,
        langId: settings.languageId,
        tafsirId: settings.tafsirId,
        transcriptionLang: transcriptionLang,
        reciterId: settings.reciterId,
      );

  return switch (result) {
    Success(:final data) => data,
    FailureResult(:final failure) => throw failure,
  };
}

/// Persists and exposes the user's last reading position across sessions.
/// Returns `null` on fresh launch before the user has opened any surah.
@Riverpod(keepAlive: true)
class LastReadNotifier extends _$LastReadNotifier {
  @override
  LastReadProgress? build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_keyLastRead);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is Map<String, Object?>) {
        return LastReadProgress(
          surahId: (map['surahId'] as int?) ?? 1,
          surahName: (map['surahName'] as String?) ?? 'Al-Fatihah',
          verseNumber: (map['verseNumber'] as int?) ?? 1,
          totalVerses: (map['totalVerses'] as int?) ?? 7,
          riwayahId: (map['riwayahId'] as String?) ?? 'hafs',
          languageId: (map['languageId'] as String?) ?? 'ru',
          tafsirId: (map['tafsirId'] as String?) ?? 'ru-tafseer-al-saddi',
          reciterId:
              (map['reciterId'] as String?) ?? 'abdur_rashid_sufi_qdc_64k',
        );
      }
    } catch (_) {
      // Ignore malformed stored state.
    }
    return null;
  }

  Future<void> save(LastReadProgress progress) async {
    final current = state;
    if (current != null &&
        current.surahId == progress.surahId &&
        current.verseNumber == progress.verseNumber &&
        current.surahName == progress.surahName) {
      return;
    }
    state = progress;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(
      _keyLastRead,
      jsonEncode(<String, Object?>{
        'surahId': progress.surahId,
        'surahName': progress.surahName,
        'verseNumber': progress.verseNumber,
        'totalVerses': progress.totalVerses,
        'riwayahId': progress.riwayahId,
        'languageId': progress.languageId,
        'tafsirId': progress.tafsirId,
        'reciterId': progress.reciterId,
      }),
    );
  }
}
