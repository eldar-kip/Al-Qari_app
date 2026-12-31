// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playlist_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(playlistRemoteDataSource)
final playlistRemoteDataSourceProvider = PlaylistRemoteDataSourceProvider._();

final class PlaylistRemoteDataSourceProvider
    extends
        $FunctionalProvider<
          PlaylistRemoteDataSource,
          PlaylistRemoteDataSource,
          PlaylistRemoteDataSource
        >
    with $Provider<PlaylistRemoteDataSource> {
  PlaylistRemoteDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playlistRemoteDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playlistRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<PlaylistRemoteDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PlaylistRemoteDataSource create(Ref ref) {
    return playlistRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlaylistRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlaylistRemoteDataSource>(value),
    );
  }
}

String _$playlistRemoteDataSourceHash() =>
    r'8439cb56f9486470b6688280fc75e3af73937489';

@ProviderFor(playlistRepository)
final playlistRepositoryProvider = PlaylistRepositoryProvider._();

final class PlaylistRepositoryProvider
    extends
        $FunctionalProvider<
          PlaylistRepository,
          PlaylistRepository,
          PlaylistRepository
        >
    with $Provider<PlaylistRepository> {
  PlaylistRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playlistRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playlistRepositoryHash();

  @$internal
  @override
  $ProviderElement<PlaylistRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PlaylistRepository create(Ref ref) {
    return playlistRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlaylistRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlaylistRepository>(value),
    );
  }
}

String _$playlistRepositoryHash() =>
    r'458dee1b536be9a7693f113b66888eee72a91b7a';

/// Cache-first owned playlists list with background server sync when changes occur.

@ProviderFor(OwnedPlaylists)
final ownedPlaylistsProvider = OwnedPlaylistsProvider._();

/// Cache-first owned playlists list with background server sync when changes occur.
final class OwnedPlaylistsProvider
    extends $AsyncNotifierProvider<OwnedPlaylists, List<PlaylistEntity>> {
  /// Cache-first owned playlists list with background server sync when changes occur.
  OwnedPlaylistsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ownedPlaylistsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ownedPlaylistsHash();

  @$internal
  @override
  OwnedPlaylists create() => OwnedPlaylists();
}

String _$ownedPlaylistsHash() => r'd7876b7b053db1b7b2af38f134c369687e6f7c0d';

/// Cache-first owned playlists list with background server sync when changes occur.

