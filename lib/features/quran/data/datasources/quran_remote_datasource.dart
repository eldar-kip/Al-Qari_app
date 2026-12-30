import 'package:dio/dio.dart';

/// Remote Dio data source for `/metadata/*` and `/quran/*` endpoints.
abstract interface class QuranRemoteDataSource {
  Future<Map<String, Object?>> getMetadataRaw();
  Future<List<Object?>> getQuotesRaw(String lang);
  Future<List<Object?>> getRiwayahListRaw(String riwayahType);
  Future<List<Object?>> getTranslationListRaw(String langType);
  Future<Map<String, Object?>> getSurahRaw(String riwayahType, int surahId);
  Future<Map<String, Object?>> getTranslatedSurahRaw(String lang, int surahId);
  Future<Map<String, Object?>> getTranscriptionSurahRaw(
    String riwayahType,
    String lang,
    int surahId,
  );
  Future<Map<String, Object?>> getTafsirSurahRaw(String edition, int surahId);
  Future<List<Object?>> getTimestampsRaw(String riwayahType, String reciterId);
  Future<String> getAudioUrl(String riwayahType, String reciterId, int surahId);
}

final class DioQuranRemoteDataSource implements QuranRemoteDataSource {
  const DioQuranRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<Map<String, Object?>> getMetadataRaw() async {
    final res = await _dio.get<Map<String, Object?>>('/metadata/');
    return _requireMap(res);
  }

  @override
  Future<List<Object?>> getQuotesRaw(String lang) async {
    final res = await _dio.get<List<Object?>>('/quran/quote/$lang');
    return _requireList(res);
  }

  @override
  Future<List<Object?>> getRiwayahListRaw(String riwayahType) async {
    final res = await _dio.get<List<Object?>>('/quran/riwayah/$riwayahType');
    return _requireList(res);
  }

  @override
  Future<List<Object?>> getTranslationListRaw(String langType) async {
    final res = await _dio.get<List<Object?>>('/quran/translation/$langType');
    return _requireList(res);
  }

  @override
  Future<Map<String, Object?>> getSurahRaw(
    String riwayahType,
    int surahId,
  ) async {
    final res = await _dio.get<Map<String, Object?>>(
      '/quran/riwayah/$riwayahType/$surahId',
    );
    return _requireMap(res);
  }

  @override
  Future<Map<String, Object?>> getTranslatedSurahRaw(
    String lang,
    int surahId,
  ) async {
    final res = await _dio.get<Map<String, Object?>>(
      '/quran/translation/$lang/$surahId',
    );
    return _requireMap(res);
  }

  @override
  Future<Map<String, Object?>> getTranscriptionSurahRaw(
    String riwayahType,
    String lang,
    int surahId,
  ) async {
    final res = await _dio.get<Map<String, Object?>>(
      '/quran/transcription/$riwayahType/$lang/$surahId',
    );
    return _requireMap(res);
  }

  @override
  Future<Map<String, Object?>> getTafsirSurahRaw(
    String edition,
    int surahId,
  ) async {
    final res = await _dio.get<Map<String, Object?>>(
      '/quran/tafsir/$edition/$surahId',
    );
    return _requireMap(res);
  }

  @override
  Future<List<Object?>> getTimestampsRaw(
    String riwayahType,
    String reciterId,
  ) async {
    final res = await _dio.get<List<Object?>>(
      '/quran/audio/$riwayahType/$reciterId/timestamps',
    );
    return _requireList(res);
  }

  @override
  Future<String> getAudioUrl(
    String riwayahType,
    String reciterId,
    int surahId,
  ) async {
    final res = await _dio.get<Map<String, Object?>>(
      '/quran/audio/$riwayahType/$reciterId/$surahId',
    );
    final data = _requireMap(res);
    final url = data['url'];
    if (url is! String || url.isEmpty) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: 'Audio URL missing in server response',
      );
    }
    return url;
  }

  Map<String, Object?> _requireMap(Response<Map<String, Object?>> res) {
    final data = res.data;
    if (data == null) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: 'Expected JSON object from ${res.requestOptions.path}',
      );
    }
    return data;
  }

  List<Object?> _requireList(Response<List<Object?>> res) {
    final data = res.data;
    if (data == null) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: 'Expected JSON array from ${res.requestOptions.path}',
      );
    }
    return data;
  }
}
