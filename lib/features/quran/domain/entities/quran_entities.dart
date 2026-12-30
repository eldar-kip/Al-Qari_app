/// Metadata about a Quran reciter audio edition.
final class ReciterInfo {
  const ReciterInfo({required this.name, required this.bitrate});

  final String name;
  final String bitrate;

  /// Wire identifier used in API paths and playlist DSL (`{name}_{bitrate}`).
  String get id => '${name}_$bitrate';

  /// Human-readable reciter display name.
  String get displayName => name
      .replaceAll('_', ' ')
      .split(' ')
      .where((w) => w.isNotEmpty)
      .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}

/// Available reciters and transcriptions for a specific riwayah (e.g. `hafs`).
final class RiwayahInfo {
  const RiwayahInfo({
    required this.id,
    required this.reciters,
    required this.transcriptions,
  });

  final String id;
  final List<ReciterInfo> reciters;
  final List<String> transcriptions;

  String get displayName =>
      id.isEmpty ? id : '${id[0].toUpperCase()}${id.substring(1)}';
}

/// Aggregated Quran catalog metadata returned by `GET /metadata/`.
final class QuranMetadata {
  const QuranMetadata({
    required this.translations,
    required this.tafsirs,
    required this.riwayahs,
  });

  final List<String> translations;
  final List<String> tafsirs;
  final Map<String, RiwayahInfo> riwayahs;

  List<RiwayahInfo> get riwayahList => riwayahs.values.toList(growable: false);

  /// Resolves the best available transcription language for [riwayahId] and [preferredLang].
  String resolveTranscriptionLang(String riwayahId, String preferredLang) {
    final riwayah = riwayahs[riwayahId];
    if (riwayah == null || riwayah.transcriptions.isEmpty) {
      return preferredLang;
    }
    if (riwayah.transcriptions.contains(preferredLang)) {
      return preferredLang;
    }
    return riwayah.transcriptions.first;
  }
}

enum RevelationType {
  meccan,
  medinan;

  static RevelationType fromString(String? raw) {
    return raw?.toLowerCase() == 'medinan'
        ? RevelationType.medinan
        : RevelationType.meccan;
  }
}

/// Lightweight surah card item displayed in the 114-surah catalog.
final class SurahSummary {
  const SurahSummary({
    required this.id,
    required this.name,
    required this.nameArabic,
    required this.revelationType,
    required this.versesCount,
  });

  final int id;
  final String name;
  final String nameArabic;
  final RevelationType revelationType;
  final int versesCount;
}

/// Audio timing segment (in seconds) for a single ayah.
final class AyahTimestamp {
  const AyahTimestamp({required this.startSeconds, required this.endSeconds});

  final double startSeconds;
  final double endSeconds;
}

/// Full timestamp map for a single surah keyed by ayah number.
final class SurahTimestamps {
  const SurahTimestamps({required this.surahId, required this.verses});

  final int surahId;
  final Map<int, AyahTimestamp> verses;
}

/// Consolidated ayah model combining Arabic script, translation, transcription, tafsir, and timing.
final class UnifiedAyah {
  const UnifiedAyah({
    required this.number,
    required this.arabic,
    required this.translation,
    required this.transcription,
    required this.tafsir,
    this.timestamp,
  });

  final int number;
  final String arabic;
  final String? translation;
  final String? transcription;
  final String? tafsir;
  final AyahTimestamp? timestamp;
}

/// Consolidated surah view model rendered by `SurahReaderScreen`.
final class UnifiedSurah {
  const UnifiedSurah({
    required this.id,
    required this.name,
    required this.nameArabic,
    required this.revelationType,
    required this.versesCount,
    required this.ayahs,
  });

  final int id;
  final String name;
  final String nameArabic;
  final RevelationType revelationType;
  final int versesCount;
  final List<UnifiedAyah> ayahs;

  bool get showAudhubillah => id == 1;
  bool get showBismillah => id != 1 && id != 9;
}