abstract class _$OwnedPlaylists extends $AsyncNotifier<List<PlaylistEntity>> {
  FutureOr<List<PlaylistEntity>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<List<PlaylistEntity>>, List<PlaylistEntity>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<List<PlaylistEntity>>,
                List<PlaylistEntity>
              >,
              AsyncValue<List<PlaylistEntity>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Cache-first shared playlists list with background server sync when changes occur.

@ProviderFor(SharedPlaylists)
final sharedPlaylistsProvider = SharedPlaylistsProvider._();

/// Cache-first shared playlists list with background server sync when changes occur.
final class SharedPlaylistsProvider
    extends $AsyncNotifierProvider<SharedPlaylists, List<PlaylistEntity>> {
  /// Cache-first shared playlists list with background server sync when changes occur.
  SharedPlaylistsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharedPlaylistsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharedPlaylistsHash();

  @$internal
  @override
  SharedPlaylists create() => SharedPlaylists();
}

String _$sharedPlaylistsHash() => r'a1b9efc7a9f116bd95b7a5d1f1bd144d45ad894b';

/// Cache-first shared playlists list with background server sync when changes occur.

abstract class _$SharedPlaylists extends $AsyncNotifier<List<PlaylistEntity>> {
  FutureOr<List<PlaylistEntity>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<List<PlaylistEntity>>, List<PlaylistEntity>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<List<PlaylistEntity>>,
                List<PlaylistEntity>
              >,
              AsyncValue<List<PlaylistEntity>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(publicPlaylists)
final publicPlaylistsProvider = PublicPlaylistsFamily._();

final class PublicPlaylistsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PlaylistEntity>>,
          List<PlaylistEntity>,
          FutureOr<List<PlaylistEntity>>
        >
    with
        $FutureModifier<List<PlaylistEntity>>,
        $FutureProvider<List<PlaylistEntity>> {
  PublicPlaylistsProvider._({
    required PublicPlaylistsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'publicPlaylistsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$publicPlaylistsHash();

  @override
  String toString() {
    return r'publicPlaylistsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<PlaylistEntity>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<PlaylistEntity>> create(Ref ref) {
    final argument = this.argument as String;
    return publicPlaylists(ref, query: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PublicPlaylistsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$publicPlaylistsHash() => r'f48cf56f36b462187110587dc206c92aaac75c2d';

final class PublicPlaylistsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<PlaylistEntity>>, String> {
  PublicPlaylistsFamily._()
    : super(
        retry: null,
        name: r'publicPlaylistsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PublicPlaylistsProvider call({String query = ''}) =>
      PublicPlaylistsProvider._(argument: query, from: this);

  @override
  String toString() => r'publicPlaylistsProvider';
}

@ProviderFor(playlistDetail)
final playlistDetailProvider = PlaylistDetailFamily._();

final class PlaylistDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<PlaylistEntity>,
          PlaylistEntity,
          FutureOr<PlaylistEntity>
        >
    with $FutureModifier<PlaylistEntity>, $FutureProvider<PlaylistEntity> {
  PlaylistDetailProvider._({
    required PlaylistDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'playlistDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$playlistDetailHash();

  @override
  String toString() {
    return r'playlistDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<PlaylistEntity> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PlaylistEntity> create(Ref ref) {
    final argument = this.argument as String;
    return playlistDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PlaylistDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$playlistDetailHash() => r'7d2c578ad99f4ff959725a9c6c3cee8dba6a065a';

final class PlaylistDetailFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<PlaylistEntity>, String> {
  PlaylistDetailFamily._()
    : super(
        retry: null,
        name: r'playlistDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PlaylistDetailProvider call(String playlistId) =>
      PlaylistDetailProvider._(argument: playlistId, from: this);

  @override
  String toString() => r'playlistDetailProvider';
}

@ProviderFor(playlistMembers)
final playlistMembersProvider = PlaylistMembersFamily._();

final class PlaylistMembersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PlaylistMemberEntity>>,
          List<PlaylistMemberEntity>,
          FutureOr<List<PlaylistMemberEntity>>
        >
    with
        $FutureModifier<List<PlaylistMemberEntity>>,
        $FutureProvider<List<PlaylistMemberEntity>> {
  PlaylistMembersProvider._({
    required PlaylistMembersFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'playlistMembersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$playlistMembersHash();

  @override
  String toString() {
    return r'playlistMembersProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<PlaylistMemberEntity>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<PlaylistMemberEntity>> create(Ref ref) {
    final argument = this.argument as String;
    return playlistMembers(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PlaylistMembersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$playlistMembersHash() => r'96149bfce324bd519f838affaa70939b8519f87a';

final class PlaylistMembersFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<PlaylistMemberEntity>>,
          String
        > {
  PlaylistMembersFamily._()
    : super(
        retry: null,
        name: r'playlistMembersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PlaylistMembersProvider call(String playlistId) =>
      PlaylistMembersProvider._(argument: playlistId, from: this);

  @override
  String toString() => r'playlistMembersProvider';
}

/// Loads full [UnifiedSurah] content for a single decoded [PlaylistTrack] config.

@ProviderFor(playlistTrackSurah)
final playlistTrackSurahProvider = PlaylistTrackSurahFamily._();

/// Loads full [UnifiedSurah] content for a single decoded [PlaylistTrack] config.

final class PlaylistTrackSurahProvider
    extends
        $FunctionalProvider<
          AsyncValue<UnifiedSurah>,
          UnifiedSurah,
          FutureOr<UnifiedSurah>
        >
    with $FutureModifier<UnifiedSurah>, $FutureProvider<UnifiedSurah> {
  /// Loads full [UnifiedSurah] content for a single decoded [PlaylistTrack] config.
  PlaylistTrackSurahProvider._({
    required PlaylistTrackSurahFamily super.from,
    required ({
      int surahNumber,
      String riwayahId,
      String reciterId,
      String translationId,
      String tafsirId,
    })
    super.argument,
  }) : super(
         retry: null,
         name: r'playlistTrackSurahProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$playlistTrackSurahHash();

  @override
  String toString() {
    return r'playlistTrackSurahProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<UnifiedSurah> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<UnifiedSurah> create(Ref ref) {
    final argument =
        this.argument
            as ({
              int surahNumber,
              String riwayahId,
              String reciterId,
              String translationId,
              String tafsirId,
            });
    return playlistTrackSurah(
      ref,
      surahNumber: argument.surahNumber,
      riwayahId: argument.riwayahId,
      reciterId: argument.reciterId,
      translationId: argument.translationId,
      tafsirId: argument.tafsirId,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PlaylistTrackSurahProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$playlistTrackSurahHash() =>
    r'bd0cc5d3476b0fe334dd51afb45e2cc65daf1f0b';

/// Loads full [UnifiedSurah] content for a single decoded [PlaylistTrack] config.

final class PlaylistTrackSurahFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<UnifiedSurah>,
          ({
            int surahNumber,
            String riwayahId,
            String reciterId,
            String translationId,
            String tafsirId,
          })
        > {
  PlaylistTrackSurahFamily._()
    : super(
        retry: null,
        name: r'playlistTrackSurahProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Loads full [UnifiedSurah] content for a single decoded [PlaylistTrack] config.

  PlaylistTrackSurahProvider call({
    required int surahNumber,
    required String riwayahId,
    required String reciterId,
    required String translationId,
    required String tafsirId,
  }) => PlaylistTrackSurahProvider._(
    argument: (
      surahNumber: surahNumber,
      riwayahId: riwayahId,
      reciterId: reciterId,
      translationId: translationId,
      tafsirId: tafsirId,
    ),
    from: this,
  );

  @override
  String toString() => r'playlistTrackSurahProvider';
}

/// Mutation controller coordinating playlist CRUD, sharing, forking, and cache invalidation.
/// Kept alive because screens invoke its methods via `ref.read(...notifier)` across async gaps.

@ProviderFor(PlaylistActionsController)
final playlistActionsControllerProvider = PlaylistActionsControllerProvider._();

/// Mutation controller coordinating playlist CRUD, sharing, forking, and cache invalidation.
/// Kept alive because screens invoke its methods via `ref.read(...notifier)` across async gaps.
final class PlaylistActionsControllerProvider
    extends $NotifierProvider<PlaylistActionsController, void> {
  /// Mutation controller coordinating playlist CRUD, sharing, forking, and cache invalidation.
  /// Kept alive because screens invoke its methods via `ref.read(...notifier)` across async gaps.
  PlaylistActionsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playlistActionsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playlistActionsControllerHash();

  @$internal
  @override
  PlaylistActionsController create() => PlaylistActionsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$playlistActionsControllerHash() =>
    r'8e976ef0dceb2a88a4d348d22fb6428cfb634656';

/// Mutation controller coordinating playlist CRUD, sharing, forking, and cache invalidation.
/// Kept alive because screens invoke its methods via `ref.read(...notifier)` across async gaps.

abstract class _$PlaylistActionsController extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
