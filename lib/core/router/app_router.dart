import 'package:al_qari_mobile/core/router/app_routes.dart';
import 'package:al_qari_mobile/core/widgets/app_scaffold_with_nav.dart';
import 'package:al_qari_mobile/core/widgets/settings_screen.dart';
import 'package:al_qari_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:al_qari_mobile/features/auth/presentation/screens/verify_token_screen.dart';
import 'package:al_qari_mobile/features/downloads/presentation/screens/downloads_screen.dart';
import 'package:al_qari_mobile/features/home/presentation/screens/home_screen.dart';
import 'package:al_qari_mobile/features/playlists/presentation/screens/playlist_detail_screen.dart';
import 'package:al_qari_mobile/features/playlists/presentation/screens/playlist_editor_screen.dart';
import 'package:al_qari_mobile/features/playlists/presentation/screens/playlists_screen.dart';
import 'package:al_qari_mobile/features/profile/presentation/screens/profile_screen.dart';
import 'package:al_qari_mobile/features/quran/presentation/screens/quran_list_screen.dart';
import 'package:al_qari_mobile/features/quran/presentation/screens/surah_reader_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

@Riverpod(keepAlive: true)
GoRouter goRouter(Ref ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppScaffoldWithNav(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.quran,
                builder: (context, state) => const QuranListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.playlists,
                builder: (context, state) => const PlaylistsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.downloads,
                builder: (context, state) => const DownloadsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.surah,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final surahId =
              int.tryParse(state.pathParameters['id'] ?? '')?.clamp(1, 114) ??
              1;
          final initialVerse = int.tryParse(
            state.uri.queryParameters['verse'] ?? '',
          );
          return SurahReaderScreen(
            surahId: surahId,
            initialVerse: initialVerse,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.playlistCreate,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const PlaylistEditorScreen(),
      ),
      GoRoute(
        path: AppRoutes.playlistDetail,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            PlaylistDetailScreen(playlistId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.playlistEdit,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            PlaylistEditorScreen(playlistId: state.pathParameters['id']),
      ),
      GoRoute(
        path: AppRoutes.downloadedSurah,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => SurahReaderScreen(
          surahId: 1,
          offlinePackId: state.pathParameters['packId'],
        ),
      ),
      GoRoute(
        path: AppRoutes.downloadedPlaylist,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => PlaylistDetailScreen(
          playlistId: state.pathParameters['id'] ?? '',
          isOfflineMode: true,
        ),
      ),
      GoRoute(
        path: AppRoutes.settings,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.authVerify,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final token = state.uri.queryParameters['token'];
          return VerifyTokenScreen(
            key: ValueKey('verify_${token ?? 'manual'}'),
            initialToken: token,
          );
        },
      ),
      GoRoute(
        path: '/register',
        parentNavigatorKey: _rootNavigatorKey,
        redirect: (context, state) {
          final token = state.uri.queryParameters['token']?.trim();
          if (token == null || token.isEmpty) return AppRoutes.authVerify;
          return Uri(
            path: AppRoutes.authVerify,
            queryParameters: {'token': token},
          ).toString();
        },
      ),
      GoRoute(
        path: AppRoutes.profile,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            ProfileScreen(userId: state.pathParameters['id'] ?? ''),
      ),
    ],
  );
}
