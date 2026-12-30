/// Engine-level playback state record emitted by [AudioEngine].
typedef EnginePlaybackEvent = ({bool playing, bool buffering, bool completed});

/// Platform-agnostic audio playback contract allowing deterministic unit testing.
abstract interface class AudioEngine {
  Stream<Duration> get positionStream;
  Stream<Duration?> get durationStream;
  Stream<EnginePlaybackEvent> get playbackStream;

  Future<void> setUrl(String url, {Duration? initialPosition});
  Future<void> setFilePath(String path, {Duration? initialPosition});
  Future<void> play();
  Future<void> pause();
  Future<void> stop();
  Future<void> seek(Duration position);
  Future<void> setSpeed(double speed);
  Future<void> dispose();
}
