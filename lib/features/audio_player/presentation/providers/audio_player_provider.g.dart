// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audio_player_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(audioEngine)
final audioEngineProvider = AudioEngineProvider._();

final class AudioEngineProvider
    extends $FunctionalProvider<AudioEngine, AudioEngine, AudioEngine>
    with $Provider<AudioEngine> {
  AudioEngineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'audioEngineProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$audioEngineHash();

  @$internal
  @override
  $ProviderElement<AudioEngine> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AudioEngine create(Ref ref) {
    return audioEngine(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AudioEngine value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AudioEngine>(value),
    );
  }
}

String _$audioEngineHash() => r'9e71711d28de67aeada2a51f1179474eec914315';

@ProviderFor(audioCacheRepository)
final audioCacheRepositoryProvider = AudioCacheRepositoryProvider._();

final class AudioCacheRepositoryProvider
    extends
        $FunctionalProvider<
          AudioCacheRepository,
          AudioCacheRepository,
          AudioCacheRepository
        >
    with $Provider<AudioCacheRepository> {
  AudioCacheRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'audioCacheRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$audioCacheRepositoryHash();

  @$internal
  @override
  $ProviderElement<AudioCacheRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AudioCacheRepository create(Ref ref) {
    return audioCacheRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AudioCacheRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AudioCacheRepository>(value),
    );
  }
}

String _$audioCacheRepositoryHash() =>
    r'9a6584618af2dbea9e6eb477912f68a8effff859';

/// Coordinates offline surah MP3 downloads, deletions, and cache inspection.

@ProviderFor(AudioDownloadsController)
final audioDownloadsControllerProvider = AudioDownloadsControllerProvider._();

/// Coordinates offline surah MP3 downloads, deletions, and cache inspection.
final class AudioDownloadsControllerProvider
    extends $NotifierProvider<AudioDownloadsController, AudioDownloadsState> {
  /// Coordinates offline surah MP3 downloads, deletions, and cache inspection.
  AudioDownloadsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'audioDownloadsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$audioDownloadsControllerHash();

  @$internal
  @override
  AudioDownloadsController create() => AudioDownloadsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AudioDownloadsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AudioDownloadsState>(value),
    );
  }
}

String _$audioDownloadsControllerHash() =>
    r'84a85b303fa1622b7a7dd147ac6f5f1e21df69f4';

/// Coordinates offline surah MP3 downloads, deletions, and cache inspection.

abstract class _$AudioDownloadsController
    extends $Notifier<AudioDownloadsState> {
  AudioDownloadsState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AudioDownloadsState, AudioDownloadsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AudioDownloadsState, AudioDownloadsState>,
              AudioDownloadsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Global Quran audio playback controller with ayah timestamp sync, Hifz repeat,
/// playlist subset stepping, and presigned S3 URL TTL refresh.

@ProviderFor(GlobalAudioController)
final globalAudioControllerProvider = GlobalAudioControllerProvider._();

/// Global Quran audio playback controller with ayah timestamp sync, Hifz repeat,
/// playlist subset stepping, and presigned S3 URL TTL refresh.
final class GlobalAudioControllerProvider
    extends $NotifierProvider<GlobalAudioController, AudioPlayerState> {
  /// Global Quran audio playback controller with ayah timestamp sync, Hifz repeat,
  /// playlist subset stepping, and presigned S3 URL TTL refresh.
  GlobalAudioControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'globalAudioControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$globalAudioControllerHash();

  @$internal
  @override
  GlobalAudioController create() => GlobalAudioController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AudioPlayerState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AudioPlayerState>(value),
    );
  }
}

String _$globalAudioControllerHash() =>
    r'bac61d75e31dd7564f42bae4400383bf340c33b0';

/// Global Quran audio playback controller with ayah timestamp sync, Hifz repeat,
/// playlist subset stepping, and presigned S3 URL TTL refresh.

abstract class _$GlobalAudioController extends $Notifier<AudioPlayerState> {
  AudioPlayerState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AudioPlayerState, AudioPlayerState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AudioPlayerState, AudioPlayerState>,
              AudioPlayerState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
