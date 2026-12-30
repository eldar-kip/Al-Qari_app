/// Utilities for converting Yandex Database (YDB) timestamps to [DateTime].
///
/// YDB `Timestamp` columns are serialized by Al-Qari-Server as integer
/// microseconds since Unix epoch (UTC).
abstract final class YdbTimestamp {
  /// Parses a YDB timestamp ([int] microseconds/milliseconds/seconds or ISO [String]).
  static DateTime? tryParse(Object? raw) {
    if (raw == null) return null;

    if (raw is int) {
      return fromInt(raw);
    }

    if (raw is String) {
      final parsedInt = int.tryParse(raw);
      if (parsedInt != null) {
        return fromInt(parsedInt);
      }
      return DateTime.tryParse(raw)?.toUtc();
    }

    return null;
  }

  /// Converts an integer Unix timestamp (auto-detecting µs / ms / s) to UTC [DateTime].
  static DateTime fromInt(int value) {
    final abs = value.abs();
    // Microseconds (~1e15 for modern dates)
    if (abs >= 100000000000000) {
      return DateTime.fromMicrosecondsSinceEpoch(value, isUtc: true);
    }
    // Milliseconds (~1e12)
    if (abs >= 100000000000) {
      return DateTime.fromMillisecondsSinceEpoch(value, isUtc: true);
    }
    // Seconds (~1e9)
    return DateTime.fromMillisecondsSinceEpoch(value * 1000, isUtc: true);
  }
}
