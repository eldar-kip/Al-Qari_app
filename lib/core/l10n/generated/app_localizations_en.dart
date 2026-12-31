// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Al-Qari';

  @override
  String get navHome => 'Home';

  @override
  String get navQuran => 'Quran';

  @override
  String get navPlaylists => 'Playlists';

  @override
  String get navDownloads => 'Downloads';

  @override
  String get navProfile => 'Profile';

  @override
  String get navLogin => 'Sign In';

  @override
  String get commonBack => 'Back';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonRetry => 'Try Again';

  @override
  String get commonSave => 'Save';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonCopied => 'Copied!';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonShare => 'Share';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageRu => 'Русский';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get errorNetwork => 'Network error. Check your internet connection.';

  @override
  String get errorUnauthorized => 'Session expired. Please sign in again.';

  @override
  String get errorForbidden => 'You do not have permission for this action.';

  @override
  String get errorNotFound => 'Requested resource was not found.';

  @override
  String get errorServer =>
      'Server is currently unavailable. Please try again later.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get settingsStorageTitle => 'Offline Storage & Cache';

  @override
  String settingsAudioCacheSize(String sizeMb) {
    return 'Downloaded audio: $sizeMb MB';
  }

  @override
  String get settingsClearAudioCache => 'Clear downloaded audio';

  @override
  String get settingsClearDataCache => 'Clear text cache';

  @override
  String get settingsCacheCleared => 'Cache cleared';

  @override
  String get offlineDownloadSurah => 'Download surah audio';

  @override
  String get offlineDownloaded => 'Downloaded offline';

  @override
  String get offlineDeleteAudio => 'Remove downloaded audio';

  @override
  String get offlineDownloading => 'Downloading audio...';

  @override
  String get offlineDownloadComplete => 'Surah saved for offline listening!';

  @override
  String get offlineDownloadPlaylist => 'Download playlist';

  @override
  String get offlinePlaylistDownloadComplete =>
      'Playlist saved for offline listening!';

  @override
  String get offlineModeBadge => 'Offline';

  @override
  String get downloadsTabSurahs => 'Surahs';

  @override
  String get downloadsTabPlaylists => 'Playlists';

  @override
  String get downloadsSurahsEmpty =>
      'No downloaded surahs yet. Tap the download icon next to a surah.';

  @override
  String get downloadsPlaylistsEmpty =>
      'No downloaded playlists yet. Tap the download icon on a playlist card.';

  @override
  String get downloadsDeleteSurahTitle => 'Remove downloaded surah?';

  @override
  String get downloadsDeleteSurahBody =>
      'Text, tafsir, and audio (if not used by other downloads) will be removed from this device.';

  @override
  String get downloadsDeletePlaylistTitle => 'Remove downloaded playlist?';

  @override
  String get downloadsDeletePlaylistBody =>
      'The offline copy of this playlist will be removed from this device.';

  @override
  String get loginTitle => 'Sign in to Al-Qari';

  @override
  String get loginSubtitle =>
      'Enter your email and we will send you a passwordless magic link to sign in.';

  @override
  String get loginEmailLabel => 'Email address';

  @override
  String get loginEmailHint => 'you@example.com';

  @override
  String get loginEmailInvalid => 'Please enter a valid email address.';

  @override
  String get loginSendLink => 'Send Magic Link';

  @override
  String get loginSending => 'Sending...';

  @override
  String get loginSuccessTitle => 'Check your inbox!';

  @override
  String loginSuccessSubtitle(String email) {
    return 'We sent a sign-in link to $email. It expires in 15 minutes.';
  }

  @override
  String get loginHaveToken => 'Already have a link or token?';

  @override
  String get loginResend => 'Send again';

  @override
  String get verifyTitle => 'Verify Sign-In';

  @override
  String get verifySubtitle =>
      'Paste the magic link or token from your email to finish signing in.';

  @override
  String get verifyTokenLabel => 'Magic link or token';

  @override
  String get verifyTokenHint => 'https://.../auth/verify?token=... or UUID';

  @override
  String get verifyTokenRequired => 'Please enter a valid token or link.';

  @override
  String get verifySubmit => 'Verify & Sign In';

  @override
  String get verifyLoading => 'Verifying your sign-in link...';

  @override
  String get verifyInvalid => 'The link is invalid or has expired.';

  @override
  String get verifyBackToLogin => 'Back to Sign In';

  @override
  String get verifySuccessTitle => 'Sign-in complete!';

  @override
  String get verifySuccessSubtitle => 'You are now signed in to Al-Qari.';

  @override
  String get verifyReturnToApp => 'Return to app';

  @override
  String get verifyOpenProfile => 'Open profile';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileSubtitle => 'Manage your account settings';

  @override
  String get profileUserId => 'User ID';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileJoined => 'Joined';

  @override
  String get profileUsername => 'Username';

  @override
  String get profileUsernameHint => 'Enter username';

  @override
  String get profileUsernameInvalid =>
      'Only Latin letters, numbers, _ and - (1–24 chars).';

  @override
  String get profileUsernameTaken => 'This username is already taken.';

  @override
  String get profileUsernameSaved => 'Username updated';

  @override
  String get profileAvatarUpdated => 'Avatar updated';

  @override
  String get profileLogout => 'Sign Out';

  @override
  String get profileLogoutConfirmTitle => 'Sign out?';

  @override
  String get profileLogoutConfirmBody =>
      'You will need a new magic link to sign in again.';

  @override
  String get profileDeleteAccount => 'Delete Account';

  @override
  String get profileDeleteConfirmTitle => 'Delete account permanently?';

  @override
  String get profileDeleteConfirmBody =>
      'This action cannot be undone. Your profile data will be removed.';

  @override
  String get profileGuestTitle => 'You are not signed in';

  @override
  String get profileGuestSubtitle =>
      'Sign in to sync playlists and customize your profile.';

  @override
  String get profileBannedBanner => 'This account is banned.';

  @override
  String get profileBanAction => 'Ban User';

  @override
  String get profileUnbanAction => 'Unban User';

  @override
  String profileBanTitle(String username) {
    return 'Ban $username';
  }

  @override
  String get profileBanReasonLabel => 'Reason (optional)';

  @override
  String get profileBanReasonHint => 'Spam, rule violation...';

  @override
  String get roleUser => 'Member';

  @override
  String get rolePremium => 'Premium';

  @override
  String get roleModerator => 'Moderator';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get homeLastReadTitle => 'Continue Reading';

  @override
  String get homeLastReadSubtitle => 'Learning is your path to Hifz!';

  @override
  String get homeLastReadContinue => 'Continue';

  @override
  String get homeSurahOfDayTitle => 'Surah of the Day';

  @override
  String get homeSurahOfDaySubtitle => 'Recommended for reading today';

  @override
  String get homeQuotesTitle => 'Quotes';

  @override
  String get homeOpenSurah => 'Read Surah';

  @override
  String get quranSearchHint => 'Search surah by name or number...';

  @override
  String get quranReciter => 'Reciter';

  @override
  String get quranTranslation => 'Translation';

  @override
  String get quranTafsir => 'Tafsir';

  @override
  String get quranRiwayah => 'Riwayah';

  @override
  String get quranReaderSettings => 'Reader Settings';

  @override
  String get quranArabicFontSize => 'Arabic font size';

  @override
  String get quranShowTranscription => 'Show transcription';

  @override
  String get quranShowTranslation => 'Show translation';

  @override
  String get quranMeccan => 'Meccan';

  @override
  String get quranMedinan => 'Medinan';

  @override
  String quranVersesCount(int count) {
    return '$count verses';
  }

  @override
  String quranSelectedCount(int count) {
    return 'Selected: $count';
  }

  @override
  String get quranNoResults => 'No surahs match your search.';

  @override
  String get quranTafsirUnavailable => 'Tafsir is unavailable for this verse.';

  @override
  String get quranTranslationUnavailable => 'Translation is unavailable.';

  @override
  String get quranAudioStageNotice =>
      'Audio player will be connected in Stage 3.';

  @override
  String get quranQuickSaveStageNotice =>
      'Playlist saving will be connected in Stage 4.';

  @override
  String playerAyahLabel(int number) {
    return 'Ayah $number';
  }

  @override
  String get playerSpeed => 'Speed';

  @override
  String get playerRepeatOff => 'Repeat off';

  @override
  String get playerRepeatAyah => 'Repeat ayah';

  @override
  String get playerRepeatSurah => 'Repeat surah';

  @override
  String get playerPreviousAyah => 'Previous ayah';

  @override
  String get playerNextAyah => 'Next ayah';

  @override
  String get playerPlay => 'Play';

  @override
  String get playerPause => 'Pause';

  @override
  String get playerClose => 'Close player';

  @override
  String get playerAudioError => 'Failed to load audio stream.';

  @override
  String get playlistTabOwned => 'My Playlists';

  @override
  String get playlistTabShared => 'Shared';

  @override
  String get playlistTabDiscover => 'Discover';

  @override
  String get playlistCreate => 'New Playlist';

  @override
  String get playlistEdit => 'Edit Playlist';

  @override
  String get playlistGuestTitle => 'Sign in to use playlists';

  @override
  String get playlistGuestDesc =>
      'Create custom Quran study tracks, share them with others, and sync across devices.';

  @override
  String get playlistOwnedEmpty => 'You have not created any playlists yet.';

  @override
  String get playlistSharedEmpty =>
      'No playlists have been shared with you yet.';

  @override
  String get playlistDiscoverEmpty => 'No public playlists found.';

  @override
  String get playlistSearchHint =>
      'Search public playlists or paste invite token...';

  @override
  String get playlistSearchTip =>
      'Tip: Paste a private playlist UUID token and press enter to join.';

  @override
  String get playlistJoinSuccess => 'Joined playlist!';

  @override
  String get playlistPublic => 'Public';

  @override
  String get playlistPrivate => 'Private';

  @override
  String playlistByOwner(String owner) {
    return 'By $owner';
  }

  @override
  String get playlistRoleOwner => 'Owner';

  @override
  String get playlistRoleEditor => 'Editor';

  @override
  String get playlistRoleViewer => 'Viewer';

  @override
  String get playlistEmptyTracks => 'This playlist has no tracks yet.';

  @override
  String get playlistDeleteTitle => 'Delete playlist?';

  @override
  String get playlistDeleteBody =>
      'Are you sure you want to delete this playlist? This cannot be undone.';

  @override
  String get playlistFork => 'Fork to mine';

  @override
  String get playlistForkSuccess => 'Playlist copied to your library.';

  @override
  String get playlistShareTitle => 'Share Private Playlist';

  @override
  String get playlistShareRole => 'Access role';

  @override
  String get playlistShareExpires => 'Link expires in';

  @override
  String playlistShareHours(int hours) {
    return '${hours}h';
  }

  @override
  String get playlistShareGenerate => 'Generate Token';

  @override
  String get playlistShareTokenReady => 'Invite token generated';

  @override
  String get playlistMembersTitle => 'Members';

  @override
  String get playlistMembersEmpty => 'No collaborators yet.';

  @override
  String get playlistTitleLabel => 'Playlist title';

  @override
  String get playlistTitleHint => 'e.g. Morning Adhkar Surahs';

  @override
  String get playlistTitleRequired => 'Title is required (max 32 characters).';

  @override
  String get playlistMakePublic => 'Make public';

  @override
  String get playlistMakePublicDesc =>
      'Allow everyone to discover this playlist';

  @override
  String get playlistTracksHeader => 'Tracks';

  @override
  String get playlistAddTrack => 'Add Track';

  @override
  String get playlistSelectSurah => 'Surah';

  @override
  String get playlistAyahsLabel => 'Ayahs (optional)';

  @override
  String get playlistAyahsHint => 'e.g. 1-7, 255 (empty = full surah)';

  @override
  String get playlistFullSurah => 'Full surah';

  @override
  String get playlistNeedTrack => 'Add at least one track before saving.';

  @override
  String get playlistQuickSaveTitle => 'Save selection to playlist';

  @override
  String get playlistQuickSaveSuccess => 'Playlist saved!';

  @override
  String get playlistOpen => 'Open';

  @override
  String playlistTitleCopied(String title) {
    return 'Title copied: $title';
  }
}
