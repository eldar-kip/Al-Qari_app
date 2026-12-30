// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(surahOfDay)
final surahOfDayProvider = SurahOfDayProvider._();

final class SurahOfDayProvider
    extends
        $FunctionalProvider<
          AsyncValue<SurahOfDayData>,
          SurahOfDayData,
          FutureOr<SurahOfDayData>
        >
    with $FutureModifier<SurahOfDayData>, $FutureProvider<SurahOfDayData> {
  SurahOfDayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'surahOfDayProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$surahOfDayHash();

  @$internal
  @override
  $FutureProviderElement<SurahOfDayData> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SurahOfDayData> create(Ref ref) {
    return surahOfDay(ref);
  }
}

String _$surahOfDayHash() => r'10c2a944f381786d3787b25da3117bb774a06ca4';

@ProviderFor(dailyQuotes)
final dailyQuotesProvider = DailyQuotesProvider._();

final class DailyQuotesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<QuranQuote>>,
          List<QuranQuote>,
          FutureOr<List<QuranQuote>>
        >
    with $FutureModifier<List<QuranQuote>>, $FutureProvider<List<QuranQuote>> {
  DailyQuotesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dailyQuotesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dailyQuotesHash();

  @$internal
  @override
  $FutureProviderElement<List<QuranQuote>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<QuranQuote>> create(Ref ref) {
    return dailyQuotes(ref);
  }
}

String _$dailyQuotesHash() => r'7e338fee51b55e2c47539aaf021c395035141104';
