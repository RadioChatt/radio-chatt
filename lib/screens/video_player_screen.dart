import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

import '../l10n/l10n.dart';
import '../models/station.dart';
import '../services/radio_audio_controller.dart';
import '../state/app_state.dart';
import '../widgets/player_layout.dart';
import '../widgets/studio_visualizer.dart';
import 'blocked_screen.dart';

/// Video page: shows the station's live video stream full-bleed behind the
/// controls and chat overlay. If the station has no video stream, or the
/// stream fails, a dark "live studio" visualizer is shown and the audio
/// stream plays instead (so the user never gets a dead page).
class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({super.key});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late final AppState _app;
  VideoPlayerController? _video;
  String? _loadedStationId;
  String? _loadedUrl;
  bool _failed = false;
  bool _initializing = false;
  int _loadToken = 0;
  double _lastVolume = -1;

  @override
  void initState() {
    super.initState();
    _app = context.read<AppState>();
    _app.addListener(_sync);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _app.setMode(PlayMode.video);
      _sync();
    });
  }

  @override
  void dispose() {
    _app.removeListener(_sync);
    _loadToken++;
    _video?.removeListener(_onVideoTick);
    _video?.dispose();
    super.dispose();
  }

  void _sync() {
    if (!mounted) return;
    if (_app.fullyBlocked) {
      _releaseVideo();
      return;
    }
    final station = _app.currentStation;
    if (_loadedStationId != station.id ||
        _loadedUrl != station.videoStreamUrl) {
      _loadFor(station);
      return;
    }
    final v = _video;
    if (v != null && v.value.isInitialized) {
      if (_lastVolume != _app.volume) {
        _lastVolume = _app.volume;
        v.setVolume(_app.volume);
      }
      if (_app.playIntent && !v.value.isPlaying) {
        v.play();
      } else if (!_app.playIntent && v.value.isPlaying) {
        v.pause();
      }
    }
  }

  void _releaseVideo() {
    final v = _video;
    _video = null;
    _loadedStationId = null;
    _loadedUrl = null;
    v?.removeListener(_onVideoTick);
    v?.dispose();
  }

  Future<void> _loadFor(Station station) async {
    final token = ++_loadToken;
    final old = _video;
    _video = null;
    old?.removeListener(_onVideoTick);
    old?.dispose();
    _loadedStationId = station.id;
    _loadedUrl = station.videoStreamUrl;
    _failed = false;
    _lastVolume = -1;

    if (!station.hasVideo) {
      _useAudioFallback(failed: false);
      return;
    }

    setState(() => _initializing = true);
    _app.useAudioOutput(false); // the video stream carries its own audio
    final controller = VideoPlayerController.networkUrl(
        Uri.parse(station.videoStreamUrl!.trim()));
    try {
      await controller.initialize();
      if (!mounted || token != _loadToken) {
        await controller.dispose();
        return;
      }
      controller.addListener(_onVideoTick);
      await controller.setVolume(_app.volume);
      _lastVolume = _app.volume;
      if (_app.playIntent) await controller.play();
      setState(() {
        _video = controller;
        _initializing = false;
      });
    } catch (_) {
      await controller.dispose();
      if (!mounted || token != _loadToken) return;
      _useAudioFallback(failed: true);
    }
  }

  void _useAudioFallback({required bool failed}) {
    if (!mounted) return;
    setState(() {
      _failed = failed;
      _initializing = false;
    });
    _app.useAudioOutput(true);
    if (_app.playIntent) _app.audio.load(_app.currentStation);
  }

  void _onVideoTick() {
    final v = _video;
    if (v == null || !mounted) return;
    if (v.value.hasError) {
      // Mid-stream failure -> studio fallback + audio.
      v.removeListener(_onVideoTick);
      v.dispose();
      _video = null;
      _useAudioFallback(failed: true);
      return;
    }
    setState(() {}); // buffering indicator
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    if (app.fullyBlocked) return const BlockedScreen();

    final v = _video;
    final hasVideo = v != null && v.value.isInitialized;
    final audioStatus = app.audioStatus;
    final isLoading = _initializing ||
        (hasVideo
            ? (app.playIntent && v.value.isBuffering)
            : (app.playIntent && audioStatus == RadioStatus.loading));
    final error =
        (!hasVideo && app.playIntent && audioStatus == RadioStatus.error)
            ? context.t('player.error')
            : null;
    final playing = app.playIntent && !isLoading && error == null;

    final Widget stage;
    if (hasVideo) {
      stage = ColoredBox(
        color: Colors.black,
        child: FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: v.value.size.width == 0 ? 16 : v.value.size.width,
            height: v.value.size.height == 0 ? 9 : v.value.size.height,
            child: VideoPlayer(v),
          ),
        ),
      );
    } else {
      stage = LiveStudioBackdrop(
        active: playing,
        label:
            _failed ? context.t('video.failed') : context.t('video.noStream'),
        onAirLabel: context.t('video.onAir'),
      );
    }

    return PlayerLayout(
      mode: PlayMode.video,
      stage: stage,
      isLoading: isLoading,
      errorText: error,
    );
  }
}
