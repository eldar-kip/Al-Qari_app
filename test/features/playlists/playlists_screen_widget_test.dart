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
import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';
import 'package:al_qari_mobile/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:al_qari_mobile/features/playlists/presentation/providers/playlist_providers.dart';
import 'package:al_qari_mobile/features/playlists/presentation/screens/playlist_detail_screen.dart';
import 'package:al_qari_mobile/features/playlists/presentation/screens/playlist_editor_screen.dart';
import 'package:al_qari_mobile/features/playlists/presentation/screens/playlists_screen.dart';
import 'package:al_qari_mobile/features/playlists/presentation/widgets/playlist_members_sheet.dart';
import 'package:al_qari_mobile/features/playlists/presentation/widgets/playlist_share_helper.dart';
import 'package:al_qari_mobile/features/playlists/presentation/widgets/playlist_track_section.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:al_qari_mobile/features/quran/domain/repositories/quran_repository.dart';
import 'package:al_qari_mobile/features/quran/presentation/providers/quran_providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../audio_player/fake_audio_engine.dart';

class _MockPlaylistRepository extends Mock implements PlaylistRepository {}

class _MockQuranRepository extends Mock implements QuranRepository {}

class _MockAudioCacheRepository extends Mock implements AudioCacheRepository {}

class _MockOfflineDownloadsRepository extends Mock
    implements OfflineDownloadsRepository {}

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
    'PlaylistsScreen shows guest banner on My tab and public playlists on Discover tab',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final repo = _MockPlaylistRepository();
      final audioCache = _MockAudioCacheRepository();
      final offlineRepo = _emptyOfflineRepo();
      when(() => audioCache.listDownloadedKeys())
          .thenAnswer((_) async => const <String>{});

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
            audioCacheRepositoryProvider.overrideWithValue(audioCache),
            offlineDownloadsRepositoryProvider.overrideWithValue(offlineRepo),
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
      expect(find.byIcon(Icons.share_outlined), findsOneWidget);
    },
  );

  testWidgets('PlaylistsScreen renders owned playlists when authenticated', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final repo = _MockPlaylistRepository();
    final audioCache = _MockAudioCacheRepository();
    final offlineRepo = _emptyOfflineRepo();
    when(() => audioCache.listDownloadedKeys())
        .thenAnswer((_) async => const <String>{});
    when(() => repo.getCachedOwnedPlaylists('u-1'))
        .thenAnswer((_) async => null);

    when(() => repo.getOwnedPlaylists(cacheUserId: any(named: 'cacheUserId')))
        .thenAnswer(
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
          audioCacheRepositoryProvider.overrideWithValue(audioCache),
          offlineDownloadsRepositoryProvider.overrideWithValue(offlineRepo),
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

      when(() => repo.getCachedOwnedPlaylists('u-1'))
          .thenAnswer((_) async => null);
      when(() => repo.getOwnedPlaylists(cacheUserId: any(named: 'cacheUserId')))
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

  testWidgets('PlaylistTrackSection does not render selection checkboxes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final fakeEngine = FakeAudioEngine();
    addTearDown(fakeEngine.dispose);

    const track = PlaylistTrack(
      surahNumber: 1,
      riwayahId: 'hafs',
      reciterId: 'sufi_64k',
      translationId: 'ru',
      tafsirId: 'saddi',
      ayahs: [1],
    );
    const offlineSurah = UnifiedSurah(
      id: 1,
      name: 'Аль-Фатиха',
      nameArabic: 'الفاتحة',
      revelationType: RevelationType.meccan,
      versesCount: 1,
      ayahs: [
        UnifiedAyah(
          number: 1,
          arabic: 'بِسْمِ اللَّهِ',
          translation: 'Во имя Аллаха',
          transcription: 'Бисмиллях',
          tafsir: 'Тафсир',
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          audioEngineProvider.overrideWithValue(fakeEngine),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          locale: const Locale('ru'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Scaffold(
            body: SingleChildScrollView(
              child: PlaylistTrackSection(
                track: track,
                offlineSurah: offlineSurah,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Во имя Аллаха'), findsOneWidget);
    expect(find.byIcon(Icons.check_box_outline_blank_rounded), findsNothing);
    expect(find.byIcon(Icons.check_box_rounded), findsNothing);
  });

  testWidgets(
    'sharePlaylistAction opens token dialog for own private and copies title otherwise',
    (tester) async {
      String? copiedText;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copiedText = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      final ownPrivate = PlaylistEntity(
        id: 'p1',
        title: 'Секретный',
        data: r'1%hafs$r@ru#t:1',
        isPublic: false,
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 1, 1),
      );
      final publicPl = PlaylistEntity(
        id: 'p2',
        title: 'Публичный плейлист',
        data: r'1%hafs$r@ru#t:1',
        isPublic: true,
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 1, 1),
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.dark,
            locale: const Locale('ru'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Builder(
              builder: (context) => Scaffold(
                body: Column(
                  children: [
                    ElevatedButton(
                      onPressed: () => sharePlaylistAction(
                        context,
                        playlist: ownPrivate,
                        isOwner: true,
                      ),
                      child: const Text('SHARE_PRIVATE'),
                    ),
                    ElevatedButton(
                      onPressed: () => sharePlaylistAction(
                        context,
                        playlist: publicPl,
                        isOwner: true,
                      ),
                      child: const Text('SHARE_PUBLIC'),
                    ),
                    ElevatedButton(
                      onPressed: () => sharePlaylistAction(
                        context,
                        playlist: ownPrivate,
                        isOwner: false,
                      ),
                      child: const Text('SHARE_OTHER_PRIVATE'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('SHARE_PRIVATE'));
      await tester.pumpAndSettle();
      expect(find.text('Поделиться плейлистом'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await tester.tap(find.text('SHARE_PUBLIC'));
      await tester.pumpAndSettle();
      expect(copiedText, 'Публичный плейлист');

      await tester.tap(find.text('SHARE_OTHER_PRIVATE'));
      await tester.pumpAndSettle();
      expect(copiedText, 'Секретный');
    },
  );

  testWidgets('PlaylistMembersSheet spans full screen width', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final repo = _MockPlaylistRepository();
    when(() => repo.getMembers('pl-1')).thenAnswer(
      (_) async => const Success([
        PlaylistMemberEntity(
          playlistId: 'pl-1',
          role: PlaylistRole.editor,
          userId: 'u-2',
          user: PlaylistOwner(id: 'u-2', username: 'amir'),
        ),
      ]),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [playlistRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          theme: AppTheme.dark,
          locale: const Locale('ru'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => PlaylistMembersSheet.show(
                  context,
                  playlistId: 'pl-1',
                  canManageMembers: true,
                ),
                child: const Text('OPEN_MEMBERS'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('OPEN_MEMBERS'));
    await tester.pumpAndSettle();

    expect(find.text('amir'), findsOneWidget);
    final sheetSize = tester.getSize(find.byType(PlaylistMembersSheet));
    expect(sheetSize.width, 400.0);
  });

  testWidgets(
    'PlaylistDetailScreen hides members icon on public and private playlists while keeping edit for shared editors',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final fakeEngine = FakeAudioEngine();
      addTearDown(fakeEngine.dispose);

      final repo = _MockPlaylistRepository();
      final audioCache = _MockAudioCacheRepository();
      final offlineRepo = _emptyOfflineRepo();
      when(() => audioCache.listDownloadedKeys())
          .thenAnswer((_) async => const <String>{});

      final ownPublic = PlaylistEntity(
        id: 'pub-own',
        title: 'Публичный мой',
        data: '',
        isPublic: true,
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 1, 1),
        owner: const PlaylistOwner(id: 'u-1', username: 'eldar'),
      );
      final ownPrivate = PlaylistEntity(
        id: 'priv-own',
        title: 'Приватный мой',
        data: '',
        isPublic: false,
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 1, 1),
        owner: const PlaylistOwner(id: 'u-1', username: 'eldar'),
      );
      final sharedPrivate = PlaylistEntity(
        id: 'priv-shared',
        title: 'Общий приватный',
        data: '',
        isPublic: false,
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 1, 1),
        owner: const PlaylistOwner(id: 'u-2', username: 'amir'),
      );

      when(() => repo.getPlaylist('pub-own'))
          .thenAnswer((_) async => Success(ownPublic));
      when(() => repo.getPlaylist('priv-own'))
          .thenAnswer((_) async => Success(ownPrivate));
      when(() => repo.getPlaylist('priv-shared'))
          .thenAnswer((_) async => Success(sharedPrivate));
      when(() => repo.getCachedSharedPlaylists('u-1'))
          .thenAnswer((_) async => null);
      when(
        () => repo.getSharedPlaylists(cacheUserId: any(named: 'cacheUserId')),
      ).thenAnswer(
        (_) async => Success([
          PlaylistEntity(
            id: 'priv-shared',
            title: 'Общий приватный',
            data: '',
            isPublic: false,
            role: PlaylistRole.editor,
            createdAt: DateTime.utc(2026, 1, 1),
            updatedAt: DateTime.utc(2026, 1, 1),
            owner: const PlaylistOwner(id: 'u-2', username: 'amir'),
          ),
        ]),
      );

      Future<void> pumpDetail(String id) async {
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey('scope_$id'),
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              playlistRepositoryProvider.overrideWithValue(repo),
              audioEngineProvider.overrideWithValue(fakeEngine),
              audioCacheRepositoryProvider.overrideWithValue(audioCache),
              offlineDownloadsRepositoryProvider.overrideWithValue(offlineRepo),
              initialAuthSessionProvider.overrideWithValue(
                const AuthSession(token: 'jwt', userId: 'u-1'),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.dark,
              locale: const Locale('ru'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: PlaylistDetailScreen(playlistId: id),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      // Owned public playlist -> NO members icon.
      await pumpDetail('pub-own');
      expect(find.byIcon(Icons.group_outlined), findsNothing);

      // Owned private playlist -> NO members icon.
      await pumpDetail('priv-own');
      expect(find.byIcon(Icons.group_outlined), findsNothing);

      // Shared private playlist -> NO members icon, edit icon still shown for editor role.
      await pumpDetail('priv-shared');
      expect(find.byIcon(Icons.group_outlined), findsNothing);
      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    },
  );

  testWidgets(
    'PlaylistMembersSheet prepends owner without delete icon and retries on error',
    (tester) async {
      final repo = _MockPlaylistRepository();
      var calls = 0;
      when(() => repo.getMembers('pl-retry')).thenAnswer((_) async {
        calls++;
        if (calls == 1) {
          return const FailureResult(ServerFailure(message: 'Server error'));
        }
        return const Success([
          PlaylistMemberEntity(
            playlistId: 'pl-retry',
            role: PlaylistRole.editor,
            userId: 'u-2',
            user: PlaylistOwner(id: 'u-2', username: 'amir'),
          ),
        ]);
      });

      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [playlistRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            theme: AppTheme.dark,
            locale: const Locale('ru'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () => PlaylistMembersSheet.show(
                    context,
                    playlistId: 'pl-retry',
                    canManageMembers: true,
                    owner: const PlaylistOwner(id: 'u-1', username: 'eldar'),
                  ),
                  child: const Text('OPEN_RETRY'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN_RETRY'));
      await tester.pumpAndSettle();

      // Owner is shown even while members request failed; Retry button is visible.
      expect(find.text('eldar'), findsOneWidget);
      expect(find.text('Повторить'), findsOneWidget);
      expect(find.byIcon(Icons.person_remove_outlined), findsNothing);

      // Retry succeeds -> shows owner + member, and delete icon ONLY on non-owner.
      await tester.tap(find.text('Повторить'));
      await tester.pumpAndSettle();

      expect(calls, 2);
      expect(find.text('eldar'), findsOneWidget);
      expect(find.text('amir'), findsOneWidget);
      expect(find.byIcon(Icons.person_remove_outlined), findsOneWidget);
    },
  );
}
