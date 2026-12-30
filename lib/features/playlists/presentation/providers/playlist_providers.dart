import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/network/dio_client.dart';
import 'package:al_qari_mobile/core/storage/cache_service.dart';
import 'package:al_qari_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:al_qari_mobile/features/playlists/data/datasources/playlist_remote_datasource.dart';
import 'package:al_qari_mobile/features/playlists/data/repositories/playlist_repository_impl.dart';
import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';
import 'package:al_qari_mobile/features/playlists/domain/playlist_dsl_codec.dart';
import 'package:al_qari_mobile/features/playlists/domain/repositories/playlist_repository.dart';
import 'package:al_qari_mobile/features/quran/domain/entities/quran_entities.dart';
import 'package:al_qari_mobile/features/quran/presentation/providers/quran_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'playlist_providers.g.dart';

@Riverpod(keepAlive: true)
PlaylistRemoteDataSource playlistRemoteDataSource(Ref ref) {
  return DioPlaylistRemoteDataSource(ref.watch(dioProvider));
}

@Riverpod(keepAlive: true)
PlaylistRepository playlistRepository(Ref ref) {
  return PlaylistRepositoryImpl(
    remoteDataSource: ref.watch(playlistRemoteDataSourceProvider),
    cacheService: ref.watch(cacheServiceProvider),
  );
}

@riverpod
Future<List<PlaylistEntity>> ownedPlaylists(Ref ref) async {
  final session = ref.watch(authSessionProvider);
  if (session == null) return const [];
  final result = await ref
      .watch(playlistRepositoryProvider)
      .getOwnedPlaylists();
  return switch (result) {
    Success(:final data) => data,
    FailureResult(:final failure) => throw failure,
  };
}

@riverpod
Future<List<PlaylistEntity>> sharedPlaylists(Ref ref) async {
  final session = ref.watch(authSessionProvider);
  if (session == null) return const [];
  final result = await ref
      .watch(playlistRepositoryProvider)
      .getSharedPlaylists();
  return switch (result) {
    Success(:final data) => data,
    FailureResult(:final failure) => throw failure,
  };
}

@riverpod
Future<List<PlaylistEntity>> publicPlaylists(
  Ref ref, {
  String query = '',
}) async {
  final repo = ref.watch(playlistRepositoryProvider);
  final trimmed = query.trim();
  final result = trimmed.isEmpty
      ? await repo.getPublicPlaylists(limit: 40)
      : await repo.searchPublicPlaylists(trimmed, limit: 40);
  return switch (result) {
    Success(:final data) => data,
    FailureResult(:final failure) => throw failure,
  };
}

@riverpod
Future<PlaylistEntity> playlistDetail(Ref ref, String playlistId) async {
  final result = await ref
      .watch(playlistRepositoryProvider)
      .getPlaylist(playlistId);
  return switch (result) {
    Success(:final data) => data,
    FailureResult(:final failure) => throw failure,
  };
}

@riverpod
Future<List<PlaylistMemberEntity>> playlistMembers(
  Ref ref,
  String playlistId,
) async {
  final result = await ref
      .watch(playlistRepositoryProvider)
      .getMembers(playlistId);
  return switch (result) {
    Success(:final data) => data,
    FailureResult(:final failure) => throw failure,
  };
}

/// Loads full [UnifiedSurah] content for a single decoded [PlaylistTrack] config.
@riverpod
Future<UnifiedSurah> playlistTrackSurah(
  Ref ref, {
  required int surahNumber,
  required String riwayahId,
  required String reciterId,
  required String translationId,
  required String tafsirId,
}) async {
  final metadata = ref.watch(quranMetadataProvider).value;
  final effectiveRiwayah = riwayahId.isNotEmpty ? riwayahId : 'hafs';
  final effectiveLang = translationId.isNotEmpty ? translationId : 'en';
  final effectiveTafsir = tafsirId.isNotEmpty
      ? tafsirId
      : 'ru-tafseer-al-saddi';
  final effectiveReciter = reciterId.isNotEmpty
      ? reciterId
      : 'abdur_rashid_sufi_qdc_64k';
  final transcriptionLang =
      metadata?.resolveTranscriptionLang(effectiveRiwayah, effectiveLang) ??
      effectiveLang;

  final result = await ref
      .watch(quranRepositoryProvider)
      .getUnifiedSurah(
        surahId: surahNumber,
        riwayahId: effectiveRiwayah,
        langId: effectiveLang,
        tafsirId: effectiveTafsir,
        transcriptionLang: transcriptionLang,
        reciterId: effectiveReciter,
      );
  return switch (result) {
    Success(:final data) => data,
    FailureResult(:final failure) => throw failure,
  };
}

