import 'package:al_qari_mobile/app.dart';
import 'package:al_qari_mobile/core/storage/secure_token_storage.dart';
import 'package:al_qari_mobile/core/storage/shared_prefs_provider.dart';
import 'package:al_qari_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:al_qari_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const tokenStorage = SecureTokenStorage(FlutterSecureStorage());
  final prefsFuture = SharedPreferences.getInstance();
  final storedSessionFuture = tokenStorage.readSession();

  final prefs = await prefsFuture;
  final storedSession = await storedSessionFuture;
  final initialSession = storedSession == null
      ? null
      : AuthSession(
          token: storedSession.token,
          userId: storedSession.userId,
          role: UserRole.fromString(storedSession.role),
        );

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        tokenStorageProvider.overrideWithValue(tokenStorage),
        initialAuthSessionProvider.overrideWithValue(initialSession),
      ],
      child: const AlQariApp(),
    ),
  );
}
