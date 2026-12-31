import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

/// Displays a single ayah with Arabic RTL script, transcription, translation,
/// expandable tafsir, copy/share actions, selection toggle, and playback hook.
class AyahCard extends StatefulWidget {
  const AyahCard({
    required this.surahId,
    required this.surahName,
    required this.ayah,
    required this.arabicFontSize,
    required this.showTranscription,
    required this.showTranslation,
    required this.isSelected,
    required this.isPlaying,
    required this.onPlay,
    this.isHighlighted = false,
    this.onToggleSelect,
    this.onTapCard,
    super.key,
  });

  final int surahId;
  final String surahName;
  final UnifiedAyah ayah;
  final double arabicFontSize;
  final bool showTranscription;
  final bool showTranslation;
  final bool isSelected;
  final bool isPlaying;
  final bool isHighlighted;
  final VoidCallback? onToggleSelect;
  final VoidCallback onPlay;
  final VoidCallback? onTapCard;

  @override
  State<AyahCard> createState() => _AyahCardState();
}

class _AyahCardState extends State<AyahCard> {
  bool _isTafsirExpanded = false;

  Future<void> _copyArabic() async {
    await Clipboard.setData(ClipboardData(text: widget.ayah.arabic));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.commonCopied),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _shareAyah() async {
    final buffer = StringBuffer()
      ..writeln(widget.ayah.arabic)
      ..writeln();
    if (widget.ayah.translation != null &&
        widget.ayah.translation!.isNotEmpty) {
      buffer
        ..writeln(widget.ayah.translation)
        ..writeln();
    }
    buffer.write(
      '${widget.surahName} (${widget.surahId}:${widget.ayah.number})',
    );
    await SharePlus.instance.share(ShareParams(text: buffer.toString()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final primary = Theme.of(context).colorScheme.primary;
    final highlighted =
        widget.isSelected || widget.isPlaying || widget.isHighlighted;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: highlighted
              ? primary
              : colors.borderColor.withValues(alpha: 0.55),
          width: highlighted ? 1.5 : 1,
        ),
      ),
      color: highlighted
          ? Color.alphaBlend(
              primary.withValues(alpha: 0.08),
              colors.surfaceColor,
            )
          : colors.surfaceColor,
      child: InkWell(
        onTap: widget.onTapCard,
        onLongPress: widget.onToggleSelect,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primary.withValues(alpha: 0.14),
                      border: Border.all(
                        color: primary.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      '${widget.ayah.number}',
                      style: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (widget.onToggleSelect != null)
                    IconButton(
                      tooltip: l10n.quranSelectedCount(widget.ayah.number),
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        widget.isSelected
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank_rounded,
                        color: widget.isSelected ? primary : colors.textMuted,
                        size: 20,
                      ),
                      onPressed: widget.onToggleSelect,
                    ),
                  IconButton(
                    tooltip: l10n.quranTafsir,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      _isTafsirExpanded
                          ? Icons.menu_book_rounded
                          : Icons.menu_book_outlined,
                      color: _isTafsirExpanded ? primary : colors.textMuted,
                      size: 20,
                    ),
                    onPressed: () =>
                        setState(() => _isTafsirExpanded = !_isTafsirExpanded),
                  ),
                  IconButton(
                    tooltip: l10n.commonCopied,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.copy_rounded,
                      color: colors.textMuted,
                      size: 19,
                    ),
                    onPressed: _copyArabic,
                  ),
                  IconButton(
                    tooltip: l10n.commonShare,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.share_outlined,
                      color: colors.textMuted,
                      size: 19,
                    ),
                    onPressed: _shareAyah,
                  ),
                  IconButton(
                    tooltip: l10n.navQuran,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      widget.isPlaying
                          ? Icons.pause_circle_filled_rounded
                          : Icons.play_circle_outline_rounded,
                      color: primary,
                      size: 26,
                    ),
                    onPressed: widget.onPlay,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                widget.ayah.arabic,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: AppTheme.quranTextStyle(
                  color: colors.textHeading,
                  fontSize: widget.arabicFontSize,
                ),
              ),
              if (widget.showTranscription &&
                  widget.ayah.transcription != null &&
                  widget.ayah.transcription!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  widget.ayah.transcription!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.textMuted,
                    fontStyle: FontStyle.italic,
                    height: 1.5,
                  ),
                ),
              ],
              if (widget.showTranslation) ...[
                const SizedBox(height: 8),
                Text(
                  widget.ayah.translation ?? l10n.quranTranslationUnavailable,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.textBase, height: 1.55),
                ),
              ],
              if (_isTafsirExpanded) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.surfaceHoverColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: colors.borderColor.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.auto_stories_outlined,
                            size: 16,
                            color: primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            l10n.quranTafsir.toUpperCase(),
                            style: TextStyle(
                              color: primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.ayah.tafsir ?? l10n.quranTafsirUnavailable,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.textBase, height: 1.55),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
