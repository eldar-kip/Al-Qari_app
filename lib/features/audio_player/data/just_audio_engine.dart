import 'dart:async';

import 'package:al_qari_mobile/features/audio_player/domain/repositories/audio_engine.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

/// Production [AudioEngine] backed by `just_audio` and `audio_session`.
final class JustAudioEngine implements AudioEngine {
  JustAudioEngine({AudioPlayer? player}) : _player = player ?? AudioPlayer();

  final AudioPlayer _player;
  bool _sessionConfigured = false;
  StreamSubscription<void>? _becomingNoisySub;

  Future<void> _ensureAudioSession() async {
    if (_sessionConfigured) return;
    _sessionConfigured = true;
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      _becomingNoisySub = session.becomingNoisyEventStream.listen((_) {
        unawaited(_player.pause());
      });
    } catch (_) {
      // Safe fallback when audio session plugin is unavailable in tests/desktop.
    }
  }

  @override
  Stream<Duration> get positionStream => _player.positionStream;

  @override
  Stream<Duration?> get durationStream => _player.durationStream;

  @override
  Stream<EnginePlaybackEvent> get playbackStream =>
      _player.playerStateStream.map(
        (s) => (
          playing: s.playing,
          buffering:
              s.processingState == ProcessingState.loading ||
              s.processingState == ProcessingState.buffering,
          completed: s.processingState == ProcessingState.completed,
        ),
      );

  @override
  Future<void> setUrl(String url, {Duration? initialPosition}) async {
    await _ensureAudioSession();
    await _player.setUrl(url, initialPosition: initialPosition);
  }

  @override
  Future<void> setFilePath(String path, {Duration? initialPosition}) async {
    await _ensureAudioSession();
    await _player.setFilePath(path, initialPosition: initialPosition);
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  @override
  Future<void> dispose() async {
    await _becomingNoisySub?.cancel();
    await _player.dispose();
  }
}
