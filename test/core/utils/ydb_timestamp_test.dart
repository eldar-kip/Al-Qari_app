import 'package:al_qari_mobile/core/utils/ydb_timestamp.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('YdbTimestamp', () {
    test('parses YDB microsecond integer timestamp', () {
      final dt = DateTime.utc(2026, 6, 15, 12, 30, 0);
      final parsed = YdbTimestamp.tryParse(dt.microsecondsSinceEpoch);

      expect(parsed, dt);
    });

    test('parses millisecond integer timestamp', () {
      final dt = DateTime.utc(2026, 6, 15, 12, 30, 0);
      final parsed = YdbTimestamp.tryParse(dt.millisecondsSinceEpoch);

      expect(parsed, dt);
    });

    test('parses second integer timestamp', () {
      final dt = DateTime.utc(2026, 6, 15, 12, 30, 0);
      final seconds = dt.millisecondsSinceEpoch ~/ 1000;
      final parsed = YdbTimestamp.tryParse(seconds);

      expect(parsed, dt);
    });

    test('parses numeric string and ISO-8601 string', () {
      final dt = DateTime.utc(2026, 6, 15, 12, 30, 0);
      expect(YdbTimestamp.tryParse('${dt.microsecondsSinceEpoch}'), dt);
      expect(YdbTimestamp.tryParse('2026-06-15T12:30:00Z'), dt);
    });

    test('returns null on null or invalid input', () {
      expect(YdbTimestamp.tryParse(null), isNull);
      expect(YdbTimestamp.tryParse('not-a-date'), isNull);
    });
  });
}
