import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'cache_service.g.dart';

/// File-backed JSON cache with TTL and optional offline stale fallback.
abstract interface class CacheService {
  Future<Object?> read(String key, {bool allowExpired = false});
  Future<void> write(String key, Object? data, {Duration ttl});
  Future<void> delete(String key);
  Future<void> clear();
}

final class FileCacheService implements CacheService {
  FileCacheService({Future<Directory> Function()? directoryResolver})
    : _directoryResolver = directoryResolver ?? _defaultCacheDirectory;

  static const Duration defaultTtl = Duration(minutes: 30);

  final Future<Directory> Function() _directoryResolver;

  static Future<Directory> _defaultCacheDirectory() async {
    final baseDir = await getApplicationSupportDirectory();
    final cacheDir = Directory('${baseDir.path}/al_qari_cache');
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    return cacheDir;
  }

  Future<File> _fileForKey(String key) async {
    final dir = await _directoryResolver();
    final hash = _hashKey(key);
    return File('${dir.path}/$hash.json');
  }

  static String _hashKey(String input) {
    final bytes = utf8.encode(input);
    var h1 = 0x811c9dc5;
    var h2 = 0x811c9dc5 ^ 0xdeadbeef;
    for (final b in bytes) {
      h1 ^= b;
      h1 = (h1 * 0x01000193) & 0xffffffff;
      h2 ^= b;
      h2 = (h2 * 0x01000193) & 0xffffffff;
    }
    return '${h1.toRadixString(16).padLeft(8, '0')}'
        '${h2.toRadixString(16).padLeft(8, '0')}_${bytes.length}';
  }

  @override
  Future<Object?> read(String key, {bool allowExpired = false}) async {
    try {
      final file = await _fileForKey(key);
      if (!await file.exists()) return null;

      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return null;

      final createdAtMs = decoded['createdAt'];
      final ttlMs = decoded['ttlMs'];
      if (createdAtMs is! int || ttlMs is! int) return null;

      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final isExpired = nowMs - createdAtMs >= ttlMs;

      if (isExpired && !allowExpired) {
        return null;
      }

      return decoded['data'];
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(
    String key,
    Object? data, {
    Duration ttl = defaultTtl,
  }) async {
    final file = await _fileForKey(key);
    final envelope = <String, Object?>{
      'createdAt': DateTime.now().millisecondsSinceEpoch,
      'ttlMs': ttl.inMilliseconds,
      'data': data,
    };
    await file.writeAsString(jsonEncode(envelope), flush: true);
  }

  @override
  Future<void> delete(String key) async {
    final file = await _fileForKey(key);
    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<void> clear() async {
    final dir = await _directoryResolver();
    if (await dir.exists()) {
      await for (final entity in dir.list()) {
        if (entity is File) {
          await entity.delete();
        }
      }
    }
  }
}

@Riverpod(keepAlive: true)
CacheService cacheService(Ref ref) => FileCacheService();
