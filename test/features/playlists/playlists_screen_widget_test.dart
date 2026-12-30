import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/l10n/generated/app_localizations.dart';
import 'package:al_qari_mobile/core/router/app_routes.dart';
import 'package:al_qari_mobile/core/storage/shared_prefs_provider.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:al_qari_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';
import 'package:al_qari_mobile/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:al_qari_mobile/features/playlists/presentation/providers/playlist_providers.dart';
import 'package:al_qari_mobile/features/playlists/presentation/screens/playlist_editor_screen.dart';
import 'package:al_qari_mobile/features/playlists/presentation/screens/playlists_screen.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:al_qari_mobile/features/quran/domain/repositories/quran_repository.dart';
import 'package:al_qari_mobile/features/quran/presentation/providers/quran_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPlaylistRepository extends Mock implements PlaylistRepository {}

class _MockQuranRepository extends Mock implements QuranRepository {}

void main() {
  testWidgets(
    'PlaylistsScreen shows guest banner on My tab and public playlists on Discover tab',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final repo = _MockPlaylistRepository();

      when(() => repo.getPublicPlaylists(limit: any(named: 'limit')))
          .thenAnswer(
            (_) async => Success([
              PlaylistEntity(
                id: 'pub-1',
                title: 'Утренние суры',
                data: r'1%hafs$rec_64k@ru#saddi:1-7',
                isPublic: true,
                createdAt: DateTime.utc(2026, 1, 1),
                updatedAt: DateTime.utc(2026, 1, 1),
                owner: const PlaylistOwner(id: 'u-1', username: 'eldar'),
              ),
            ]),
          );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            playlistRepositoryProvider.overrideWithValue(repo),
            initialAuthSessionProvider.overrideWithValue(null),
          ],
          child: MaterialApp(
            theme: AppTheme.dark,
            locale: const Locale('ru'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const PlaylistsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Войдите, чтобы использовать плейлисты'),
        findsOneWidget,
      );

      await tester.tap(find.text('Обзор'));
      await tester.pumpAndSettle();

      expect(find.text('Утренние суры'), findsOneWidget);
      expect(find.text('От eldar'), findsOneWidget);
    },
  );

  testWidgets('PlaylistsScreen renders owned playlists when authenticated', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final repo = _MockPlaylistRepository();

    when(() => repo.getOwnedPlaylists()).thenAnswer(
      (_) async => Success([
        PlaylistEntity(
          id: 'own-1',
          title: 'Мой хифз',
          data: r'112%hafs$rec_64k@ru#saddi:',
          isPublic: false,
          createdAt: DateTime.utc(2026, 1, 1),
          updatedAt: DateTime.utc(2026, 1, 1),
        ),
      ]),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          playlistRepositoryProvider.overrideWithValue(repo),
          initialAuthSessionProvider.overrideWithValue(
            const AuthSession(token: 'jwt', userId: 'u-1'),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          locale: const Locale('ru'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const PlaylistsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Мой хифз'), findsOneWidget);
  });

  testWidgets(
    'PlaylistEditorScreen navigates directly to newly created playlist after async save',
    (tester) async {
      tester.view.physicalSize = const Size(430, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final repo = _MockPlaylistRepository();
      final quranRepo = _MockQuranRepository();

      when(() => repo.getOwnedPlaylists())
          .thenAnswer((_) async => const Success(<PlaylistEntity>[]));
      when(
        () => repo.createPlaylist(
          title: any(named: 'title'),
          data: any(named: 'data'),
          isPublic: any(named: 'isPublic'),
        ),
      ).thenAnswer((_) async {
        // Real async gap verifies PlaylistActionsController is not auto-disposed mid-request.
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return const Success('new-pl-99');
      });
      when(() => quranRepo.getMetadata()).thenAnswer(
        (_) async => const Success(
          QuranMetadata(
            translations: ['ru'],
            tafsirs: ['ru-tafseer-al-saddi'],
            riwayahs: {
              'hafs': RiwayahInfo(
                id: 'hafs',
                reciters: [
                  ReciterInfo(name: 'abdur_rashid_sufi_qdc', bitrate: '64k'),
                ],
                transcriptions: ['ru'],
              ),
            },
          ),
        ),
      );
      when(
        () => quranRepo.getSurahSummaries(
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

      final router = GoRouter(
        initialLocation: AppRoutes.playlists,
        routes: [
          GoRoute(
            path: AppRoutes.playlists,
            builder: (context, state) => Scaffold(
              body: ElevatedButton(
                onPressed: () => context.push(AppRoutes.playlistCreate),
                child: const Text('OPEN_CREATE'),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.playlistCreate,
            builder: (context, state) => const PlaylistEditorScreen(),
          ),
          GoRoute(
            path: AppRoutes.playlistDetail,
            builder: (context, state) =>
                Scaffold(body: Text('DETAIL_${state.pathParameters['id']}')),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            playlistRepositoryProvider.overrideWithValue(repo),
            quranRepositoryProvider.overrideWithValue(quranRepo),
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

      await tester.tap(find.text('OPEN_CREATE'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).first,
        'Новый плейлист',
      );
      final addTrackBtn = find.widgetWithText(OutlinedButton, 'Добавить трек');
      await tester.tap(addTrackBtn);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Сохранить'));
      await tester.pumpAndSettle();

      expect(find.text('DETAIL_new-pl-99'), findsOneWidget);
    },
  );
}
