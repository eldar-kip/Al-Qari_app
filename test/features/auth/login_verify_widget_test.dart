import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/l10n/generated/app_localizations.dart';
import 'package:al_qari_mobile/core/router/app_routes.dart';
import 'package:al_qari_mobile/core/storage/secure_token_storage.dart';
import 'package:al_qari_mobile/core/storage/shared_prefs_provider.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:al_qari_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:al_qari_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:al_qari_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:al_qari_mobile/features/auth/presentation/screens/verify_token_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockTokenStorage extends Mock implements TokenStorage {}

void main() {
  late _MockAuthRepository authRepo;
  late SharedPreferences prefs;

  setUp(() async {
    authRepo = _MockAuthRepository();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    prefs = await SharedPreferences.getInstance();
  });

  Widget wrap(Widget child) {
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authRepositoryProvider.overrideWithValue(authRepo),
      ],
      child: MaterialApp(
        theme: AppTheme.dark,
        locale: const Locale('ru'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: child,
      ),
    );
  }

  testWidgets('LoginScreen validates email and shows sent confirmation', (
    tester,
  ) async {
    when(() => authRepo.requestMagicLink(email: 'test@alqari.app', lang: 'ru'))
        .thenAnswer((_) async => const Success(null));

    await tester.pumpWidget(wrap(const LoginScreen()));
    await tester.pumpAndSettle();

    // Invalid email shows validation error.
    await tester.enterText(find.byType(TextFormField), 'bad-email');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(
      find.text('Введите корректный адрес электронной почты.'),
      findsOneWidget,
    );

    // Valid email sends magic link and transitions to confirmation state.
    await tester.enterText(find.byType(TextFormField), 'test@alqari.app');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('Проверьте почту!'), findsOneWidget);
    verify(
      () => authRepo.requestMagicLink(email: 'test@alqari.app', lang: 'ru'),
    ).called(1);
  });

  testWidgets(
    'VerifyTokenScreen extracts token from pasted URL and calls verify',
    (tester) async {
      when(() => authRepo.verifyMagicLink('tok-xyz')).thenAnswer(
        (_) async => const FailureResult(
          UnauthorizedFailure(message: 'Invalid or expired token'),
        ),
      );

      await tester.pumpWidget(wrap(const VerifyTokenScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField),
        'https://alqari.app/auth/verify?token=tok-xyz',
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      verify(() => authRepo.verifyMagicLink('tok-xyz')).called(1);
      expect(find.text('Invalid or expired token'), findsOneWidget);
    },
  );

  testWidgets(
    'VerifyTokenScreen auto-verifies initialToken once and handles updated token',
    (tester) async {
      when(() => authRepo.verifyMagicLink('tok-first')).thenAnswer(
        (_) async => const FailureResult(
          UnauthorizedFailure(message: 'Expired first token'),
        ),
      );
      when(() => authRepo.verifyMagicLink('tok-second')).thenAnswer(
        (_) async => const FailureResult(
          UnauthorizedFailure(message: 'Expired second token'),
        ),
      );

      await tester.pumpWidget(
        wrap(const VerifyTokenScreen(initialToken: 'tok-first')),
      );
      await tester.pumpAndSettle();

      verify(() => authRepo.verifyMagicLink('tok-first')).called(1);
      expect(find.text('Expired first token'), findsOneWidget);

      // Rebuilding with the same token must not verify twice.
      await tester.pumpWidget(
        wrap(const VerifyTokenScreen(initialToken: 'tok-first')),
      );
      await tester.pumpAndSettle();
      verifyNever(() => authRepo.verifyMagicLink('tok-first'));

      // Receiving a new deep link token while on VerifyTokenScreen auto-verifies it.
      await tester.pumpWidget(
        wrap(const VerifyTokenScreen(initialToken: 'tok-second')),
      );
      await tester.pumpAndSettle();
      verify(() => authRepo.verifyMagicLink('tok-second')).called(1);
      expect(find.text('Expired second token'), findsOneWidget);
    },
  );

  testWidgets(
    'VerifyTokenScreen shows return-to-app button on success and navigates home',
    (tester) async {
      when(() => authRepo.verifyMagicLink('tok-ok')).thenAnswer(
        (_) async => const Success(
          MagicLinkVerifyResult(
            accessToken: 'jwt-token',
            tokenType: 'X-Auth-Token',
            userId: 'user-42',
            isNew: false,
          ),
        ),
      );

      final router = GoRouter(
        initialLocation: '/auth/verify?token=tok-ok',
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const Scaffold(body: Text('HOME_OK')),
          ),
          GoRoute(
            path: AppRoutes.authVerify,
            builder: (context, state) => VerifyTokenScreen(
              initialToken: state.uri.queryParameters['token'],
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            authRepositoryProvider.overrideWithValue(authRepo),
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

      expect(find.text('Вход выполнен!'), findsOneWidget);
      expect(find.text('Вернуться в приложение'), findsOneWidget);

      await tester.tap(find.text('Вернуться в приложение'));
      await tester.pumpAndSettle();

      expect(find.text('HOME_OK'), findsOneWidget);
    },
  );

  test('AuthSessionNotifier.syncFromStorage loads persisted session and ignores null/errors', () async {
    final tokenStorage = _MockTokenStorage();
    when(() => tokenStorage.readSession()).thenAnswer((_) async => null);

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authRepositoryProvider.overrideWithValue(authRepo),
        tokenStorageProvider.overrideWithValue(tokenStorage),
      ],
    );
    addTearDown(container.dispose);

    // Returns null -> remains unauthenticated.
    await container.read(authSessionProvider.notifier).syncFromStorage();
    expect(container.read(authSessionProvider), isNull);

    // Storage throws -> safe no-op.
    when(() => tokenStorage.readSession()).thenThrow(Exception('boom'));
    await container.read(authSessionProvider.notifier).syncFromStorage();
    expect(container.read(authSessionProvider), isNull);

    // Newly persisted session -> synced into memory.
    when(() => tokenStorage.readSession()).thenAnswer(
      (_) async => (token: 'tok-persisted', userId: 'u-99', role: 'admin'),
    );
    await container.read(authSessionProvider.notifier).syncFromStorage();
    final session = container.read(authSessionProvider);
    expect(session, isNotNull);
    expect(session!.token, 'tok-persisted');
    expect(session.userId, 'u-99');
    expect(session.role, UserRole.admin);

    // Storage returns null after login -> does NOT wipe in-memory session.
    when(() => tokenStorage.readSession()).thenAnswer((_) async => null);
    await container.read(authSessionProvider.notifier).syncFromStorage();
    expect(container.read(authSessionProvider)?.userId, 'u-99');
  });

  testWidgets(
    'LoginScreen redirects to home when session transitions to authenticated',
    (tester) async {
      final tokenStorage = _MockTokenStorage();
      when(() => tokenStorage.readSession()).thenAnswer(
        (_) async => (token: 'tok-live', userId: 'u-7', role: 'user'),
      );

      final router = GoRouter(
        initialLocation: AppRoutes.login,
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const Scaffold(body: Text('HOME_OK')),
          ),
          GoRoute(
            path: AppRoutes.login,
            builder: (context, state) => const LoginScreen(),
          ),
        ],
      );

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authRepositoryProvider.overrideWithValue(authRepo),
          tokenStorageProvider.overrideWithValue(tokenStorage),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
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
      expect(find.byType(LoginScreen), findsOneWidget);

      await container.read(authSessionProvider.notifier).syncFromStorage();
      await tester.pumpAndSettle();

      expect(find.text('HOME_OK'), findsOneWidget);
    },
  );
}
