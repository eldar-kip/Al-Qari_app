import 'dart:async';

import 'package:al_qari_mobile/features/audio_player/domain/repositories/audio_engine.dart';

/// Deterministic in-memory [AudioEngine] test double for unit and widget tests.
final class FakeAudioEngine implements AudioEngine {
  final _positionController = StreamController<Duration>.broadcast();
  final _durationController = StreamController<Duration?>.broadcast();
  final _playbackController = StreamController<EnginePlaybackEvent>.broadcast();

  String? lastUrl;
  String? lastFilePath;
  Duration? lastInitialPosition;
  Duration? lastSeekPosition;
  double lastSpeed = 1.0;
  int playCalls = 0;
  int pauseCalls = 0;
  int stopCalls = 0;

  @override
  Stream<Duration> get positionStream => _positionController.stream;

  @override
  Stream<Duration?> get durationStream => _durationController.stream;

  @override
  Stream<EnginePlaybackEvent> get playbackStream => _playbackController.stream;

  void emitPosition(Duration position) => _positionController.add(position);
  void emitDuration(Duration duration) => _durationController.add(duration);
  void emitPlayback(EnginePlaybackEvent event) =>
      _playbackController.add(event);

  @override
  Future<void> setUrl(String url, {Duration? initialPosition}) async {
    lastUrl = url;
    lastInitialPosition = initialPosition;
  }

  @override
  Future<void> setFilePath(String path, {Duration? initialPosition}) async {
    lastFilePath = path;
    lastInitialPosition = initialPosition;
  }

  @override
  Future<void> play() async {
    playCalls++;
    _playbackController.add((
      playing: true,
      buffering: false,
      completed: false,
    ));
  }

  @override
  Future<void> pause() async {
    pauseCalls++;
    _playbackController.add((
      playing: false,
      buffering: false,
      completed: false,
    ));
  }

  @override
  Future<void> stop() async {
    stopCalls++;
    _playbackController.add((
      playing: false,
      buffering: false,
      completed: false,
    ));
  }

  @override
  Future<void> seek(Duration position) async {
    lastSeekPosition = position;
    _positionController.add(position);
  }

  @override
  Future<void> setSpeed(double speed) async {
    lastSpeed = speed;
  }

  @override
  Future<void> dispose() async {
    await _positionController.close();
    await _durationController.close();
    await _playbackController.close();
  }
}
