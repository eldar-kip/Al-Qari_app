import 'dart:io';

import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/storage/cache_service.dart';
import 'package:al_qari_mobile/features/playlists/data/datasources/playlist_remote_datasource.dart';
import 'package:al_qari_mobile/features/playlists/data/models/playlist_json_parser.dart';
import 'package:al_qari_mobile/features/playlists/data/repositories/playlist_repository_impl.dart';
import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockPlaylistRemoteDataSource extends Mock
    implements PlaylistRemoteDataSource {}

void main() {
  late Directory tempDir;
  late FileCacheService cache;
  late _MockPlaylistRemoteDataSource remote;
  late PlaylistRepositoryImpl repo;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('alqari_pl_repo_');
    cache = FileCacheService(directoryResolver: () async => tempDir);
    remote = _MockPlaylistRemoteDataSource();
    repo = PlaylistRepositoryImpl(
      remoteDataSource: remote,
      cacheService: cache,
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'getPlaylist caches result and invalidates cache on updatePlaylist',
    () async {
      final nowMicros = DateTime.utc(2026, 5, 1).microsecondsSinceEpoch;
      when(() => remote.getPlaylist('pl-1')).thenAnswer(
        (_) async => {
          'id': 'pl-1',
          'title': 'Hifz Plan',
          'data': r'1%hafs$rec_64k@ru#saddi:1-7',
          'is_public': true,
          'created_at': nowMicros,
          'updated_at': nowMicros,
          'owner': {'id': 'u-1', 'username': 'eldar', 'avatar_url': null},
        },
      );
      when(
        () => remote.updatePlaylist(playlistId: 'pl-1', title: 'Updated Plan'),
      ).thenAnswer((_) async {});

      final first = await repo.getPlaylist('pl-1');
      final second = await repo.getPlaylist('pl-1');

      expect(first, isA<Success<PlaylistEntity>>());
      expect(second, isA<Success<PlaylistEntity>>());
      verify(() => remote.getPlaylist('pl-1')).called(1);

      await repo.updatePlaylist(playlistId: 'pl-1', title: 'Updated Plan');
      await repo.getPlaylist('pl-1');

      verify(() => remote.getPlaylist('pl-1')).called(1);
    },
  );

  test('PlaylistJsonParser defensively parses SQL owner alias on members', () {
    final member = PlaylistJsonParser.parseMember(const {
      'playlist_id': 'pl-1',
      'user_id': 'u-2',
      'role': 'editor',
      'added_at': 1700000000000000,
      'owner': {'id': 'u-2', 'username': 'amir', 'avatar_url': null},
    });

    expect(member.role, PlaylistRole.editor);
    expect(member.user?.username, 'amir');
    expect(member.resolvedUserId, 'u-2');
    expect(member.addedAt, isNotNull);
  });

  test('getOwnedPlaylists and getSharedPlaylists cache lists and fall back offline', () async {
    final nowMicros = DateTime.utc(2026, 5, 1).microsecondsSinceEpoch;
    when(() => remote.getOwnedPlaylists()).thenAnswer(
      (_) async => {
        'user_id': 'u-1',
        'playlists': [
          {
            'id': 'own-1',
            'title': 'Cached Owned',
            'data': r'1%hafs$rec_64k@ru#saddi:1-7',
            'is_public': false,
            'created_at': nowMicros,
            'updated_at': nowMicros,
          },
        ],
      },
    );
    when(() => remote.getSharedPlaylists()).thenAnswer(
      (_) async => {
        'user_id': 'u-1',
        'playlists': [
          {
            'id': 'sh-1',
            'title': 'Cached Shared',
            'data': r'2%hafs$rec_64k@ru#saddi:255',
            'is_public': false,
            'role': 'viewer',
            'created_at': nowMicros,
            'updated_at': nowMicros,
          },
        ],
      },
    );

    final owned = await repo.getOwnedPlaylists(cacheUserId: 'u-1');
    final shared = await repo.getSharedPlaylists(cacheUserId: 'u-1');
    expect(owned, isA<Success<List<PlaylistEntity>>>());
    expect(shared, isA<Success<List<PlaylistEntity>>>());

    final cachedOwned = await repo.getCachedOwnedPlaylists('u-1');
    final cachedShared = await repo.getCachedSharedPlaylists('u-1');
    expect(cachedOwned?.single.title, 'Cached Owned');
    expect(cachedShared?.single.title, 'Cached Shared');

    // Offline fallback returns cached playlists when remote throws.
    when(() => remote.getOwnedPlaylists()).thenThrow(Exception('Offline'));
    final fallback = await repo.getOwnedPlaylists(cacheUserId: 'u-1');
    expect(fallback, isA<Success<List<PlaylistEntity>>>());
    expect(
      (fallback as Success<List<PlaylistEntity>>).data.single.title,
      'Cached Owned',
    );

    await repo.clearUserPlaylistCaches('u-1');
    expect(await repo.getCachedOwnedPlaylists('u-1'), isNull);
    expect(await repo.getCachedSharedPlaylists('u-1'), isNull);
  });
}
