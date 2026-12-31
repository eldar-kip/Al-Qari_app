import 'package:al_qari_mobile/app.dart';
import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/storage/shared_prefs_provider.dart';
import 'package:al_qari_mobile/features/audio_player/domain/repositories/audio_cache_repository.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/providers/audio_player_provider.dart';
import 'package:al_qari_mobile/features/downloads/domain/entities/offline_downloads.dart';
import 'package:al_qari_mobile/features/downloads/domain/repositories/offline_downloads_repository.dart';
import 'package:al_qari_mobile/features/downloads/presentation/providers/offline_downloads_provider.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:al_qari_mobile/features/quran/domain/repositories/quran_repository.dart';
import 'package:al_qari_mobile/features/quran/presentation/providers/quran_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/audio_player/fake_audio_engine.dart';

class _MockQuranRepository extends Mock implements QuranRepository {}

class _MockAudioCacheRepository extends Mock implements AudioCacheRepository {}

class _MockOfflineDownloadsRepository extends Mock
    implements OfflineDownloadsRepository {}

void main() {
  testWidgets(
    'AlQariApp hides LastRead on first launch, navigates 4 tabs, and toggles settings',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final mockQuranRepo = _MockQuranRepository();
      final mockAudioCache = _MockAudioCacheRepository();
      final mockOfflineRepo = _MockOfflineDownloadsRepository();
      final fakeAudioEngine = FakeAudioEngine();
      addTearDown(fakeAudioEngine.dispose);

      when(() => mockAudioCache.listDownloadedKeys())
          .thenAnswer((_) async => const <String>{});
      when(() => mockAudioCache.getTotalBytes()).thenAnswer((_) async => 0);
      when(() => mockOfflineRepo.listDownloadedSurahs())
          .thenAnswer((_) async => const <DownloadedSurahPack>[]);
      when(() => mockOfflineRepo.listDownloadedPlaylists())
          .thenAnswer((_) async => const <DownloadedPlaylistPack>[]);
      when(() => mockOfflineRepo.getTotalBytes()).thenAnswer((_) async => 0);

      when(
        () => mockQuranRepo.getSurahPreview(
          surahId: any(named: 'surahId'),
          langId: any(named: 'langId'),
          riwayahId: any(named: 'riwayahId'),
        ),
      ).thenAnswer(
        (_) async => const Success((
          surahId: 1,
          title: 'Аль-Фатиха',
          arabicName: 'الفاتحة',
          firstVerse: 'Во имя Аллаха, Милостивого, Милосердного!',
        )),
      );
      when(() => mockQuranRepo.getQuotes(any())).thenAnswer(
        (_) async => const Success([
          QuranQuote(
            id: 1,
            title: 'Знание',
            body: 'Стремитесь к знаниям.',
            source: 'Al-Qari',
          ),
        ]),
      );
      when(() => mockQuranRepo.getMetadata()).thenAnswer(
        (_) async => const Success(
          QuranMetadata(
            translations: ['ru', 'en'],
            tafsirs: ['ru-tafseer-al-saddi'],
            riwayahs: {
              'hafs': RiwayahInfo(
                id: 'hafs',
                reciters: [
                  ReciterInfo(name: 'abdur_rashid_sufi_qdc', bitrate: '64k'),
                ],
                transcriptions: ['ru', 'en'],
              ),
            },
          ),
        ),
      );
      when(
        () => mockQuranRepo.getSurahSummaries(
          riwayahId: any(named: 'riwayahId'),
          langId: any(named: 'langId'),
        ),
      ).thenAnswer(
        (_) async => const Success([
          SurahSummary(
            id: 1,
            name: 'Аль-Фатиха',
            nameArabic: 'الفاتحة',
            revelationType: RevelationType.meccan,
            versesCount: 7,
          ),
        ]),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            quranRepositoryProvider.overrideWithValue(mockQuranRepo),
            audioEngineProvider.overrideWithValue(fakeAudioEngine),
            audioCacheRepositoryProvider.overrideWithValue(mockAudioCache),
            offlineDownloadsRepositoryProvider.overrideWithValue(
              mockOfflineRepo,
            ),
          ],
          child: const AlQariApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Al-Qari'), findsOneWidget);
      expect(find.text('Продолжи чтение!'), findsNothing);
      expect(find.text('Главная'), findsWidgets);
      expect(find.text('Коран'), findsOneWidget);
      expect(find.text('Плейлисты'), findsOneWidget);
      expect(find.text('Скачанное'), findsOneWidget);
      expect(find.text('Форум'), findsNothing);

      // Switch to Quran tab and verify surah catalog renders.
      await tester.tap(find.text('Коран'));
      await tester.pumpAndSettle();
      expect(find.text('Аль-Фатиха'), findsOneWidget);

      // Open Settings screen.
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Настройки'), findsOneWidget);

      // Switch locale to English.
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);

      // Switch theme to Light.
      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      expect(prefs.getString('alqari_theme_mode'), 'light');
      expect(prefs.getString('alqari_locale'), 'en');
    },
  );
}
