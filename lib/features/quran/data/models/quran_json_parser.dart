import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';

/// Strict, null-safe JSON parsers for Al-Qari-Server Quran & metadata S3 payloads.
abstract final class QuranJsonParser {
  static QuranMetadata parseMetadata(Map<String, Object?> json) {
    final translations = _readStringList(json['translations']);
    final tafsirs = _readStringList(json['tafsirs']);
    final riwayahs = <String, RiwayahInfo>{};

    for (final entry in json.entries) {
      if (entry.key == 'translations' || entry.key == 'tafsirs') continue;
      final value = entry.value;
      if (value is! Map<String, Object?>) continue;

      final recitersRaw = value['reciters'];
      final reciters = <ReciterInfo>[];
      if (recitersRaw is List<Object?>) {
        for (final item in recitersRaw) {
          if (item is Map<String, Object?>) {
            final name = item['name'];
            final bitrate = item['bitrate'];
            if (name is String && bitrate is String) {
              reciters.add(ReciterInfo(name: name, bitrate: bitrate));
            }
          }
        }
      }

      riwayahs[entry.key] = RiwayahInfo(
        id: entry.key,
        reciters: reciters,
        transcriptions: _readStringList(value['transcriptions']),
      );
    }

    return QuranMetadata(
      translations: translations,
      tafsirs: tafsirs,
      riwayahs: riwayahs,
    );
  }

  static List<QuranQuote> parseQuotes(List<Object?> list) {
    final quotes = <QuranQuote>[];
    for (final item in list) {
      if (item is! Map<String, Object?>) continue;
      final id = _readInt(item['id']);
      final title = item['title'];
      final body = item['body'];
      final source = item['source'];
      if (id != null && title is String && body is String && source is String) {
        quotes.add(
          QuranQuote(id: id, title: title, body: body, source: source),
        );
      }
    }
    return quotes;
  }

  static List<SurahSummary> parseSurahSummaries({
    required List<Object?> riwayahTitles,
    required List<Object?> translatedTitles,
  }) {
    final translatedNames = <int, String>{};
    for (final item in translatedTitles) {
      if (item is! Map<String, Object?>) continue;
      final id = _readInt(item['id']);
      final name = item['name'];
      if (id != null && name is String && name.isNotEmpty) {
        translatedNames[id] = name;
      }
    }

    final summaries = <SurahSummary>[];
    for (final item in riwayahTitles) {
      if (item is! Map<String, Object?>) continue;
      final id = _readInt(item['id']);
      final nameArabic = item['name'];
      if (id == null || nameArabic is! String) continue;

      final versesCount =
          _readInt(item['total_verses']) ??
          (item['verses'] is List<Object?>
              ? (item['verses']! as List<Object?>).length
              : 0);

      summaries.add(
        SurahSummary(
          id: id,
          name: translatedNames[id] ?? nameArabic,
          nameArabic: nameArabic,
          revelationType: RevelationType.fromString(item['type'] as String?),
          versesCount: versesCount,
        ),
      );
    }
    return summaries;
  }

  static ({
    int id,
    String nameArabic,
    RevelationType type,
    int totalVerses,
    List<({int id, String text})> verses,
  })
  parseRiwayahSurah(Map<String, Object?> json) {
    final id = _readInt(json['id']) ?? 1;
    final name = (json['name'] as String?) ?? '';
    final type = RevelationType.fromString(json['type'] as String?);
    final verses = parseVerses(json['verses']);
    final totalVerses = _readInt(json['total_verses']) ?? verses.length;

    return (
      id: id,
      nameArabic: name,
      type: type,
      totalVerses: totalVerses,
      verses: verses,
    );
  }

  static ({String? name, Map<int, String> versesById}) parseVerseTextMap(
    Map<String, Object?> json,
  ) {
    final map = <int, String>{};
    for (final v in parseVerses(json['verses'])) {
      map[v.id] = v.text;
    }
    final name = json['name'];
    return (name: name is String ? name : null, versesById: map);
  }

  static List<({int id, String text})> parseVerses(Object? raw) {
    if (raw is! List<Object?>) return const [];
    final result = <({int id, String text})>[];
    for (final item in raw) {
      if (item is! Map<String, Object?>) continue;
      final id = _readInt(item['id']);
      final text = item['text'];
      if (id != null && text is String) {
        result.add((id: id, text: text));
      }
    }
    return result;
  }

  static List<SurahTimestamps> parseTimestamps(List<Object?> raw) {
    final result = <SurahTimestamps>[];
    for (final item in raw) {
      if (item is! Map<String, Object?>) continue;
      final surahId = _readInt(item['id']);
      final versesRaw = item['verses'];
      if (surahId == null || versesRaw is! List<Object?>) continue;

      final map = <int, AyahTimestamp>{};
      for (final v in versesRaw) {
        if (v is! Map<String, Object?>) continue;
        final ayahId = _readInt(v['id']);
        final start = _readDouble(v['start']);
        final end = _readDouble(v['end']);
        if (ayahId != null && start != null && end != null) {
          map[ayahId] = AyahTimestamp(startSeconds: start, endSeconds: end);
        }
      }
      result.add(SurahTimestamps(surahId: surahId, verses: map));
    }
    return result;
  }

  static List<String> _readStringList(Object? raw) {
    if (raw is! List<Object?>) return const [];
    return raw.whereType<String>().toList(growable: false);
  }

  static int? _readInt(Object? raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    if (raw is String) return int.tryParse(raw);
    return null;
  }

  static double? _readDouble(Object? raw) {
    if (raw is num) return raw.toDouble();
    if (raw is String) return double.tryParse(raw);
    return null;
  }
}