/// Mutation controller coordinating playlist CRUD, sharing, forking, and cache invalidation.
/// Kept alive because screens invoke its methods via `ref.read(...notifier)` across async gaps.
@Riverpod(keepAlive: true)
class PlaylistActionsController extends _$PlaylistActionsController {
  @override
  void build() {}

  Future<Result<String>> createPlaylist({
    required String title,
    required List<PlaylistTrack> tracks,
    required bool isPublic,
  }) async {
    final encoded = PlaylistDslCodec.encode(tracks);
    final result = await ref
        .read(playlistRepositoryProvider)
        .createPlaylist(title: title, data: encoded, isPublic: isPublic);
    if (result is Success<String> && ref.mounted) {
      ref.invalidate(ownedPlaylistsProvider);
      if (isPublic) ref.invalidate(publicPlaylistsProvider);
    }
    return result;
  }

  Future<Result<void>> updatePlaylist({
    required String playlistId,
    required String title,
    required List<PlaylistTrack> tracks,
    required bool isPublic,
  }) async {
    final encoded = PlaylistDslCodec.encode(tracks);
    final result = await ref
        .read(playlistRepositoryProvider)
        .updatePlaylist(
          playlistId: playlistId,
          title: title,
          data: encoded,
          isPublic: isPublic,
        );
    if (result is Success<void> && ref.mounted) {
      ref.invalidate(playlistDetailProvider(playlistId));
      ref.invalidate(ownedPlaylistsProvider);
      ref.invalidate(sharedPlaylistsProvider);
      ref.invalidate(publicPlaylistsProvider);
    }
    return result;
  }

  Future<Result<void>> deletePlaylist(String playlistId) async {
    final result = await ref
        .read(playlistRepositoryProvider)
        .deletePlaylist(playlistId);
    if (result is Success<void> && ref.mounted) {
      ref.invalidate(ownedPlaylistsProvider);
      ref.invalidate(sharedPlaylistsProvider);
      ref.invalidate(publicPlaylistsProvider);
    }
    return result;
  }

  Future<Result<String>> forkPlaylist(String playlistId) async {
    final result = await ref
        .read(playlistRepositoryProvider)
        .forkPlaylist(playlistId);
    if (result is Success<String> && ref.mounted) {
      ref.invalidate(ownedPlaylistsProvider);
    }
    return result;
  }

  Future<Result<String>> generateShareToken({
    required String playlistId,
    required PlaylistRole role,
    int expiresInHours = 24,
  }) {
    return ref
        .read(playlistRepositoryProvider)
        .generateShareToken(
          playlistId: playlistId,
          role: role,
          expiresInHours: expiresInHours,
        );
  }

  Future<Result<({String playlistId, PlaylistRole role})>> joinByToken(
    String token,
  ) async {
    final result = await ref
        .read(playlistRepositoryProvider)
        .joinPlaylist(token);
    if (result is Success<({String playlistId, PlaylistRole role})> &&
        ref.mounted) {
      ref.invalidate(sharedPlaylistsProvider);
    }
    return result;
  }

  Future<Result<void>> removeMember({
    required String playlistId,
    required String targetUserId,
  }) async {
    final result = await ref
        .read(playlistRepositoryProvider)
        .removeMember(playlistId: playlistId, targetUserId: targetUserId);
    if (result is Success<void> && ref.mounted) {
      ref.invalidate(playlistMembersProvider(playlistId));
    }
    return result;
  }
}
