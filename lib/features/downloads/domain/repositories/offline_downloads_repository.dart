import 'package:al_qari_mobile/features/downloads/domain/entities/offline_downloads.dart';

/// Domain contract for private, app-sandboxed offline surah & playlist packs.
abstract interface class OfflineDownloadsRepository {
  Future<List<DownloadedSurahPack>> listDownloadedSurahs();

  Future<DownloadedSurahPack?> getDownloadedSurah(String packId);

  Future<void> saveDownloadedSurah(DownloadedSurahPack pack);

  Future<void> deleteDownloadedSurah(String packId);

  Future<List<DownloadedPlaylistPack>> listDownloadedPlaylists();

  Future<DownloadedPlaylistPack?> getDownloadedPlaylist(String playlistId);

  Future<void> saveDownloadedPlaylist(DownloadedPlaylistPack pack);

  Future<void> deleteDownloadedPlaylist(String playlistId);

  Future<int> getTotalBytes();

  Future<void> clearAll();
}
