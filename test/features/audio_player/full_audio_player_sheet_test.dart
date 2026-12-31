import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/l10n/generated/app_localizations.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/audio_player/domain/entities/audio_player_state.dart';
import 'package:al_qari_mobile/features/audio_player/domain/repositories/audio_cache_repository.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/providers/audio_player_provider.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/widgets/full_audio_player_sheet.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:al_qari_mobile/features/quran/domain/repositories/quran_repository.dart';
import 'package:al_qari_mobile/features/quran/presentation/providers/quran_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'fake_audio_engine.dart';

class _MockQuranRepository extends Mock implements QuranRepository {}

class _MockAudioCacheRepository extends Mock implements AudioCacheRepository {}

void main() {
  const fatihaTimestamps = <int, AyahTimestamp>{
    1: AyahTimestamp(startSeconds: 0.0, endSeconds: 3.0),
    2: AyahTimestamp(startSeconds: 3.0, endSeconds: 6.0),
    3: AyahTimestamp(startSeconds: 6.0, endSeconds: 9.0),
  };
  const yusufTimestamps = <int, AyahTimestamp>{
    1: AyahTimestamp(startSeconds: 3.0, endSeconds: 10.0),
    2: AyahTimestamp(startSeconds: 10.0, endSeconds: 18.0),
  };

  // Track 0: Аль-Фатиха [1..3] = 9s
  // Track 1: Йусуф [1..2]       = 15s (3..18)
  // Combined whole playlist     = 24s
  const playlistQueue = <AudioQueueItem>[
    AudioQueueItem(
      surahId: 1,
      riwayahId: 'hafs',
      reciterId: 'abdul_hamid_ghraio_2025_yt_64k',
      surahName: 'Аль-Фатиха',
      reciterName: 'abdul hamid ghraio 2025 yt 64k',
      allowedAyahs: [1, 2, 3],
      timestamps: fatihaTimestamps,
    ),
    AudioQueueItem(
      surahId: 12,
      riwayahId: 'hafs',
      reciterId: 'abdul_hamid_ghraio_2025_yt_64k',
      surahName: 'Йусуф',
      reciterName: 'abdul hamid ghraio 2025 yt 64k',
      allowedAyahs: [1, 2],
      timestamps: yusufTimestamps,
    ),
  ];

  late FakeAudioEngine engine;
  late _MockQuranRepository quranRepo;
  late _MockAudioCacheRepository audioCacheRepo;
  late ProviderContainer container;

  setUp(() {
    engine = FakeAudioEngine();
    quranRepo = _MockQuranRepository();
    audioCacheRepo = _MockAudioCacheRepository();

    when(
      () => audioCacheRepo.getLocalFilePath(
        riwayahId: any(named: 'riwayahId'),
        reciterId: any(named: 'reciterId'),
        surahId: any(named: 'surahId'),
      ),
    ).thenAnswer((_) async => null);
    when(
      () => quranRepo.getAudioUrl(
        riwayahId: any(named: 'riwayahId'),
        reciterId: any(named: 'reciterId'),
        surahId: any(named: 'surahId'),
      ),
    ).thenAnswer((_) async => const Success('https://s3.example/track.mp3'));

    container = ProviderContainer(
      overrides: [
        audioEngineProvider.overrideWithValue(engine),
        quranRepositoryProvider.overrideWithValue(quranRepo),
        audioCacheRepositoryProvider.overrideWithValue(audioCacheRepo),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await engine.dispose();
  });

  Future<void> pumpSheet(WidgetTester tester) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark,
          locale: const Locale('ru'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Scaffold(body: FullAudioPlayerSheet()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'shows playlist title and full combined duration in wholePlaylist scope',
    (tester) async {
      await container
          .read(globalAudioControllerProvider.notifier)
          .playPlaylistQueue(
            playlistId: 'pl-rqw',
            playlistTitle: 'rqwrqwrqq',
            items: playlistQueue,
            startIndex: 1,
            startAyahNumber: 1,
            timelineScope: PlaylistTimelineScope.wholePlaylist,
          );

      await pumpSheet(tester);

      expect(find.text('rqwrqwrqq'), findsOneWidget);
      expect(
        find.text('Йусуф (2/2) • Аят 1 • abdul hamid ghraio 2025 yt 64k'),
        findsOneWidget,
      );
      expect(find.text('0:09'), findsOneWidget);
      expect(find.text('0:24'), findsOneWidget);
    },
  );

  testWidgets(
    'shows clean surah name and track-segment duration in track scope',
    (tester) async {
      await container
          .read(globalAudioControllerProvider.notifier)
          .playPlaylistQueue(
            playlistId: 'pl-rqw',
            playlistTitle: 'rqwrqwrqq',
            items: playlistQueue,
            startIndex: 1,
            startAyahNumber: 1,
            timelineScope: PlaylistTimelineScope.track,
          );

      await pumpSheet(tester);

      expect(find.text('Йусуф'), findsOneWidget);
      expect(find.text('rqwrqwrqq'), findsNothing);
      expect(find.text('Йусуф (2/2)'), findsNothing);
      expect(find.text('0:00'), findsOneWidget);
      expect(find.text('0:15'), findsOneWidget);
    },
  );
}