/// Inspirational quote returned by `GET /quran/quote/{lang}`.
final class QuranQuote {
  const QuranQuote({
    required this.id,
    required this.title,
    required this.body,
    required this.source,
  });

  final int id;
  final String title;
  final String body;
  final String source;
}

/// Persistent user reading preferences shared across catalog, reader, and audio player.
final class QuranReaderSettings {
  const QuranReaderSettings({
    this.riwayahId = 'hafs',
    this.reciterId = 'abdur_rashid_sufi_qdc_64k',
    this.languageId = 'ru',
    this.tafsirId = 'ru-tafseer-al-saddi',
    this.arabicFontSize = 28,
    this.showTranscription = true,
    this.showTranslation = true,
  });

  final String riwayahId;
  final String reciterId;
  final String languageId;
  final String tafsirId;
  final double arabicFontSize;
  final bool showTranscription;
  final bool showTranslation;

  QuranReaderSettings copyWith({
    String? riwayahId,
    String? reciterId,
    String? languageId,
    String? tafsirId,
    double? arabicFontSize,
    bool? showTranscription,
    bool? showTranslation,
  }) {
    return QuranReaderSettings(
      riwayahId: riwayahId ?? this.riwayahId,
      reciterId: reciterId ?? this.reciterId,
      languageId: languageId ?? this.languageId,
      tafsirId: tafsirId ?? this.tafsirId,
      arabicFontSize: arabicFontSize ?? this.arabicFontSize,
      showTranscription: showTranscription ?? this.showTranscription,
      showTranslation: showTranslation ?? this.showTranslation,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is QuranReaderSettings &&
            other.riwayahId == riwayahId &&
            other.reciterId == reciterId &&
            other.languageId == languageId &&
            other.tafsirId == tafsirId &&
            other.arabicFontSize == arabicFontSize &&
            other.showTranscription == showTranscription &&
            other.showTranslation == showTranslation);
  }

  @override
  int get hashCode => Object.hash(
    riwayahId,
    reciterId,
    languageId,
    tafsirId,
    arabicFontSize,
    showTranscription,
    showTranslation,
  );
}

/// Local reading progress shown on Home Dashboard ("Continue Reading").
final class LastReadProgress {
  const LastReadProgress({
    required this.surahId,
    required this.surahName,
    required this.verseNumber,
    required this.totalVerses,
    this.riwayahId = 'hafs',
    this.languageId = 'ru',
    this.tafsirId = 'ru-tafseer-al-saddi',
    this.reciterId = 'abdur_rashid_sufi_qdc_64k',
  });

  final int surahId;
  final String surahName;
  final int verseNumber;
  final int totalVerses;
  final String riwayahId;
  final String languageId;
  final String tafsirId;
  final String reciterId;

  int get progressPercent {
    if (totalVerses <= 0) return 0;
    return ((verseNumber / totalVerses) * 100).round().clamp(0, 100);
  }

  static const defaultProgress = LastReadProgress(
    surahId: 1,
    surahName: 'Al-Fatihah',
    verseNumber: 1,
    totalVerses: 7,
  );
}

/// Formats a set of ayah numbers into compact ranges compatible with Al-Qari playlist DSL.
/// Example: `[1, 2, 3, 5, 7, 8]` -> `'1-3,5,7-8'`.
String formatAyahRanges(Iterable<int> ayahs) {
  final sorted = ayahs.toSet().toList()..sort();
  if (sorted.isEmpty) return '';

  final ranges = <String>[];
  var start = sorted.first;
  var prev = sorted.first;

  for (var i = 1; i <= sorted.length; i++) {
    if (i < sorted.length && sorted[i] == prev + 1) {
      prev = sorted[i];
    } else {
      ranges.add(start == prev ? '$start' : '$start-$prev');
      if (i < sorted.length) {
        start = sorted[i];
        prev = sorted[i];
      }
    }
  }
  return ranges.join(',');
}
