import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/router/app_routes.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/core/widgets/app_gradient_background.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/widgets/global_mini_player.dart';
import 'package:al_qari_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Main shell hosting the 4 primary tabs, top bar actions, and global mini-player slot.
class AppScaffoldWithNav extends ConsumerWidget {
  const AppScaffoldWithNav({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final session = ref.watch(authSessionProvider);

    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/logo.png',
                width: 28,
                height: 28,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
              const SizedBox(width: 10),
              Text(l10n.appTitle),
            ],
          ),
          actions: [
            if (session != null)
              IconButton(
                tooltip: l10n.navProfile,
                icon: const Icon(Icons.person_outline_rounded),
                onPressed: () => context.push('/profile/${session.userId}'),
              )
            else
              IconButton(
                tooltip: l10n.navLogin,
                icon: const Icon(Icons.login_rounded),
                onPressed: () => context.push(AppRoutes.login),
              ),
            IconButton(
              tooltip: l10n.settingsTitle,
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => context.push(AppRoutes.settings),
            ),
          ],
        ),
        body: navigationShell,
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GlobalMiniPlayer(),
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: colors.borderColor.withValues(alpha: 0.55),
                  ),
                ),
              ),
              child: NavigationBar(
                selectedIndex: navigationShell.currentIndex,
                onDestinationSelected: _onDestinationSelected,
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.home_outlined),
                    selectedIcon: const Icon(Icons.home_rounded),
                    label: l10n.navHome,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.menu_book_outlined),
                    selectedIcon: const Icon(Icons.menu_book_rounded),
                    label: l10n.navQuran,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.playlist_play_outlined),
                    selectedIcon: const Icon(Icons.playlist_play_rounded),
                    label: l10n.navPlaylists,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.download_for_offline_outlined),
                    selectedIcon: const Icon(
                      Icons.download_for_offline_rounded,
                    ),
                    label: l10n.navDownloads,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
