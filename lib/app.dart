import 'package:al_qari_mobile/core/l10n/generated/app_localizations.dart';
import 'package:al_qari_mobile/core/router/app_router.dart';
import 'package:al_qari_mobile/core/router/deep_link_listener.dart';
import 'package:al_qari_mobile/core/theme/app_settings_provider.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Root application widget wiring Riverpod theme, locale, deep links, and `go_router`.
class AlQariApp extends ConsumerWidget {
  const AlQariApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);
    final themeMode = ref.watch(appThemeModeProvider);
    final locale = ref.watch(appLocaleProvider);

    return DeepLinkListener(
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
      ),
    );
  }
}
