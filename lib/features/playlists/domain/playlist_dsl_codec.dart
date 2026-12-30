import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';

/// 100% Web-compatible codec for Al-Qari's `playlist.data` wire format:
/// `{surah}%{riwayah}${reciter}@{translation}#{tafsir}:{ayahRanges}` joined by ` | `.
abstract final class PlaylistDslCodec {
  static final RegExp _uuidRegex = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  /// Returns `true` when [input] looks like a UUID playlist invite token.
  static bool isUuidToken(String input) => _uuidRegex.hasMatch(input.trim());

  /// Parses an ayah range string such as `"1-3, 5, 8-10"` into a sorted, unique list.
  static List<int> parseAyahRanges(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return const [];

    final ayahs = <int>{};
    for (final segment in trimmed.split(',')) {
      final token = segment.trim();
      if (token.isEmpty) continue;

      if (token.contains('-')) {
        final parts = token.split('-');
        if (parts.length == 2) {
          final start = int.tryParse(parts[0].trim());
          final end = int.tryParse(parts[1].trim());
          if (start != null && end != null && start > 0 && end >= start) {
            final safeEnd = end.clamp(start, 286);
            for (var i = start; i <= safeEnd; i++) {
              ayahs.add(i);
            }
          }
        }
      } else {
        final numVal = int.tryParse(token);
        if (numVal != null && numVal > 0) {
          ayahs.add(numVal);
        }
      }
    }

    final sorted = ayahs.toList()..sort();
    return sorted;
  }

  /// Decodes a `playlist.data` wire string into structured [PlaylistTrack] blocks.
  static List<PlaylistTrack> parse(String playlistString) {
    if (playlistString.trim().isEmpty) return const [];

    final result = <PlaylistTrack>[];
    for (final rawBlock in playlistString.split('|')) {
      final block = rawBlock.trim();
      if (block.isEmpty) continue;

      final colonIndex = block.indexOf(':');
      if (colonIndex == -1) continue;

      final metaPart = block.substring(0, colonIndex).trim();
      final ayahPart = block.substring(colonIndex + 1).trim();

      final (rawSurah, rest1) = _splitOnce(metaPart, '%');
      final (riwayahId, rest2) = _splitOnce(rest1, r'$');
      final (reciterId, rest3) = _splitOnce(rest2, '@');
      final (translationId, tafsirId) = _splitOnce(rest3, '#');

      final surahNumber = int.tryParse(rawSurah.trim()) ?? 0;
      if (surahNumber <= 0) continue;

      result.add(
        PlaylistTrack(
          surahNumber: surahNumber,
          riwayahId: riwayahId.trim(),
          reciterId: reciterId.trim(),
          translationId: translationId.trim(),
          tafsirId: tafsirId.trim(),
          ayahs: parseAyahRanges(ayahPart),
        ),
      );
    }

    return result;
  }

  /// Encodes structured [PlaylistTrack] blocks into Al-Qari's pipe-delimited string.
  static String encode(List<PlaylistTrack> items) {
    return items
        .map((item) {
          final ayahsStr = formatAyahRanges(item.ayahs);
          return '${item.surahNumber}%${item.riwayahId}\$${item.reciterId}'
              '@${item.translationId}#${item.tafsirId}:$ayahsStr';
        })
        .join(' | ');
  }

  static (String, String) _splitOnce(String input, String delimiter) {
    final idx = input.indexOf(delimiter);
    if (idx == -1) return (input, '');
    return (input.substring(0, idx), input.substring(idx + delimiter.length));
  }
}
