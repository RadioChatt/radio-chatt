import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../services/radio_audio_controller.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/player_layout.dart';
import '../widgets/studio_visualizer.dart';
import 'blocked_screen.dart';

/// Audio-only page: lighter on data – only the audio stream (just_audio),
/// station artwork + visualizer, the shared controls and chat overlay.
class AudioPlayerScreen extends StatefulWidget {
  const AudioPlayerScreen({super.key});

  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen> {
  @override
  void initState() {
    super.initState();
    final app = context.read<AppState>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      app.setMode(PlayMode.audio);
      app.useAudioOutput(true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    if (app.fullyBlocked) return const BlockedScreen();

    final status = app.audioStatus;
    final isLoading = app.playIntent && status == RadioStatus.loading;
    final error = app.playIntent && status == RadioStatus.error
        ? context.t('player.error')
        : null;
    final playing = app.playIntent && status == RadioStatus.playing;
    final cs = Theme.of(context).colorScheme;
    final station = app.currentStation;

    return PlayerLayout(
      mode: PlayMode.audio,
      isLoading: isLoading,
      errorText: error,
      stage: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.6),
            radius: 1.2,
            colors: [cs.primary.withAlpha(80), AppTheme.background],
          ),
        ),
      ),
      foreground: Column(
        children: [
          const SizedBox(height: 8),
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                    color: cs.primary.withAlpha(playing ? 160 : 50),
                    blurRadius: playing ? 48 : 16,
                    spreadRadius: playing ? 6 : 0)
              ],
            ),
            child: LogoAvatar(
                logoUrl: station.logoUrl, name: station.name, size: 120),
          ),
          const SizedBox(height: 14),
          Text(station.name,
              style:
                  const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          const SizedBox(height: 2),
          Text(context.t('audio.dataSaver'),
              style: const TextStyle(color: Colors.white60, fontSize: 12)),
          const SizedBox(height: 14),
          StudioVisualizer(active: playing, height: 70, bars: 30),
        ],
      ),
    );
  }
}
