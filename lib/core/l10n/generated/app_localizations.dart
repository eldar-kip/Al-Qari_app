import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Al-Qari'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get navQuran;

  /// No description provided for @navPlaylists.
  ///
  /// In en, this message translates to:
  /// **'Playlists'**
  String get navPlaylists;

  /// No description provided for @navDownloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get navDownloads;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get navLogin;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get commonRetry;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied!'**
  String get commonCopied;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get commonLoading;

  /// No description provided for @commonClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// No description provided for @commonShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get commonShare;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageRu.
  ///
  /// In en, this message translates to:
  /// **'Русский'**
  String get settingsLanguageRu;

  /// No description provided for @settingsLanguageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEn;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error. Check your internet connection.'**
  String get errorNetwork;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please sign in again.'**
  String get errorUnauthorized;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission for this action.'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Requested resource was not found.'**
  String get errorNotFound;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Server is currently unavailable. Please try again later.'**
  String get errorServer;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// No description provided for @settingsStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline Storage & Cache'**
  String get settingsStorageTitle;

  /// No description provided for @settingsAudioCacheSize.
  ///
  /// In en, this message translates to:
  /// **'Downloaded audio: {sizeMb} MB'**
  String settingsAudioCacheSize(String sizeMb);

  /// No description provided for @settingsClearAudioCache.
  ///
  /// In en, this message translates to:
  /// **'Clear downloaded audio'**
  String get settingsClearAudioCache;

  /// No description provided for @settingsClearDataCache.
  ///
  /// In en, this message translates to:
  /// **'Clear text cache'**
  String get settingsClearDataCache;

  /// No description provided for @settingsCacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared'**
  String get settingsCacheCleared;

  /// No description provided for @offlineDownloadSurah.
  ///
  /// In en, this message translates to:
  /// **'Download surah audio'**
  String get offlineDownloadSurah;

  /// No description provided for @offlineDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded offline'**
  String get offlineDownloaded;

  /// No description provided for @offlineDeleteAudio.
  ///
  /// In en, this message translates to:
  /// **'Remove downloaded audio'**
  String get offlineDeleteAudio;

  /// No description provided for @offlineDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading audio...'**
  String get offlineDownloading;

  /// No description provided for @offlineDownloadComplete.
  ///
  /// In en, this message translates to:
  /// **'Surah saved for offline listening!'**
  String get offlineDownloadComplete;

  /// No description provided for @offlineDownloadPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Download playlist'**
  String get offlineDownloadPlaylist;

  /// No description provided for @offlinePlaylistDownloadComplete.
  ///
  /// In en, this message translates to:
  /// **'Playlist saved for offline listening!'**
  String get offlinePlaylistDownloadComplete;

  /// No description provided for @offlineModeBadge.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offlineModeBadge;

  /// No description provided for @downloadsTabSurahs.
  ///
  /// In en, this message translates to:
  /// **'Surahs'**
  String get downloadsTabSurahs;

  /// No description provided for @downloadsTabPlaylists.
  ///
  /// In en, this message translates to:
  /// **'Playlists'**
  String get downloadsTabPlaylists;

  /// No description provided for @downloadsSurahsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No downloaded surahs yet. Tap the download icon next to a surah.'**
  String get downloadsSurahsEmpty;

  /// No description provided for @downloadsPlaylistsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No downloaded playlists yet. Tap the download icon on a playlist card.'**
  String get downloadsPlaylistsEmpty;

  /// No description provided for @downloadsDeleteSurahTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove downloaded surah?'**
  String get downloadsDeleteSurahTitle;

  /// No description provided for @downloadsDeleteSurahBody.
  ///
  /// In en, this message translates to:
  /// **'Text, tafsir, and audio (if not used by other downloads) will be removed from this device.'**
  String get downloadsDeleteSurahBody;

  /// No description provided for @downloadsDeletePlaylistTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove downloaded playlist?'**
  String get downloadsDeletePlaylistTitle;

  /// No description provided for @downloadsDeletePlaylistBody.
  ///
  /// In en, this message translates to:
  /// **'The offline copy of this playlist will be removed from this device.'**
  String get downloadsDeletePlaylistBody;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Al-Qari'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we will send you a passwordless magic link to sign in.'**
  String get loginSubtitle;

  /// No description provided for @loginEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get loginEmailLabel;

  /// No description provided for @loginEmailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get loginEmailHint;

  /// No description provided for @loginEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get loginEmailInvalid;

  /// No description provided for @loginSendLink.
  ///
  /// In en, this message translates to:
  /// **'Send Magic Link'**
  String get loginSendLink;

  /// No description provided for @loginSending.
  ///
  /// In en, this message translates to:
  /// **'Sending...'**
  String get loginSending;

  /// No description provided for @loginSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox!'**
  String get loginSuccessTitle;

  /// No description provided for @loginSuccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We sent a sign-in link to {email}. It expires in 15 minutes.'**
  String loginSuccessSubtitle(String email);

  /// No description provided for @loginHaveToken.
  ///
  /// In en, this message translates to:
  /// **'Already have a link or token?'**
  String get loginHaveToken;

  /// No description provided for @loginResend.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get loginResend;

  /// No description provided for @verifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Sign-In'**
  String get verifyTitle;

  /// No description provided for @verifySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Paste the magic link or token from your email to finish signing in.'**
  String get verifySubtitle;

  /// No description provided for @verifyTokenLabel.
  ///
  /// In en, this message translates to:
  /// **'Magic link or token'**
  String get verifyTokenLabel;

  /// No description provided for @verifyTokenHint.
  ///
  /// In en, this message translates to:
  /// **'https://.../auth/verify?token=... or UUID'**
  String get verifyTokenHint;

  /// No description provided for @verifyTokenRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid token or link.'**
  String get verifyTokenRequired;

  /// No description provided for @verifySubmit.
  ///
  /// In en, this message translates to:
  /// **'Verify & Sign In'**
  String get verifySubmit;

  /// No description provided for @verifyLoading.
  ///
  /// In en, this message translates to:
  /// **'Verifying your sign-in link...'**
  String get verifyLoading;

  /// No description provided for @verifyInvalid.
  ///
  /// In en, this message translates to:
  /// **'The link is invalid or has expired.'**
  String get verifyInvalid;

  /// No description provided for @verifyBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Sign In'**
  String get verifyBackToLogin;

  /// No description provided for @verifySuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign-in complete!'**
  String get verifySuccessTitle;

  /// No description provided for @verifySuccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You are now signed in to Al-Qari.'**
  String get verifySuccessSubtitle;

  /// No description provided for @verifyReturnToApp.
  ///
  /// In en, this message translates to:
  /// **'Return to app'**
  String get verifyReturnToApp;

  /// No description provided for @verifyOpenProfile.
  ///
  /// In en, this message translates to:
  /// **'Open profile'**
  String get verifyOpenProfile;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your account settings'**
  String get profileSubtitle;

  /// No description provided for @profileUserId.
  ///
  /// In en, this message translates to:
  /// **'User ID'**
  String get profileUserId;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profileJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get profileJoined;

  /// No description provided for @profileUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get profileUsername;

  /// No description provided for @profileUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter username'**
  String get profileUsernameHint;

  /// No description provided for @profileUsernameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Only Latin letters, numbers, _ and - (1–24 chars).'**
  String get profileUsernameInvalid;

  /// No description provided for @profileUsernameTaken.
  ///
  /// In en, this message translates to:
  /// **'This username is already taken.'**
  String get profileUsernameTaken;

  /// No description provided for @profileUsernameSaved.
  ///
  /// In en, this message translates to:
  /// **'Username updated'**
  String get profileUsernameSaved;

  /// No description provided for @profileAvatarUpdated.
  ///
  /// In en, this message translates to:
  /// **'Avatar updated'**
  String get profileAvatarUpdated;

  /// No description provided for @profileLogout.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get profileLogout;

  /// No description provided for @profileLogoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get profileLogoutConfirmTitle;

  /// No description provided for @profileLogoutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You will need a new magic link to sign in again.'**
  String get profileLogoutConfirmBody;

  /// No description provided for @profileDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get profileDeleteAccount;

  /// No description provided for @profileDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account permanently?'**
  String get profileDeleteConfirmTitle;

  /// No description provided for @profileDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone. Your profile data will be removed.'**
  String get profileDeleteConfirmBody;

  /// No description provided for @profileGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'You are not signed in'**
  String get profileGuestTitle;

  /// No description provided for @profileGuestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to sync playlists and customize your profile.'**
  String get profileGuestSubtitle;

  /// No description provided for @profileBannedBanner.
  ///
  /// In en, this message translates to:
  /// **'This account is banned.'**
  String get profileBannedBanner;

  /// No description provided for @profileBanAction.
  ///
  /// In en, this message translates to:
  /// **'Ban User'**
  String get profileBanAction;

  /// No description provided for @profileUnbanAction.
  ///
  /// In en, this message translates to:
  /// **'Unban User'**
  String get profileUnbanAction;

  /// No description provided for @profileBanTitle.
  ///
  /// In en, this message translates to:
  /// **'Ban {username}'**
  String profileBanTitle(String username);

  /// No description provided for @profileBanReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get profileBanReasonLabel;

  /// No description provided for @profileBanReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Spam, rule violation...'**
  String get profileBanReasonHint;

  /// No description provided for @roleUser.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get roleUser;

  /// No description provided for @rolePremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get rolePremium;

  /// No description provided for @roleModerator.
  ///
  /// In en, this message translates to:
  /// **'Moderator'**
  String get roleModerator;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @homeLastReadTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue Reading'**
  String get homeLastReadTitle;

  /// No description provided for @homeLastReadSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Learning is your path to Hifz!'**
  String get homeLastReadSubtitle;

  /// No description provided for @homeLastReadContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get homeLastReadContinue;

  /// No description provided for @homeSurahOfDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Surah of the Day'**
  String get homeSurahOfDayTitle;

  /// No description provided for @homeSurahOfDaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Recommended for reading today'**
  String get homeSurahOfDaySubtitle;

  /// No description provided for @homeQuotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Quotes'**
  String get homeQuotesTitle;

  /// No description provided for @homeOpenSurah.
  ///
  /// In en, this message translates to:
  /// **'Read Surah'**
  String get homeOpenSurah;

  /// No description provided for @quranSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search surah by name or number...'**
  String get quranSearchHint;

  /// No description provided for @quranReciter.
  ///
  /// In en, this message translates to:
  /// **'Reciter'**
  String get quranReciter;

  /// No description provided for @quranTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get quranTranslation;

  /// No description provided for @quranTafsir.
  ///
  /// In en, this message translates to:
  /// **'Tafsir'**
  String get quranTafsir;

  /// No description provided for @quranRiwayah.
  ///
  /// In en, this message translates to:
  /// **'Riwayah'**
  String get quranRiwayah;

  /// No description provided for @quranReaderSettings.
  ///
  /// In en, this message translates to:
  /// **'Reader Settings'**
  String get quranReaderSettings;

  /// No description provided for @quranArabicFontSize.
  ///
  /// In en, this message translates to:
  /// **'Arabic font size'**
  String get quranArabicFontSize;

  /// No description provided for @quranShowTranscription.
  ///
  /// In en, this message translates to:
  /// **'Show transcription'**
  String get quranShowTranscription;

  /// No description provided for @quranShowTranslation.
  ///
  /// In en, this message translates to:
  /// **'Show translation'**
  String get quranShowTranslation;

  /// No description provided for @quranMeccan.
  ///
  /// In en, this message translates to:
  /// **'Meccan'**
  String get quranMeccan;

  /// No description provided for @quranMedinan.
  ///
  /// In en, this message translates to:
  /// **'Medinan'**
  String get quranMedinan;

  /// No description provided for @quranVersesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} verses'**
  String quranVersesCount(int count);

  /// No description provided for @quranSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'Selected: {count}'**
  String quranSelectedCount(int count);

  /// No description provided for @quranNoResults.
  ///
  /// In en, this message translates to:
  /// **'No surahs match your search.'**
  String get quranNoResults;

  /// No description provided for @quranTafsirUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Tafsir is unavailable for this verse.'**
  String get quranTafsirUnavailable;

  /// No description provided for @quranTranslationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Translation is unavailable.'**
  String get quranTranslationUnavailable;

  /// No description provided for @quranAudioStageNotice.
  ///
  /// In en, this message translates to:
  /// **'Audio player will be connected in Stage 3.'**
  String get quranAudioStageNotice;

  /// No description provided for @quranQuickSaveStageNotice.
  ///
  /// In en, this message translates to:
  /// **'Playlist saving will be connected in Stage 4.'**
  String get quranQuickSaveStageNotice;

  /// No description provided for @playerAyahLabel.
  ///
  /// In en, this message translates to:
  /// **'Ayah {number}'**
  String playerAyahLabel(int number);

  /// No description provided for @playerSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get playerSpeed;

  /// No description provided for @playerRepeatOff.
  ///
  /// In en, this message translates to:
  /// **'Repeat off'**
  String get playerRepeatOff;

  /// No description provided for @playerRepeatAyah.
  ///
  /// In en, this message translates to:
  /// **'Repeat ayah'**
  String get playerRepeatAyah;

  /// No description provided for @playerRepeatSurah.
  ///
  /// In en, this message translates to:
  /// **'Repeat surah'**
  String get playerRepeatSurah;

  /// No description provided for @playerPreviousAyah.
  ///
  /// In en, this message translates to:
  /// **'Previous ayah'**
  String get playerPreviousAyah;

  /// No description provided for @playerNextAyah.
  ///
  /// In en, this message translates to:
  /// **'Next ayah'**
  String get playerNextAyah;

  /// No description provided for @playerPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playerPlay;

  /// No description provided for @playerPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get playerPause;

  /// No description provided for @playerClose.
  ///
  /// In en, this message translates to:
  /// **'Close player'**
  String get playerClose;

  /// No description provided for @playerAudioError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load audio stream.'**
  String get playerAudioError;

  /// No description provided for @playlistTabOwned.
  ///
  /// In en, this message translates to:
  /// **'My Playlists'**
  String get playlistTabOwned;

  /// No description provided for @playlistTabShared.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get playlistTabShared;

  /// No description provided for @playlistTabDiscover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get playlistTabDiscover;

  /// No description provided for @playlistCreate.
  ///
  /// In en, this message translates to:
  /// **'New Playlist'**
  String get playlistCreate;

  /// No description provided for @playlistEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Playlist'**
  String get playlistEdit;

  /// No description provided for @playlistGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to use playlists'**
  String get playlistGuestTitle;

  /// No description provided for @playlistGuestDesc.
  ///
  /// In en, this message translates to:
  /// **'Create custom Quran study tracks, share them with others, and sync across devices.'**
  String get playlistGuestDesc;

  /// No description provided for @playlistOwnedEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have not created any playlists yet.'**
  String get playlistOwnedEmpty;

  /// No description provided for @playlistSharedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No playlists have been shared with you yet.'**
  String get playlistSharedEmpty;

  /// No description provided for @playlistDiscoverEmpty.
  ///
  /// In en, this message translates to:
  /// **'No public playlists found.'**
  String get playlistDiscoverEmpty;

  /// No description provided for @playlistSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search public playlists or paste invite token...'**
  String get playlistSearchHint;

  /// No description provided for @playlistSearchTip.
  ///
  /// In en, this message translates to:
  /// **'Tip: Paste a private playlist UUID token and press enter to join.'**
  String get playlistSearchTip;

  /// No description provided for @playlistJoinSuccess.
  ///
  /// In en, this message translates to:
  /// **'Joined playlist!'**
  String get playlistJoinSuccess;

  /// No description provided for @playlistPublic.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get playlistPublic;

  /// No description provided for @playlistPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get playlistPrivate;

  /// No description provided for @playlistByOwner.
  ///
  /// In en, this message translates to:
  /// **'By {owner}'**
  String playlistByOwner(String owner);

  /// No description provided for @playlistRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get playlistRoleOwner;

  /// No description provided for @playlistRoleEditor.
  ///
  /// In en, this message translates to:
  /// **'Editor'**
  String get playlistRoleEditor;

  /// No description provided for @playlistRoleViewer.
  ///
  /// In en, this message translates to:
  /// **'Viewer'**
  String get playlistRoleViewer;

  /// No description provided for @playlistEmptyTracks.
  ///
  /// In en, this message translates to:
  /// **'This playlist has no tracks yet.'**
  String get playlistEmptyTracks;

  /// No description provided for @playlistDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete playlist?'**
  String get playlistDeleteTitle;

  /// No description provided for @playlistDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this playlist? This cannot be undone.'**
  String get playlistDeleteBody;

  /// No description provided for @playlistFork.
  ///
  /// In en, this message translates to:
  /// **'Fork to mine'**
  String get playlistFork;

  /// No description provided for @playlistForkSuccess.
  ///
  /// In en, this message translates to:
  /// **'Playlist copied to your library.'**
  String get playlistForkSuccess;

  /// No description provided for @playlistShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Private Playlist'**
  String get playlistShareTitle;

  /// No description provided for @playlistShareRole.
  ///
  /// In en, this message translates to:
  /// **'Access role'**
  String get playlistShareRole;

  /// No description provided for @playlistShareExpires.
  ///
  /// In en, this message translates to:
  /// **'Link expires in'**
  String get playlistShareExpires;

  /// No description provided for @playlistShareHours.
  ///
  /// In en, this message translates to:
  /// **'{hours}h'**
  String playlistShareHours(int hours);

  /// No description provided for @playlistShareGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate Token'**
  String get playlistShareGenerate;

  /// No description provided for @playlistShareTokenReady.
  ///
  /// In en, this message translates to:
  /// **'Invite token generated'**
  String get playlistShareTokenReady;

  /// No description provided for @playlistMembersTitle.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get playlistMembersTitle;

  /// No description provided for @playlistMembersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No collaborators yet.'**
  String get playlistMembersEmpty;

  /// No description provided for @playlistTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Playlist title'**
  String get playlistTitleLabel;

  /// No description provided for @playlistTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Morning Adhkar Surahs'**
  String get playlistTitleHint;

  /// No description provided for @playlistTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Title is required (max 32 characters).'**
  String get playlistTitleRequired;

  /// No description provided for @playlistMakePublic.
  ///
  /// In en, this message translates to:
  /// **'Make public'**
  String get playlistMakePublic;

  /// No description provided for @playlistMakePublicDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow everyone to discover this playlist'**
  String get playlistMakePublicDesc;

  /// No description provided for @playlistTracksHeader.
  ///
  /// In en, this message translates to:
  /// **'Tracks'**
  String get playlistTracksHeader;

  /// No description provided for @playlistAddTrack.
  ///
  /// In en, this message translates to:
  /// **'Add Track'**
  String get playlistAddTrack;

  /// No description provided for @playlistSelectSurah.
  ///
  /// In en, this message translates to:
  /// **'Surah'**
  String get playlistSelectSurah;

  /// No description provided for @playlistAyahsLabel.
  ///
  /// In en, this message translates to:
  /// **'Ayahs (optional)'**
  String get playlistAyahsLabel;

  /// No description provided for @playlistAyahsHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1-7, 255 (empty = full surah)'**
  String get playlistAyahsHint;

  /// No description provided for @playlistFullSurah.
  ///
  /// In en, this message translates to:
  /// **'Full surah'**
  String get playlistFullSurah;

  /// No description provided for @playlistNeedTrack.
  ///
  /// In en, this message translates to:
  /// **'Add at least one track before saving.'**
  String get playlistNeedTrack;

  /// No description provided for @playlistQuickSaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Save selection to playlist'**
  String get playlistQuickSaveTitle;

  /// No description provided for @playlistQuickSaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Playlist saved!'**
  String get playlistQuickSaveSuccess;

  /// No description provided for @playlistOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get playlistOpen;

  /// No description provided for @playlistTitleCopied.
  ///
  /// In en, this message translates to:
  /// **'Title copied: {title}'**
  String playlistTitleCopied(String title);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
