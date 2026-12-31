import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:al_qari_mobile/features/quran/presentation/providers/quran_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Modal BottomSheet for selecting riwayah, reciter, translation, tafsir, and display options.
///
/// When [offlineDisplayOnly] is `true`, only font size, transcription, and translation
/// toggles are displayed (since riwayah, reciter, language, and tafsir are fixed in the
/// downloaded offline bundle).
class ReaderSettingsSheet extends ConsumerWidget {
  const ReaderSettingsSheet({this.offlineDisplayOnly = false, super.key});

  final bool offlineDisplayOnly;

  static Future<void> show(
    BuildContext context, {
    bool offlineDisplayOnly = false,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) =>
          ReaderSettingsSheet(offlineDisplayOnly: offlineDisplayOnly),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final settings = ref.watch(quranReaderSettingsProvider);
    final notifier = ref.read(quranReaderSettingsProvider.notifier);

    final metadata = offlineDisplayOnly
        ? null
        : ref.watch(quranMetadataProvider).value;
    final riwayahs = metadata?.riwayahList ?? const <RiwayahInfo>[];
    final currentRiwayah = metadata?.riwayahs[settings.riwayahId];
    final reciters = currentRiwayah?.reciters ?? const <ReciterInfo>[];
    final translations = metadata?.translations ?? const <String>[];
    final tafsirs = metadata?.tafsirs ?? const <String>[];

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: offlineDisplayOnly ? 0.52 : 0.78,
      minChildSize: 0.38,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Text(
              l10n.quranReaderSettings,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: colors.textHeading,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 18),
            if (!offlineDisplayOnly) ...[
              if (riwayahs.isNotEmpty) ...[
                _DropdownField<String>(
                  label: l10n.quranRiwayah,
                  value: riwayahs.any((r) => r.id == settings.riwayahId)
                      ? settings.riwayahId
                      : riwayahs.first.id,
                  items: riwayahs
                      .map(
                        (r) => DropdownMenuItem<String>(
                          value: r.id,
                          child: Text(r.displayName),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (val) {
                    if (val != null) notifier.setRiwayah(val, metadata);
                  },
                ),
                const SizedBox(height: 14),
              ],
              if (reciters.isNotEmpty) ...[
                _DropdownField<String>(
                  label: l10n.quranReciter,
                  value: reciters.any((r) => r.id == settings.reciterId)
                      ? settings.reciterId
                      : reciters.first.id,
                  items: reciters
                      .map(
                        (r) => DropdownMenuItem<String>(
                          value: r.id,
                          child: Text(
                            '${r.displayName} (${r.bitrate})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (val) {
                    if (val != null) notifier.setReciter(val);
                  },
                ),
                const SizedBox(height: 14),
              ],
              if (translations.isNotEmpty) ...[
                _DropdownField<String>(
                  label: l10n.quranTranslation,
                  value: translations.contains(settings.languageId)
                      ? settings.languageId
                      : translations.first,
                  items: translations
                      .map(
                        (t) => DropdownMenuItem<String>(
                          value: t,
                          child: Text(t.toUpperCase()),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (val) {
                    if (val != null) notifier.setLanguage(val);
                  },
                ),
                const SizedBox(height: 14),
              ],
              if (tafsirs.isNotEmpty) ...[
                _DropdownField<String>(
                  label: l10n.quranTafsir,
                  value: tafsirs.contains(settings.tafsirId)
                      ? settings.tafsirId
                      : tafsirs.first,
                  items: tafsirs
                      .map(
                        (t) => DropdownMenuItem<String>(
                          value: t,
                          child: Text(
                            t.replaceAll('-', ' '),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (val) {
                    if (val != null) notifier.setTafsir(val);
                  },
                ),
                const SizedBox(height: 18),
              ],
              const Divider(),
              const SizedBox(height: 12),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.quranArabicFontSize,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: colors.textHeading,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${settings.arabicFontSize.round()} pt',
                  style: TextStyle(color: colors.textMuted),
                ),
              ],
            ),
            Slider(
              value: settings.arabicFontSize,
              min: 20,
              max: 44,
              divisions: 12,
              onChanged: notifier.setArabicFontSize,
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: colors.surfaceHoverColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: colors.borderColor.withValues(alpha: 0.5),
                ),
              ),
              child: Text(
                'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: AppTheme.quranTextStyle(
                  color: colors.textHeading,
                  fontSize: settings.arabicFontSize,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.quranShowTranscription),
              value: settings.showTranscription,
              onChanged: notifier.setShowTranscription,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.quranShowTranslation),
              value: settings.showTranslation,
              onChanged: notifier.setShowTranslation,
            ),
          ],
        );
      },
    );
  }
}

class _DropdownField<T> extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: items,
      onChanged: onChanged,
    );
  }
}
