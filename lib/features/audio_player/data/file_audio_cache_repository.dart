import 'dart:io';

import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/features/audio_player/domain/repositories/audio_cache_repository.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

/// File-system backed offline surah MP3 store using atomic temp-file downloads.
final class FileAudioCacheRepository implements AudioCacheRepository {
  FileAudioCacheRepository({
    required this.dio,
    Future<Directory> Function()? directoryResolver,
  }) : _directoryResolver = directoryResolver ?? _defaultAudioDirectory;

  final Dio dio;
  final Future<Directory> Function() _directoryResolver;
  final Map<String, CancelToken> _activeCancelTokens = <String, CancelToken>{};

  static Future<Directory> _defaultAudioDirectory() async {
    final baseDir = await getApplicationSupportDirectory();
    final dir = Directory('${baseDir.path}/al_qari_audio');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final nomedia = File('${dir.path}/.nomedia');
    if (!await nomedia.exists()) {
      await nomedia.create();
    }
    return dir;
  }

  Future<File> _fileFor({
    required String riwayahId,
    required String reciterId,
    required int surahId,
  }) async {
    final dir = await _directoryResolver();
    final key = audioCacheKey(
      riwayahId: riwayahId,
      reciterId: reciterId,
      surahId: surahId,
    );
    return File('${dir.path}/$key.mp3');
  }

  @override
  Future<String?> getLocalFilePath({
    required String riwayahId,
    required String reciterId,
    required int surahId,
  }) async {
    try {
      final file = await _fileFor(
        riwayahId: riwayahId,
        reciterId: reciterId,
        surahId: surahId,
      );
      if (await file.exists() && await file.length() > 0) {
        return file.path;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Set<String>> listDownloadedKeys() async {
    try {
      final dir = await _directoryResolver();
      if (!await dir.exists()) return const <String>{};
      final keys = <String>{};
      await for (final entity in dir.list()) {
        if (entity is File && entity.path.endsWith('.mp3')) {
          final name = entity.uri.pathSegments.last;
          keys.add(name.substring(0, name.length - 4));
        }
      }
      return keys;
    } catch (_) {
      return const <String>{};
    }
  }

  @override
  Future<Result<String>> downloadSurahAudio({
    required String url,
    required String riwayahId,
    required String reciterId,
    required int surahId,
    void Function(double progress)? onProgress,
  }) async {
    final key = audioCacheKey(
      riwayahId: riwayahId,
      reciterId: reciterId,
      surahId: surahId,
    );
    final cancelToken = CancelToken();
    _activeCancelTokens[key] = cancelToken;

    File? tempFile;
    try {
      final targetFile = await _fileFor(
        riwayahId: riwayahId,
        reciterId: reciterId,
        surahId: surahId,
      );
      tempFile = File('${targetFile.path}.part');
      if (await tempFile.exists()) {
        await tempFile.delete();
      }

      var lastReportedProgress = -1.0;
      var lastReportedAt = DateTime.fromMillisecondsSinceEpoch(0);

      await dio.download(
        url,
        tempFile.path,
        cancelToken: cancelToken,
        deleteOnError: true,
        options: Options(
          headers: const <String, Object?>{'Accept': '*/*'},
          receiveTimeout: const Duration(minutes: 5),
          sendTimeout: const Duration(seconds: 30),
        ),
        onReceiveProgress: (received, total) {
          if (total <= 0) return;
          final ratio = (received / total).clamp(0.0, 1.0);
          final now = DateTime.now();
          if (ratio >= 1.0 ||
              (ratio - lastReportedProgress) >= 0.02 ||
              now.difference(lastReportedAt) >=
                  const Duration(milliseconds: 150)) {
            lastReportedProgress = ratio;
            lastReportedAt = now;
            onProgress?.call(ratio);
          }
        },
      );

      if (!await tempFile.exists() || await tempFile.length() == 0) {
        return const FailureResult(
          NetworkFailure(message: 'Downloaded audio file is empty'),
        );
      }

      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      await tempFile.rename(targetFile.path);
      return Success(targetFile.path);
    } on DioException catch (e) {
      await _safeDelete(tempFile);
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (e) {
      await _safeDelete(tempFile);
      return FailureResult(UnknownFailure(cause: e));
    } finally {
      if (identical(_activeCancelTokens[key], cancelToken)) {
        _activeCancelTokens.remove(key);
      }
    }
  }

  @override
  void cancelDownload({
    required String riwayahId,
    required String reciterId,
    required int surahId,
  }) {
    final key = audioCacheKey(
      riwayahId: riwayahId,
      reciterId: reciterId,
      surahId: surahId,
    );
    final token = _activeCancelTokens.remove(key);
    if (token != null && !token.isCancelled) {
      token.cancel('Download cancelled by user');
    }
  }

  Future<void> _safeDelete(File? file) async {
    if (file == null) return;
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }

  @override
  Future<void> deleteDownloadedAudio({
    required String riwayahId,
    required String reciterId,
    required int surahId,
  }) async {
    final file = await _fileFor(
      riwayahId: riwayahId,
      reciterId: reciterId,
      surahId: surahId,
    );
    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<int> getTotalBytes() async {
    try {
      final dir = await _directoryResolver();
      if (!await dir.exists()) return 0;
      var total = 0;
      await for (final entity in dir.list()) {
        if (entity is File && entity.path.endsWith('.mp3')) {
          total += await entity.length();
        }
      }
      return total;
    } catch (_) {
      return 0;
    }
  }

  @override
  Future<void> clearAll() async {
    final dir = await _directoryResolver();
    if (!await dir.exists()) return;
    await for (final entity in dir.list()) {
      if (entity is File) {
        await entity.delete();
      }
    }
  }
}
