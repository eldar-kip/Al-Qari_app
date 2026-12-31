import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/l10n/generated/app_localizations.dart';
import 'package:al_qari_mobile/core/router/app_routes.dart';
import 'package:al_qari_mobile/core/storage/shared_prefs_provider.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/audio_player/domain/repositories/audio_cache_repository.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/providers/audio_player_provider.dart';
import 'package:al_qari_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:al_qari_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:al_qari_mobile/features/downloads/domain/entities/offline_downloads.dart';
import 'package:al_qari_mobile/features/downloads/domain/repositories/offline_downloads_repository.dart';
import 'package:al_qari_mobile/features/downloads/presentation/providers/offline_downloads_provider.dart';
import 'package:al_qari_mobile/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:al_qari_mobile/features/playlists/presentation/providers/playlist_providers.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:al_qari_mobile/features/quran/domain/repositories/quran_repository.dart';
import 'package:al_qari_mobile/features/quran/presentation/providers/quran_providers.dart';
import 'package:al_qari_mobile/features/quran/presentation/screens/surah_reader_screen.dart';
import 'package:al_qari_mobile/features/quran/presentation/widgets/reader_settings_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../audio_player/fake_audio_engine.dart';

class _MockQuranRepository extends Mock implements QuranRepository {}

class _MockAudioCacheRepository extends Mock implements AudioCacheRepository {}

class _MockOfflineDownloadsRepository extends Mock
    implements OfflineDownloadsRepository {}

class _MockPlaylistRepository extends Mock implements PlaylistRepository {}

_MockOfflineDownloadsRepository _emptyOfflineRepo() {
  final mock = _MockOfflineDownloadsRepository();
  when(() => mock.listDownloadedSurahs())
      .thenAnswer((_) async => const <DownloadedSurahPack>[]);
  when(() => mock.listDownloadedPlaylists())
      .thenAnswer((_) async => const <DownloadedPlaylistPack>[]);
  when(() => mock.getTotalBytes()).thenAnswer((_) async => 0);
  return mock;
}

