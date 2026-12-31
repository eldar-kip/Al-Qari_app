import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/storage/cache_service.dart';
import 'package:al_qari_mobile/core/theme/app_settings_provider.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/core/widgets/app_gradient_background.dart';
import 'package:al_qari_mobile/features/audio_player/presentation/providers/audio_player_provider.dart';
import 'package:al_qari_mobile/features/downloads/presentation/providers/offline_downloads_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Application settings screen for theme mode, language, and offline cache management.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  int _audioCacheBytes = 0;

  @override
  void initState() {
    super.initState();
    _loadAudioSize();
  }

  Future<void> _loadAudioSize() async {
    final bytes = await ref
        .read(offlineDownloadsControllerProvider.notifier)
        .getTotalBytes();
    if (mounted) {
      setState(() => _audioCacheBytes = bytes);
    }
  }

  Future<void> _clearAudioCache() async {
    await ref.read(offlineDownloadsControllerProvider.notifier).clearAll();
    await ref.read(audioDownloadsControllerProvider.notifier).clearAll();
    await _loadAudioSize();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.settingsCacheCleared)));
  }

  Future<void> _clearDataCache() async {
    await ref.read(cacheServiceProvider).clear();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.settingsCacheCleared)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final themeMode = ref.watch(appThemeModeProvider);
    final locale = ref.watch(appLocaleProvider);
    final sizeMb = (_audioCacheBytes / (1024 * 1024)).toStringAsFixed(1);

    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l10n.settingsTitle)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.settingsTheme,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colors.textHeading,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        segments: [
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.system,
                            label: Text(l10n.settingsThemeSystem),
                            icon: const Icon(Icons.brightness_auto_outlined),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.light,
                            label: Text(l10n.settingsThemeLight),
                            icon: const Icon(Icons.light_mode_outlined),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.dark,
                            label: Text(l10n.settingsThemeDark),
                            icon: const Icon(Icons.dark_mode_outlined),
                          ),
                        ],
                        selected: {themeMode},
                        onSelectionChanged: (selection) {
                          ref
                              .read(appThemeModeProvider.notifier)
                              .setThemeMode(selection.first);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.settingsLanguage,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colors.textHeading,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<String>(
                        segments: [
                          ButtonSegment<String>(
                            value: 'ru',
                            label: Text(l10n.settingsLanguageRu),
                          ),
                          ButtonSegment<String>(
                            value: 'en',
                            label: Text(l10n.settingsLanguageEn),
                          ),
                        ],
                        selected: {locale.languageCode},
                        onSelectionChanged: (selection) {
                          ref
                              .read(appLocaleProvider.notifier)
                              .setLocale(Locale(selection.first));
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.settingsStorageTitle,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colors.textHeading,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.settingsAudioCacheSize(sizeMb),
                      style: TextStyle(color: colors.textMuted, fontSize: 13),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: _clearAudioCache,
                      icon: const Icon(Icons.audio_file_outlined),
                      label: Text(l10n.settingsClearAudioCache),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _clearDataCache,
                      icon: const Icon(Icons.cleaning_services_outlined),
                      label: Text(l10n.settingsClearDataCache),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
