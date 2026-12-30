import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:al_qari_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:al_qari_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:al_qari_mobile/features/profile/domain/entities/user_profile.dart';
import 'package:al_qari_mobile/features/profile/domain/repositories/profile_repository.dart';
import 'package:al_qari_mobile/features/profile/presentation/providers/profile_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockProfileRepository extends Mock implements ProfileRepository {}

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockProfileRepository profileRepo;
  late _MockAuthRepository authRepo;

  final sampleProfile = UserProfile(
    id: 'u-1',
    email: 'me@alqari.app',
    username: 'qari_user',
    createdAt: DateTime.utc(2026, 1, 1),
    role: UserRole.moderator,
    isBanned: false,
  );

  setUp(() {
    profileRepo = _MockProfileRepository();
    authRepo = _MockAuthRepository();
  });

  test('loads profile and syncs own role into AuthSessionNotifier', () async {
    when(() => profileRepo.getUserProfile('u-1', forceRefresh: false))
        .thenAnswer((_) async => Success(sampleProfile));
    when(() => authRepo.updateCachedRole(UserRole.moderator))
        .thenAnswer((_) async {});

    final container = ProviderContainer(
      overrides: [
        profileRepositoryProvider.overrideWithValue(profileRepo),
        authRepositoryProvider.overrideWithValue(authRepo),
        initialAuthSessionProvider.overrideWithValue(
          const AuthSession(token: 'jwt', userId: 'u-1'),
        ),
      ],
    );
    addTearDown(container.dispose);

    final loaded = await container.read(
      profileControllerProvider('u-1').future,
    );

    expect(loaded.username, 'qari_user');
    expect(container.read(authSessionProvider)?.role, UserRole.moderator);
    verify(() => authRepo.updateCachedRole(UserRole.moderator)).called(1);
  });

  test('updateUsername updates cached provider state on success', () async {
    when(() => profileRepo.getUserProfile('u-1', forceRefresh: false))
        .thenAnswer((_) async => Success(sampleProfile));
    when(() => authRepo.updateCachedRole(UserRole.moderator))
        .thenAnswer((_) async {});
    when(
      () => profileRepo.updateUsername(
        currentUserId: 'u-1',
        username: 'new_name',
      ),
    ).thenAnswer((_) async => const Success(null));

    final container = ProviderContainer(
      overrides: [
        profileRepositoryProvider.overrideWithValue(profileRepo),
        authRepositoryProvider.overrideWithValue(authRepo),
        initialAuthSessionProvider.overrideWithValue(
          const AuthSession(token: 'jwt', userId: 'u-1'),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(profileControllerProvider('u-1').future);
    final res = await container
        .read(profileControllerProvider('u-1').notifier)
        .updateUsername('new_name');

    expect(res, isA<Success<void>>());
    expect(
      container.read(profileControllerProvider('u-1')).value?.username,
      'new_name',
    );
  });

  test('ProfileValidators enforces Latin/digits/_/- up to 24 chars', () {
    expect(ProfileValidators.isValidUsername('Valid_User-1'), isTrue);
    expect(ProfileValidators.isValidUsername('кириллица'), isFalse);
    expect(ProfileValidators.isValidUsername('has space'), isFalse);
    expect(ProfileValidators.isValidUsername('a' * 25), isFalse);
  });
}
