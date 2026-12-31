// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Al-Qari';

  @override
  String get navHome => 'Главная';

  @override
  String get navQuran => 'Коран';

  @override
  String get navPlaylists => 'Плейлисты';

  @override
  String get navDownloads => 'Скачанное';

  @override
  String get navProfile => 'Профиль';

  @override
  String get navLogin => 'Войти';

  @override
  String get commonBack => 'Назад';

  @override
  String get commonCancel => 'Отмена';

  @override
  String get commonConfirm => 'Подтвердить';

  @override
  String get commonDelete => 'Удалить';

  @override
  String get commonRetry => 'Повторить';

  @override
  String get commonSave => 'Сохранить';

  @override
  String get commonEdit => 'Изменить';

  @override
  String get commonCopied => 'Скопировано!';

  @override
  String get commonLoading => 'Загрузка...';

  @override
  String get commonClear => 'Сбросить';

  @override
  String get commonShare => 'Поделиться';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsTheme => 'Тема оформления';

  @override
  String get settingsThemeSystem => 'Системная';

  @override
  String get settingsThemeLight => 'Светлая';

  @override
  String get settingsThemeDark => 'Тёмная';

  @override
  String get settingsLanguage => 'Язык приложения';

  @override
  String get settingsLanguageRu => 'Русский';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get errorNetwork => 'Ошибка сети. Проверьте подключение к интернету.';

  @override
  String get errorUnauthorized => 'Сессия истекла. Войдите снова.';

  @override
  String get errorForbidden => 'Недостаточно прав для этого действия.';

  @override
  String get errorNotFound => 'Запрошенный ресурс не найден.';

  @override
  String get errorServer => 'Сервер временно недоступен. Попробуйте позже.';

  @override
  String get errorUnknown =>
      'Произошла непредвиденная ошибка. Попробуйте снова.';

  @override
  String get settingsStorageTitle => 'Офлайн-хранилище и кэш';

  @override
  String settingsAudioCacheSize(String sizeMb) {
    return 'Скачанное аудио: $sizeMb МБ';
  }

  @override
  String get settingsClearAudioCache => 'Очистить скачанное аудио';

  @override
  String get settingsClearDataCache => 'Очистить кэш текстов';

  @override
  String get settingsCacheCleared => 'Кэш очищен';

  @override
  String get offlineDownloadSurah => 'Скачать аудио суры';

  @override
  String get offlineDownloaded => 'Доступно офлайн';

  @override
  String get offlineDeleteAudio => 'Удалить скачанное аудио';

  @override
  String get offlineDownloading => 'Загрузка аудио...';

  @override
  String get offlineDownloadComplete =>
      'Сура сохранена для офлайн-прослушивания!';

  @override
  String get offlineDownloadPlaylist => 'Скачать плейлист';

  @override
  String get offlinePlaylistDownloadComplete =>
      'Плейлист сохранён для офлайн-прослушивания!';

  @override
  String get offlineModeBadge => 'Офлайн';

  @override
  String get downloadsTabSurahs => 'Суры';

  @override
  String get downloadsTabPlaylists => 'Плейлисты';

  @override
  String get downloadsSurahsEmpty =>
      'Скачанных сур пока нет. Нажмите значок загрузки рядом с сурой.';

  @override
  String get downloadsPlaylistsEmpty =>
      'Скачанных плейлистов пока нет. Нажмите значок загрузки на карточке плейлиста.';

  @override
  String get downloadsDeleteSurahTitle => 'Удалить скачанную суру?';

  @override
  String get downloadsDeleteSurahBody =>
      'Текст, тафсир и аудио (если не используются в других загрузках) будут удалены с устройства.';

  @override
  String get downloadsDeletePlaylistTitle => 'Удалить скачанный плейлист?';

  @override
  String get downloadsDeletePlaylistBody =>
      'Офлайн-копия плейлиста будет удалена с устройства.';

  @override
  String get loginTitle => 'Вход в Al-Qari';

  @override
  String get loginSubtitle =>
      'Введите свой email — мы отправим волшебную ссылку для входа без пароля.';

  @override
  String get loginEmailLabel => 'Email адрес';

  @override
  String get loginEmailHint => 'you@example.com';

  @override
  String get loginEmailInvalid => 'Введите корректный адрес электронной почты.';

  @override
  String get loginSendLink => 'Получить ссылку';

  @override
  String get loginSending => 'Отправка...';

  @override
  String get loginSuccessTitle => 'Проверьте почту!';

  @override
  String loginSuccessSubtitle(String email) {
    return 'Мы отправили ссылку для входа на $email. Она действительна 15 минут.';
  }

  @override
  String get loginHaveToken => 'Уже есть ссылка или токен?';

  @override
  String get loginResend => 'Отправить ещё раз';

  @override
  String get verifyTitle => 'Подтверждение входа';

  @override
  String get verifySubtitle =>
      'Вставьте ссылку из письма или сам токен, чтобы завершить авторизацию.';

  @override
  String get verifyTokenLabel => 'Ссылка или токен';

  @override
  String get verifyTokenHint => 'https://.../auth/verify?token=... или UUID';

  @override
  String get verifyTokenRequired => 'Введите корректный токен или ссылку.';

  @override
  String get verifySubmit => 'Подтвердить и войти';

  @override
  String get verifyLoading => 'Проверяем вашу ссылку для входа...';

  @override
  String get verifyInvalid => 'Ссылка недействительна или устарела.';

  @override
  String get verifyBackToLogin => 'Вернуться ко входу';

  @override
  String get verifySuccessTitle => 'Вход выполнен!';

  @override
  String get verifySuccessSubtitle => 'Вы успешно авторизовались в Al-Qari.';

  @override
  String get verifyReturnToApp => 'Вернуться в приложение';

  @override
  String get verifyOpenProfile => 'Открыть профиль';

  @override
  String get profileTitle => 'Профиль';

  @override
  String get profileSubtitle => 'Управление настройками аккаунта';

  @override
  String get profileUserId => 'ID пользователя';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileJoined => 'Регистрация';

  @override
  String get profileUsername => 'Имя пользователя';

  @override
  String get profileUsernameHint => 'Введите имя пользователя';

  @override
  String get profileUsernameInvalid =>
      'Допустима только латиница, цифры, _ и - (1–24 символа).';

  @override
  String get profileUsernameTaken => 'Это имя пользователя уже занято.';

  @override
  String get profileUsernameSaved => 'Имя пользователя обновлено';

  @override
  String get profileAvatarUpdated => 'Аватар обновлён';

  @override
  String get profileLogout => 'Выйти';

  @override
  String get profileLogoutConfirmTitle => 'Выйти из аккаунта?';

  @override
  String get profileLogoutConfirmBody =>
      'Для повторного входа потребуется новая ссылка на почту.';

  @override
  String get profileDeleteAccount => 'Удалить аккаунт';

  @override
  String get profileDeleteConfirmTitle => 'Удалить аккаунт навсегда?';

  @override
  String get profileDeleteConfirmBody =>
      'Это действие нельзя отменить. Все данные профиля будут удалены.';

  @override
  String get profileGuestTitle => 'Вы не вошли в систему';

  @override
  String get profileGuestSubtitle =>
      'Войдите, чтобы синхронизировать плейлисты и настроить профиль.';

  @override
  String get profileBannedBanner => 'Этот аккаунт заблокирован.';

  @override
  String get profileBanAction => 'Забанить';

  @override
  String get profileUnbanAction => 'Разблокировать';

  @override
  String profileBanTitle(String username) {
    return 'Забанить $username';
  }

  @override
  String get profileBanReasonLabel => 'Причина (необязательно)';

  @override
  String get profileBanReasonHint => 'Спам, нарушение правил...';

  @override
  String get roleUser => 'Участник';

  @override
  String get rolePremium => 'Премиум';

  @override
  String get roleModerator => 'Модератор';

  @override
  String get roleAdmin => 'Администратор';

  @override
  String get homeLastReadTitle => 'Продолжи чтение!';

  @override
  String get homeLastReadSubtitle => 'Учение — твой путь к хифзу!';

  @override
  String get homeLastReadContinue => 'Продолжить';

  @override
  String get homeSurahOfDayTitle => 'Сура дня';

  @override
  String get homeSurahOfDaySubtitle => 'Рекомендовано для прочтения';

  @override
  String get homeQuotesTitle => 'Цитаты';

  @override
  String get homeOpenSurah => 'Открыть суру';

  @override
  String get quranSearchHint => 'Поиск суры по названию или номеру...';

  @override
  String get quranReciter => 'Чтец';

  @override
  String get quranTranslation => 'Перевод';

  @override
  String get quranTafsir => 'Тафсир';

  @override
  String get quranRiwayah => 'Риваят';

  @override
  String get quranReaderSettings => 'Настройки чтения';

  @override
  String get quranArabicFontSize => 'Размер арабского шрифта';

  @override
  String get quranShowTranscription => 'Показывать транскрипцию';

  @override
  String get quranShowTranslation => 'Показывать перевод';

  @override
  String get quranMeccan => 'Мекканская';

  @override
  String get quranMedinan => 'Мединская';

  @override
  String quranVersesCount(int count) {
    return '$count аятов';
  }

  @override
  String quranSelectedCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get quranNoResults => 'Суры по вашему запросу не найдены.';

  @override
  String get quranTafsirUnavailable => 'Тафсир для этого аята недоступен.';

  @override
  String get quranTranslationUnavailable => 'Перевод недоступен.';

  @override
  String get quranAudioStageNotice => 'Аудиоплеер будет подключён на Этапе 3.';

  @override
  String get quranQuickSaveStageNotice =>
      'Сохранение в плейлист будет подключено на Этапе 4.';

  @override
  String playerAyahLabel(int number) {
    return 'Аят $number';
  }

  @override
  String get playerSpeed => 'Скорость';

  @override
  String get playerRepeatOff => 'Без повтора';

  @override
  String get playerRepeatAyah => 'Повтор аята';

  @override
  String get playerRepeatSurah => 'Повтор суры';

  @override
  String get playerPreviousAyah => 'Предыдущий аят';

  @override
  String get playerNextAyah => 'Следующий аят';

  @override
  String get playerPlay => 'Воспроизвести';

  @override
  String get playerPause => 'Пауза';

  @override
  String get playerClose => 'Закрыть плеер';

  @override
  String get playerAudioError => 'Не удалось загрузить аудиопоток.';

  @override
  String get playlistTabOwned => 'Мои';

  @override
  String get playlistTabShared => 'Доступные';

  @override
  String get playlistTabDiscover => 'Обзор';

  @override
  String get playlistCreate => 'Создать плейлист';

  @override
  String get playlistEdit => 'Редактировать плейлист';

  @override
  String get playlistGuestTitle => 'Войдите, чтобы использовать плейлисты';

  @override
  String get playlistGuestDesc =>
      'Создавайте индивидуальные подборки сур и аятов, делитесь ими и синхронизируйте между устройствами.';

  @override
  String get playlistOwnedEmpty => 'У вас пока нет своих плейлистов.';

  @override
  String get playlistSharedEmpty => 'С вами пока не поделились плейлистами.';

  @override
  String get playlistDiscoverEmpty => 'Публичные плейлисты не найдены.';

  @override
  String get playlistSearchHint =>
      'Поиск публичных или вставьте invite-токен...';

  @override
  String get playlistSearchTip =>
      'Подсказка: вставьте UUID-токен приватного плейлиста и нажмите Enter, чтобы присоединиться.';

  @override
  String get playlistJoinSuccess => 'Вы присоединились к плейлисту!';

  @override
  String get playlistPublic => 'Публичный';

  @override
  String get playlistPrivate => 'Приватный';

  @override
  String playlistByOwner(String owner) {
    return 'От $owner';
  }

  @override
  String get playlistRoleOwner => 'Владелец';

  @override
  String get playlistRoleEditor => 'Редактор';

  @override
  String get playlistRoleViewer => 'Зритель';

  @override
  String get playlistEmptyTracks => 'В этом плейлисте пока нет треков.';

  @override
  String get playlistDeleteTitle => 'Удалить плейлист?';

  @override
  String get playlistDeleteBody =>
      'Вы уверены, что хотите удалить этот плейлист? Это действие нельзя отменить.';

  @override
  String get playlistFork => 'Скопировать себе';

  @override
  String get playlistForkSuccess => 'Плейлист скопирован в вашу библиотеку.';

  @override
  String get playlistShareTitle => 'Поделиться плейлистом';

  @override
  String get playlistShareRole => 'Уровень доступа';

  @override
  String get playlistShareExpires => 'Срок действия';

  @override
  String playlistShareHours(int hours) {
    return '$hours ч';
  }

  @override
  String get playlistShareGenerate => 'Создать токен';

  @override
  String get playlistShareTokenReady => 'Токен приглашения создан';

  @override
  String get playlistMembersTitle => 'Участники';

  @override
  String get playlistMembersEmpty => 'Пока нет участников.';

  @override
  String get playlistTitleLabel => 'Название плейлиста';

  @override
  String get playlistTitleHint => 'Например: Утренние суры';

  @override
  String get playlistTitleRequired => 'Введите название (до 32 символов).';

  @override
  String get playlistMakePublic => 'Сделать публичным';

  @override
  String get playlistMakePublicDesc => 'Разрешить всем находить этот плейлист';

  @override
  String get playlistTracksHeader => 'Треки';

  @override
  String get playlistAddTrack => 'Добавить трек';

  @override
  String get playlistSelectSurah => 'Сура';

  @override
  String get playlistAyahsLabel => 'Аяты (необязательно)';

  @override
  String get playlistAyahsHint => 'Например: 1-7, 255 (пусто = вся сура)';

  @override
  String get playlistFullSurah => 'Полностью';

  @override
  String get playlistNeedTrack =>
      'Добавьте хотя бы один трек перед сохранением.';

  @override
  String get playlistQuickSaveTitle => 'Сохранить аяты в плейлист';

  @override
  String get playlistQuickSaveSuccess => 'Плейлист сохранён!';

  @override
  String get playlistOpen => 'Открыть';

  @override
  String playlistTitleCopied(String title) {
    return 'Название скопировано: $title';
  }
}
