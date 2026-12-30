import 'package:al_qari_mobile/features/quran/data/models/quran_json_parser.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('QuranJsonParser', () {
    test(
      'parses metadata JSON with riwayah nodes, reciters, and transcriptions',
      () {
        final meta = QuranJsonParser.parseMetadata(<String, Object?>{
          'translations': ['ru', 'en'],
          'tafsirs': ['ru-tafseer-al-saddi'],
          'hafs': <String, Object?>{
            'reciters': [
              <String, Object?>{
                'name': 'abdur_rashid_sufi_qdc',
                'bitrate': '64k',
              },
            ],
            'transcriptions': ['en'],
          },
        });

        expect(meta.translations, ['ru', 'en']);
        expect(meta.tafsirs, ['ru-tafseer-al-saddi']);
        expect(meta.riwayahs.containsKey('hafs'), isTrue);
        final hafs = meta.riwayahs['hafs']!;
        expect(hafs.reciters.single.id, 'abdur_rashid_sufi_qdc_64k');
        expect(meta.resolveTranscriptionLang('hafs', 'ru'), 'en');
      },
    );

    test(
      'parses surah summaries merging localized names onto Arabic titles',
      () {
        final summaries = QuranJsonParser.parseSurahSummaries(
          riwayahTitles: const [
            {'id': 1, 'name': 'الفاتحة', 'type': 'meccan', 'total_verses': 7},
            {'id': 2, 'name': 'البقرة', 'type': 'medinan', 'total_verses': 286},
          ],
          translatedTitles: const [
            {'id': 1, 'name': 'Аль-Фатиха'},
            {'id': 2, 'name': 'Аль-Бакара'},
          ],
        );

        expect(summaries, hasLength(2));
        expect(summaries[0].name, 'Аль-Фатиха');
        expect(summaries[0].revelationType, RevelationType.meccan);
        expect(summaries[1].versesCount, 286);
        expect(summaries[1].revelationType, RevelationType.medinan);
      },
    );

    test('parses timestamps with int and double values', () {
      final timestamps = QuranJsonParser.parseTimestamps(const [
        {
          'id': 1,
          'verses': [
            {'id': 1, 'start': 0, 'end': 4.5},
            {'id': 2, 'start': 4.5, 'end': 10},
          ],
        },
      ]);

      expect(timestamps.single.surahId, 1);
      expect(timestamps.single.verses[1]?.endSeconds, 4.5);
      expect(timestamps.single.verses[2]?.endSeconds, 10.0);
    });
  });

  group('formatAyahRanges', () {
    test('compresses consecutive ayah numbers into ranges', () {
      expect(formatAyahRanges([5, 1, 2, 3, 8, 7, 2]), '1-3,5,7-8');
      expect(formatAyahRanges([4]), '4');
      expect(formatAyahRanges(const []), '');
    });
  });
}
