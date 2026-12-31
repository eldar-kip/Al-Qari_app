// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offline_downloads_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(offlineDownloadsRepository)
final offlineDownloadsRepositoryProvider =
    OfflineDownloadsRepositoryProvider._();

final class OfflineDownloadsRepositoryProvider
    extends
        $FunctionalProvider<
          OfflineDownloadsRepository,
          OfflineDownloadsRepository,
          OfflineDownloadsRepository
        >
    with $Provider<OfflineDownloadsRepository> {
  OfflineDownloadsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'offlineDownloadsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$offlineDownloadsRepositoryHash();

  @$internal
  @override
  $ProviderElement<OfflineDownloadsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  OfflineDownloadsRepository create(Ref ref) {
    return offlineDownloadsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OfflineDownloadsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OfflineDownloadsRepository>(value),
    );
  }
}

String _$offlineDownloadsRepositoryHash() =>
    r'214cddc64db787209ad59237d2e92bd7431db044';

/// Coordinates atomic offline downloads (text + tafsir + reciter audio) for surahs and playlists.

@ProviderFor(OfflineDownloadsController)
final offlineDownloadsControllerProvider =
    OfflineDownloadsControllerProvider._();

/// Coordinates atomic offline downloads (text + tafsir + reciter audio) for surahs and playlists.
final class OfflineDownloadsControllerProvider
    extends
        $NotifierProvider<OfflineDownloadsController, OfflineDownloadsState> {
  /// Coordinates atomic offline downloads (text + tafsir + reciter audio) for surahs and playlists.
  OfflineDownloadsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'offlineDownloadsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$offlineDownloadsControllerHash();

  @$internal
  @override
  OfflineDownloadsController create() => OfflineDownloadsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OfflineDownloadsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OfflineDownloadsState>(value),
    );
  }
}

String _$offlineDownloadsControllerHash() =>
    r'c8334d27a466eba73084f9cf3bda51db55ef4753';

/// Coordinates atomic offline downloads (text + tafsir + reciter audio) for surahs and playlists.

abstract class _$OfflineDownloadsController
    extends $Notifier<OfflineDownloadsState> {
  OfflineDownloadsState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<OfflineDownloadsState, OfflineDownloadsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<OfflineDownloadsState, OfflineDownloadsState>,
              OfflineDownloadsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
