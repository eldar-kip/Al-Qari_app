import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';
import 'package:al_qari_mobile/features/playlists/domain/playlist_dsl_codec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PlaylistDslCodec', () {
    test(
      'round-trips multi-track playlist string matching Al-Qari-Website format',
      () {
        const wire =
            r'1%hafs$abdur_rashid_sufi_qdc_64k@ru#ru-tafseer-al-saddi:1-3,5 | '
            r'2%hafs$alafasy_128k@en#en-ibn-kathir:255';

        final parsed = PlaylistDslCodec.parse(wire);

        expect(parsed, hasLength(2));
        expect(parsed[0].surahNumber, 1);
        expect(parsed[0].riwayahId, 'hafs');
        expect(parsed[0].reciterId, 'abdur_rashid_sufi_qdc_64k');
        expect(parsed[0].translationId, 'ru');
        expect(parsed[0].tafsirId, 'ru-tafseer-al-saddi');
        expect(parsed[0].ayahs, [1, 2, 3, 5]);

        expect(parsed[1].surahNumber, 2);
        expect(parsed[1].ayahs, [255]);

        expect(PlaylistDslCodec.encode(parsed), wire);
      },
    );

    test('supports full surah tracks with empty ayah list', () {
      const track = PlaylistTrack(
        surahNumber: 112,
        riwayahId: 'hafs',
        reciterId: 'rec_64k',
        translationId: 'ru',
        tafsirId: 'saddi',
        ayahs: [],
      );

      final encoded = PlaylistDslCodec.encode([track]);
      expect(encoded, r'112%hafs$rec_64k@ru#saddi:');

      final decoded = PlaylistDslCodec.parse(encoded);
      expect(decoded.single.isFullSurah, isTrue);
      expect(decoded.single.surahNumber, 112);
    });

    test('parseAyahRanges deduplicates, sorts, and ignores bad tokens', () {
      expect(PlaylistDslCodec.parseAyahRanges(' 5, 1-3, 2, bad, 7-8 '), [
        1,
        2,
        3,
        5,
        7,
        8,
      ]);
      expect(PlaylistDslCodec.parseAyahRanges(''), isEmpty);
    });

    test('isUuidToken validates standard UUIDs only', () {
      expect(
        PlaylistDslCodec.isUuidToken('550e8400-e29b-41d4-a716-446655440000'),
        isTrue,
      );
      expect(PlaylistDslCodec.isUuidToken('morning surahs'), isFalse);
    });
  });
}
