// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Optional bootstrap override so session state is available synchronously on first frame.

@ProviderFor(initialAuthSession)
final initialAuthSessionProvider = InitialAuthSessionProvider._();

/// Optional bootstrap override so session state is available synchronously on first frame.

final class InitialAuthSessionProvider
    extends $FunctionalProvider<AuthSession?, AuthSession?, AuthSession?>
    with $Provider<AuthSession?> {
  /// Optional bootstrap override so session state is available synchronously on first frame.
  InitialAuthSessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'initialAuthSessionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$initialAuthSessionHash();

  @$internal
  @override
  $ProviderElement<AuthSession?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AuthSession? create(Ref ref) {
    return initialAuthSession(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthSession? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthSession?>(value),
    );
  }
}

String _$initialAuthSessionHash() =>
    r'7089637140731a131667c4e3dc1e1a58c117c7a5';

@ProviderFor(authRemoteDataSource)
final authRemoteDataSourceProvider = AuthRemoteDataSourceProvider._();

final class AuthRemoteDataSourceProvider
    extends
        $FunctionalProvider<
          AuthRemoteDataSource,
          AuthRemoteDataSource,
          AuthRemoteDataSource
        >
    with $Provider<AuthRemoteDataSource> {
  AuthRemoteDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authRemoteDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<AuthRemoteDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AuthRemoteDataSource create(Ref ref) {
    return authRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthRemoteDataSource>(value),
    );
  }
}

String _$authRemoteDataSourceHash() =>
    r'470856adf4bea808e1d0552633d1429486dc4b84';

@ProviderFor(authRepository)
final authRepositoryProvider = AuthRepositoryProvider._();

final class AuthRepositoryProvider
    extends $FunctionalProvider<AuthRepository, AuthRepository, AuthRepository>
    with $Provider<AuthRepository> {
  AuthRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authRepositoryHash();

  @$internal
  @override
  $ProviderElement<AuthRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AuthRepository create(Ref ref) {
    return authRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthRepository>(value),
    );
  }
}

String _$authRepositoryHash() => r'5879f8758ba58b9f11e8809b55c1f4e6a1b562be';

/// Global authentication session controller.

@ProviderFor(AuthSessionNotifier)
final authSessionProvider = AuthSessionNotifierProvider._();

/// Global authentication session controller.
final class AuthSessionNotifierProvider
    extends $NotifierProvider<AuthSessionNotifier, AuthSession?> {
  /// Global authentication session controller.
  AuthSessionNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authSessionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authSessionNotifierHash();

  @$internal
  @override
  AuthSessionNotifier create() => AuthSessionNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthSession? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthSession?>(value),
    );
  }
}

String _$authSessionNotifierHash() =>
    r'e5ad193ddf9b65950be99f6f8c8f17d811c3dde2';

/// Global authentication session controller.

abstract class _$AuthSessionNotifier extends $Notifier<AuthSession?> {
  AuthSession? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AuthSession?, AuthSession?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AuthSession?, AuthSession?>,
              AuthSession?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(MagicLinkRequestController)
final magicLinkRequestControllerProvider =
    MagicLinkRequestControllerProvider._();

final class MagicLinkRequestControllerProvider
    extends
        $NotifierProvider<MagicLinkRequestController, MagicLinkRequestState> {
  MagicLinkRequestControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'magicLinkRequestControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$magicLinkRequestControllerHash();

  @$internal
  @override
  MagicLinkRequestController create() => MagicLinkRequestController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MagicLinkRequestState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MagicLinkRequestState>(value),
    );
  }
}

String _$magicLinkRequestControllerHash() =>
    r'6336d7b94f6a860272266765f2098f1a49358ab2';

abstract class _$MagicLinkRequestController
    extends $Notifier<MagicLinkRequestState> {
  MagicLinkRequestState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<MagicLinkRequestState, MagicLinkRequestState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<MagicLinkRequestState, MagicLinkRequestState>,
              MagicLinkRequestState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(MagicLinkVerifyController)
final magicLinkVerifyControllerProvider = MagicLinkVerifyControllerProvider._();

final class MagicLinkVerifyControllerProvider
    extends $NotifierProvider<MagicLinkVerifyController, MagicLinkVerifyState> {
  MagicLinkVerifyControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'magicLinkVerifyControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$magicLinkVerifyControllerHash();

  @$internal
  @override
  MagicLinkVerifyController create() => MagicLinkVerifyController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MagicLinkVerifyState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MagicLinkVerifyState>(value),
    );
  }
}

String _$magicLinkVerifyControllerHash() =>
    r'816976ae4867d7b7b4add1bd18aaee3db8bab8a1';

abstract class _$MagicLinkVerifyController
    extends $Notifier<MagicLinkVerifyState> {
  MagicLinkVerifyState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<MagicLinkVerifyState, MagicLinkVerifyState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<MagicLinkVerifyState, MagicLinkVerifyState>,
              MagicLinkVerifyState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
