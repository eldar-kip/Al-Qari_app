import 'dart:io';

import 'package:al_qari_mobile/features/audio_player/domain/repositories/audio_cache_repository.dart';
import 'package:al_qari_mobile/features/downloads/data/file_offline_downloads_repository.dart';
import 'package:al_qari_mobile/features/downloads/domain/entities/offline_downloads.dart';
import 'package:al_qari_mobile/features/downloads/presentation/providers/offline_downloads_provider.dart';
import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:flutter_test/flutter_test.dart';

UnifiedSurah _sampleSurah(int id, {String name = 'Аль-Фатиха'}) {
  return UnifiedSurah(
    id: id,
    name: name,
    nameArabic: 'الفاتحة',
    revelationType: RevelationType.meccan,
    versesCount: 1,
    ayahs: const [
      UnifiedAyah(
        number: 1,
        arabic: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
        translation: 'Во имя Аллаха!',
        transcription: 'Бисмиллях',
        tafsir: 'Тафсир Ас-Саади',
        timestamp: AyahTimestamp(startSeconds: 0.0, endSeconds: 4.5),
      ),
    ],
  );
}

void main() {
  late Directory tempDir;
  late FileOfflineDownloadsRepository repo;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('alqari_private_dl_');
    repo = FileOfflineDownloadsRepository(
      directoryResolver: () async => tempDir,
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'creates .nomedia marker and persists/deletes surah packs atomically',
    () async {
      final packId = surahOfflinePackId(
        surahId: 1,
        riwayahId: 'hafs',
        languageId: 'ru',
        tafsirId: 'ru-tafseer-al-saddi',
        reciterId: 'sufi_64k',
      );
      final pack = DownloadedSurahPack(
        packId: packId,
        surah: _sampleSurah(1),
        riwayahId: 'hafs',
        languageId: 'ru',
        tafsirId: 'ru-tafseer-al-saddi',
        reciterId: 'sufi_64k',
        downloadedAt: DateTime.utc(2026, 6, 1),
      );

      await repo.saveDownloadedSurah(pack);

      expect(await File('${tempDir.path}/.nomedia').exists(), isTrue);
      expect(await repo.getTotalBytes(), greaterThan(0));

      final loaded = await repo.getDownloadedSurah(packId);
      expect(loaded, isNotNull);
      expect(loaded!.surah.name, 'Аль-Фатиха');
      expect(loaded.surah.ayahs.first.tafsir, 'Тафсир Ас-Саади');
      expect(loaded.surah.ayahs.first.timestamp?.endSeconds, 4.5);

      await repo.deleteDownloadedSurah(packId);
      expect(await repo.getDownloadedSurah(packId), isNull);
    },
  );

  test(
    'persists and deletes downloaded playlist packs with track snapshots',
    () async {
      final pl = PlaylistEntity(
        id: 'pl-off-1',
        title: 'Утреннее чтение',
        data: r'1%hafs$sufi_64k@ru#ru-tafseer-al-saddi:1',
        isPublic: false,
        createdAt: DateTime.utc(2026, 6, 1),
        updatedAt: DateTime.utc(2026, 6, 1),
        owner: const PlaylistOwner(id: 'u-1', username: 'eldar'),
        role: PlaylistRole.owner,
      );
      final pack = DownloadedPlaylistPack(
        playlist: pl,
        tracks: [
          DownloadedPlaylistTrackSnapshot(
            track: pl.tracks.first,
            surah: _sampleSurah(1),
          ),
        ],
        downloadedAt: DateTime.utc(2026, 6, 2),
      );

      await repo.saveDownloadedPlaylist(pack);
      final list = await repo.listDownloadedPlaylists();
      expect(list, hasLength(1));
      expect(list.first.playlist.title, 'Утреннее чтение');
      expect(
        list.first.tracks.first.surah.ayahs.first.tafsir,
        'Тафсир Ас-Саади',
      );

      await repo.deleteDownloadedPlaylist('pl-off-1');
      expect(await repo.listDownloadedPlaylists(), isEmpty);
    },
  );

  test(
    'isSurahDownloaded and isPlaylistDownloaded require BOTH text AND audio',
    () {
      final packId = surahOfflinePackId(
        surahId: 1,
        riwayahId: 'hafs',
        languageId: 'ru',
        tafsirId: 'ru-tafseer-al-saddi',
        reciterId: 'sufi_64k',
      );
      final audioKey = audioCacheKey(
        riwayahId: 'hafs',
        reciterId: 'sufi_64k',
        surahId: 1,
      );
      final surahPack = DownloadedSurahPack(
        packId: packId,
        surah: _sampleSurah(1),
        riwayahId: 'hafs',
        languageId: 'ru',
        tafsirId: 'ru-tafseer-al-saddi',
        reciterId: 'sufi_64k',
        downloadedAt: DateTime.utc(2026, 6, 1),
      );
      final pl = PlaylistEntity(
        id: 'pl-1',
        title: 'Test',
        data: r'1%hafs$sufi_64k@ru#ru-tafseer-al-saddi:1',
        isPublic: true,
        createdAt: DateTime.utc(2026, 6, 1),
        updatedAt: DateTime.utc(2026, 6, 1),
      );
      final plPack = DownloadedPlaylistPack(
        playlist: pl,
        tracks: [
          DownloadedPlaylistTrackSnapshot(
            track: pl.tracks.first,
            surah: _sampleSurah(1),
          ),
        ],
        downloadedAt: DateTime.utc(2026, 6, 1),
      );

      final textOnlyState = OfflineDownloadsState(
        surahsByPackId: {packId: surahPack},
        playlistsById: {'pl-1': plPack},
        availableAudioKeys: const <String>{},
      );
      expect(
        textOnlyState.isSurahDownloaded(
          surahId: 1,
          riwayahId: 'hafs',
          languageId: 'ru',
          tafsirId: 'ru-tafseer-al-saddi',
          reciterId: 'sufi_64k',
        ),
        isFalse,
      );
      expect(textOnlyState.isPlaylistDownloaded('pl-1'), isFalse);

      final completeState = textOnlyState.copyWith(
        availableAudioKeys: {audioKey},
      );
      expect(
        completeState.isSurahDownloaded(
          surahId: 1,
          riwayahId: 'hafs',
          languageId: 'ru',
          tafsirId: 'ru-tafseer-al-saddi',
          reciterId: 'sufi_64k',
        ),
        isTrue,
      );
      expect(completeState.isPlaylistDownloaded('pl-1'), isTrue);
    },
  );
}
