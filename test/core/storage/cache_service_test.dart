import 'dart:io';

import 'package:al_qari_mobile/core/storage/cache_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDir;
  late FileCacheService cache;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('alqari_cache_test_');
    cache = FileCacheService(directoryResolver: () async => tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('writes and reads JSON payload before TTL expires', () async {
    await cache.write('metadata', const {
      'translations': ['ru', 'en'],
    }, ttl: const Duration(minutes: 5));

    final result = await cache.read('metadata');
    expect(result, const {
      'translations': ['ru', 'en'],
    });
  });

  test('returns null when expired unless allowExpired is true', () async {
    await cache.write('surah_1', const {'id': 1}, ttl: Duration.zero);

    expect(await cache.read('surah_1'), isNull);
    expect(await cache.read('surah_1', allowExpired: true), const {'id': 1});
  });

  test('deletes individual keys and clears all entries', () async {
    await cache.write('k1', const {'a': 1});
    await cache.write('k2', const {'b': 2});

    await cache.delete('k1');
    expect(await cache.read('k1'), isNull);
    expect(await cache.read('k2'), const {'b': 2});

    await cache.clear();
    expect(await cache.read('k2'), isNull);
  });
}