void main() {
  testWidgets(
    'SurahReaderScreen displays ayahs, expands tafsir, and selects ayahs',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final repo = _MockQuranRepository();
      final audioCache = _MockAudioCacheRepository();
      final offlineRepo = _emptyOfflineRepo();
      final fakeEngine = FakeAudioEngine();
      addTearDown(fakeEngine.dispose);

      when(() => audioCache.listDownloadedKeys())
          .thenAnswer((_) async => const <String>{});
      when(
        () => audioCache.getLocalFilePath(
          riwayahId: any(named: 'riwayahId'),
          reciterId: any(named: 'reciterId'),
          surahId: any(named: 'surahId'),
        ),
      ).thenAnswer((_) async => null);

      when(
        () => repo.getAudioUrl(
          riwayahId: any(named: 'riwayahId'),
          reciterId: any(named: 'reciterId'),
          surahId: 1,
        ),
      ).thenAnswer((_) async => const Success('https://s3.example/001.mp3'));

      when(() => repo.getMetadata()).thenAnswer(
        (_) async => const Success(
          QuranMetadata(
            translations: ['ru'],
            tafsirs: ['ru-tafseer-al-saddi'],
            riwayahs: {},
          ),
        ),
      );
      when(
        () => repo.getUnifiedSurah(
          surahId: 1,
          riwayahId: any(named: 'riwayahId'),
          langId: any(named: 'langId'),
          tafsirId: any(named: 'tafsirId'),
          transcriptionLang: any(named: 'transcriptionLang'),
          reciterId: any(named: 'reciterId'),
        ),
      ).thenAnswer(
        (_) async => const Success(
          UnifiedSurah(
            id: 1,
            name: 'Аль-Фатиха',
            nameArabic: 'الفاتحة',
            revelationType: RevelationType.meccan,
            versesCount: 2,
            ayahs: [
              UnifiedAyah(
                number: 1,
                arabic: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                translation: 'Во имя Аллаха, Милостивого, Милосердного!',
                transcription: 'Бисмилляхи-р-Рахмани-р-Рахим',
                tafsir: 'Подробное толкование первого аята.',
              ),
              UnifiedAyah(
                number: 2,
                arabic: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
                translation: 'Хвала Аллаху, Господу миров.',
                transcription: 'Альхамду лилляхи Раббиль-алямин',
                tafsir: 'Толкование второго аята.',
              ),
            ],
          ),
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            quranRepositoryProvider.overrideWithValue(repo),
            audioEngineProvider.overrideWithValue(fakeEngine),
            audioCacheRepositoryProvider.overrideWithValue(audioCache),
            offlineDownloadsRepositoryProvider.overrideWithValue(offlineRepo),
          ],
          child: MaterialApp(
            theme: AppTheme.dark,
            locale: const Locale('ru'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const SurahReaderScreen(surahId: 1),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1. Аль-Фатиха'), findsWidgets);
      expect(
        find.text('Во имя Аллаха, Милостивого, Милосердного!'),
        findsOneWidget,
      );
      expect(find.text('Подробное толкование первого аята.'), findsNothing);

      // Expand tafsir on first ayah.
      await tester.tap(find.byIcon(Icons.menu_book_outlined).first);
      await tester.pumpAndSettle();
      expect(find.text('Подробное толкование первого аята.'), findsOneWidget);

      // Select first ayah, then scroll to second ayah and select it -> shows "Выбрано: 2" and "1-2".
      await tester.tap(
        find.byIcon(Icons.check_box_outline_blank_rounded).first,
      );
      await tester.pumpAndSettle();

      final secondCheckbox = find.byIcon(Icons.check_box_outline_blank_rounded);
      await tester.scrollUntilVisible(
        secondCheckbox,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(secondCheckbox.first);
      await tester.pumpAndSettle();

      expect(find.text('Выбрано: 2'), findsOneWidget);
      expect(find.text('1-2'), findsOneWidget);
    },
  );

  testWidgets(
    'QuickSavePlaylistDialog closes and navigates directly to created playlist',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final repo = _MockQuranRepository();
      final audioCache = _MockAudioCacheRepository();
      final offlineRepo = _emptyOfflineRepo();
      final playlistRepo = _MockPlaylistRepository();
      final fakeEngine = FakeAudioEngine();
      addTearDown(fakeEngine.dispose);

      when(() => audioCache.listDownloadedKeys())
          .thenAnswer((_) async => const <String>{});
      when(() => repo.getMetadata()).thenAnswer(
        (_) async => const Success(
          QuranMetadata(
            translations: ['ru'],
            tafsirs: ['ru-tafseer-al-saddi'],
            riwayahs: {},
          ),
        ),
      );
      when(
        () => repo.getUnifiedSurah(
          surahId: 2,
          riwayahId: any(named: 'riwayahId'),
          langId: any(named: 'langId'),
          tafsirId: any(named: 'tafsirId'),
          transcriptionLang: any(named: 'transcriptionLang'),
          reciterId: any(named: 'reciterId'),
        ),
      ).thenAnswer(
        (_) async => const Success(
          UnifiedSurah(
            id: 2,
            name: 'Корова',
            nameArabic: 'البقرة',
            revelationType: RevelationType.medinan,
            versesCount: 286,
            ayahs: [
              UnifiedAyah(
                number: 1,
                arabic: 'الم',
                translation: 'Алиф. Лам. Мим.',
                transcription: 'Алиф-лам-мим',
                tafsir: 'Тафсир',
              ),
            ],
          ),
        ),
      );
      when(
        () => playlistRepo.createPlaylist(
          title: any(named: 'title'),
          data: any(named: 'data'),
          isPublic: any(named: 'isPublic'),
        ),
      ).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return const Success('quick-pl-77');
      });

      final router = GoRouter(
        initialLocation: '/quran/2',
        routes: [
          GoRoute(
            path: AppRoutes.surah,
            builder: (context, state) => SurahReaderScreen(
              surahId: int.parse(state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: AppRoutes.playlistDetail,
            builder: (context, state) =>
                Scaffold(body: Text('PLAYLIST_${state.pathParameters['id']}')),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            quranRepositoryProvider.overrideWithValue(repo),
            audioEngineProvider.overrideWithValue(fakeEngine),
            audioCacheRepositoryProvider.overrideWithValue(audioCache),
            offlineDownloadsRepositoryProvider.overrideWithValue(offlineRepo),
            playlistRepositoryProvider.overrideWithValue(playlistRepo),
            initialAuthSessionProvider.overrideWithValue(
              const AuthSession(token: 'jwt', userId: 'u-1'),
            ),
          ],
          child: MaterialApp.router(
            theme: AppTheme.dark,
            locale: const Locale('ru'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byIcon(Icons.check_box_outline_blank_rounded).first,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Сохранить'));
      await tester.pumpAndSettle();
      expect(find.text('Сохранить аяты в плейлист'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Сохранить').last);
      await tester.pumpAndSettle();

      expect(find.text('PLAYLIST_quick-pl-77'), findsOneWidget);
    },
  );

  testWidgets(
    'ReaderSettingsSheet in offlineDisplayOnly mode hides riwayah, reciter, and tafsir dropdowns',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            theme: AppTheme.dark,
            locale: const Locale('ru'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const Scaffold(
              body: ReaderSettingsSheet(offlineDisplayOnly: true),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Размер арабского шрифта'), findsOneWidget);
      expect(find.text('Показывать транскрипцию'), findsOneWidget);
      expect(find.text('Показывать перевод'), findsOneWidget);
      expect(find.text('Риваят'), findsNothing);
      expect(find.text('Чтец'), findsNothing);
      expect(find.text('Тафсир'), findsNothing);
    },
  );
}
