/// Centralized route path constants for `go_router`.
abstract final class AppRoutes {
  static const String home = '/home';
  static const String quran = '/quran';
  static const String surah = '/quran/:id';
  static const String playlists = '/playlists';
  static const String playlistCreate = '/playlists/create';
  static const String playlistDetail = '/playlists/:id';
  static const String playlistEdit = '/playlists/:id/edit';
  static const String downloads = '/downloads';
  static const String downloadedSurah = '/downloads/surah/:packId';
  static const String downloadedPlaylist = '/downloads/playlist/:id';
  static const String profile = '/profile/:id';
  static const String login = '/login';
  static const String authVerify = '/auth/verify';
  static const String settings = '/settings';
}
