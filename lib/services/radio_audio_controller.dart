import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../models/station.dart';

enum RadioStatus { idle, loading, playing, paused, error }

/// Thin wrapper around just_audio: station switching, play/pause,
/// volume (0..1) and loading / error handling.
class RadioAudioController extends ChangeNotifier {
  RadioAudioController({AudioPlayer? player})
      : _player = player ?? AudioPlayer();

  final AudioPlayer _player;
  RadioStatus _status = RadioStatus.idle;
  String? _errorMessage;
  String? _loadedStationId;
  double _volume = 0.8;
  bool _disposed = false;

  RadioStatus get status => _status;
  String? get errorMessage => _errorMessage;
  double get volume => _volume;
  bool get isPlaying => _status == RadioStatus.playing;
  bool get isLoading => _status == RadioStatus.loading;

  Future<void> init() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      await _player.setVolume(_volume);
      _player.playerStateStream.listen((state) {
        if (_status == RadioStatus.error) return;
        final buffering = state.processingState == ProcessingState.loading ||
            state.processingState == ProcessingState.buffering;
        if (state.playing) {
          _set(buffering ? RadioStatus.loading : RadioStatus.playing);
        } else if (_loadedStationId != null && _status != RadioStatus.loading) {
          _set(RadioStatus.paused);
        }
      }, onError: (Object e) => _fail(e));
    } catch (e) {
      _fail(e);
    }
  }

  /// Load [station]'s audio stream and (optionally) start playing it.
  Future<void> load(Station station, {bool autoPlay = true}) async {
    _errorMessage = null;
    _set(RadioStatus.loading);
    try {
      if (_loadedStationId != station.id) {
        await _player.stop();
        await _player.setUrl(station.streamUrl);
        _loadedStationId = station.id;
      }
      if (autoPlay) {
        // Do not await: play() completes only when playback stops.
        _player.play();
      } else {
        _set(RadioStatus.paused);
      }
    } catch (e) {
      _fail(e);
    }
  }

  Future<void> pause() async {
    try {
      await _player.pause();
      if (_status != RadioStatus.error)
        _set(_loadedStationId == null ? RadioStatus.idle : RadioStatus.paused);
    } catch (e) {
      _fail(e);
    }
  }

  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {}
    _loadedStationId = null;
    _errorMessage = null;
    _set(RadioStatus.idle);
  }

  Future<void> setVolume(double value) async {
    _volume = value.clamp(0.0, 1.0).toDouble();
    try {
      await _player.setVolume(_volume);
    } catch (_) {}
    _notify();
  }

  void _fail(Object e) {
    _errorMessage = e.toString();
    _loadedStationId = null;
    _set(RadioStatus.error);
  }

  void _set(RadioStatus s) {
    _status = s;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _player.dispose();
    super.dispose();
  }
}
