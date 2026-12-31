// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quran_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(quranRemoteDataSource)
final quranRemoteDataSourceProvider = QuranRemoteDataSourceProvider._();

final class QuranRemoteDataSourceProvider
    extends
        $FunctionalProvider<
          QuranRemoteDataSource,
          QuranRemoteDataSource,
          QuranRemoteDataSource
        >
    with $Provider<QuranRemoteDataSource> {
  QuranRemoteDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'quranRemoteDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$quranRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<QuranRemoteDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  QuranRemoteDataSource create(Ref ref) {
    return quranRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(QuranRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<QuranRemoteDataSource>(value),
    );
  }
}

String _$quranRemoteDataSourceHash() =>
    r'1f33704eda576a594c71f60b345bc518cabea8b0';

@ProviderFor(quranRepository)
final quranRepositoryProvider = QuranRepositoryProvider._();

final class QuranRepositoryProvider
    extends
        $FunctionalProvider<QuranRepository, QuranRepository, QuranRepository>
    with $Provider<QuranRepository> {
  QuranRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'quranRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$quranRepositoryHash();

  @$internal
  @override
  $ProviderElement<QuranRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  QuranRepository create(Ref ref) {
    return quranRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(QuranRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<QuranRepository>(value),
    );
  }
}

String _$quranRepositoryHash() => r'5a0808b80b759376affe5c7605041e235e0f27a0';

@ProviderFor(quranMetadata)
final quranMetadataProvider = QuranMetadataProvider._();

final class QuranMetadataProvider
    extends
        $FunctionalProvider<
          AsyncValue<QuranMetadata>,
          QuranMetadata,
          FutureOr<QuranMetadata>
        >
    with $FutureModifier<QuranMetadata>, $FutureProvider<QuranMetadata> {
  QuranMetadataProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'quranMetadataProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$quranMetadataHash();

  @$internal
  @override
  $FutureProviderElement<QuranMetadata> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<QuranMetadata> create(Ref ref) {
    return quranMetadata(ref);
  }
}

String _$quranMetadataHash() => r'660ca6c1697f76d0832794167dab483fbe110f8d';

/// Persistent user preferences for riwayah, reciter, translation, tafsir, and font size.

@ProviderFor(QuranReaderSettingsNotifier)
final quranReaderSettingsProvider = QuranReaderSettingsNotifierProvider._();

/// Persistent user preferences for riwayah, reciter, translation, tafsir, and font size.
final class QuranReaderSettingsNotifierProvider
    extends
        $NotifierProvider<QuranReaderSettingsNotifier, QuranReaderSettings> {
  /// Persistent user preferences for riwayah, reciter, translation, tafsir, and font size.
  QuranReaderSettingsNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'quranReaderSettingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$quranReaderSettingsNotifierHash();

  @$internal
  @override
  QuranReaderSettingsNotifier create() => QuranReaderSettingsNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(QuranReaderSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<QuranReaderSettings>(value),
    );
  }
}

String _$quranReaderSettingsNotifierHash() =>
    r'06b3b50fea609f243f007d270fcd85b7d5068c00';

/// Persistent user preferences for riwayah, reciter, translation, tafsir, and font size.

abstract class _$QuranReaderSettingsNotifier
    extends $Notifier<QuranReaderSettings> {
  QuranReaderSettings build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<QuranReaderSettings, QuranReaderSettings>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<QuranReaderSettings, QuranReaderSettings>,
              QuranReaderSettings,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Fetches the lightweight 114-surah list for the active riwayah + language.

@ProviderFor(surahSummaries)
final surahSummariesProvider = SurahSummariesProvider._();

/// Fetches the lightweight 114-surah list for the active riwayah + language.

final class SurahSummariesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SurahSummary>>,
          List<SurahSummary>,
          FutureOr<List<SurahSummary>>
        >
    with
        $FutureModifier<List<SurahSummary>>,
        $FutureProvider<List<SurahSummary>> {
  /// Fetches the lightweight 114-surah list for the active riwayah + language.
  SurahSummariesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'surahSummariesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$surahSummariesHash();

  @$internal
  @override
  $FutureProviderElement<List<SurahSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<SurahSummary>> create(Ref ref) {
    return surahSummaries(ref);
  }
}

String _$surahSummariesHash() => r'd7c5b2770f8f909e78d209bea22f9605abe44dab';

/// Fetches full consolidated surah content for [surahId] using active reader settings.

@ProviderFor(unifiedSurah)
final unifiedSurahProvider = UnifiedSurahFamily._();

/// Fetches full consolidated surah content for [surahId] using active reader settings.

final class UnifiedSurahProvider
    extends
        $FunctionalProvider<
          AsyncValue<UnifiedSurah>,
          UnifiedSurah,
          FutureOr<UnifiedSurah>
        >
    with $FutureModifier<UnifiedSurah>, $FutureProvider<UnifiedSurah> {
  /// Fetches full consolidated surah content for [surahId] using active reader settings.
  UnifiedSurahProvider._({
    required UnifiedSurahFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'unifiedSurahProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$unifiedSurahHash();

  @override
  String toString() {
    return r'unifiedSurahProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<UnifiedSurah> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<UnifiedSurah> create(Ref ref) {
    final argument = this.argument as int;
    return unifiedSurah(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is UnifiedSurahProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$unifiedSurahHash() => r'd7f1e1f3a21c70274b39d6da7d6060d5c81ec6ad';

/// Fetches full consolidated surah content for [surahId] using active reader settings.

final class UnifiedSurahFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<UnifiedSurah>, int> {
  UnifiedSurahFamily._()
    : super(
        retry: null,
        name: r'unifiedSurahProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Fetches full consolidated surah content for [surahId] using active reader settings.

  UnifiedSurahProvider call(int surahId) =>
      UnifiedSurahProvider._(argument: surahId, from: this);

  @override
  String toString() => r'unifiedSurahProvider';
}

/// Persists and exposes the user's last reading position across sessions.
/// Returns `null` on fresh launch before the user has opened any surah.

@ProviderFor(LastReadNotifier)
final lastReadProvider = LastReadNotifierProvider._();

/// Persists and exposes the user's last reading position across sessions.
/// Returns `null` on fresh launch before the user has opened any surah.
final class LastReadNotifierProvider
    extends $NotifierProvider<LastReadNotifier, LastReadProgress?> {
  /// Persists and exposes the user's last reading position across sessions.
  /// Returns `null` on fresh launch before the user has opened any surah.
  LastReadNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lastReadProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lastReadNotifierHash();

  @$internal
  @override
  LastReadNotifier create() => LastReadNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LastReadProgress? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LastReadProgress?>(value),
    );
  }
}

String _$lastReadNotifierHash() => r'0e90a08fbae285f381ca1f2501529bd6a37a429b';

/// Persists and exposes the user's last reading position across sessions.
/// Returns `null` on fresh launch before the user has opened any surah.

abstract class _$LastReadNotifier extends $Notifier<LastReadProgress?> {
  LastReadProgress? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<LastReadProgress?, LastReadProgress?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LastReadProgress?, LastReadProgress?>,
              LastReadProgress?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
