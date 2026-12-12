import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../screens/audio_player_screen.dart';
import '../screens/video_player_screen.dart';
import '../state/app_state.dart';

/// Segmented toggle that switches between the Video page and the
/// Audio-only (data saving) page without stopping the user's play intent.
class ModeSwitcher extends StatelessWidget {
  const ModeSwitcher({super.key, required this.current});

  final PlayMode current;

  static Route<void> routeFor(PlayMode mode) {
    return PageRouteBuilder<void>(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (_, __, ___) => mode == PlayMode.video
          ? const VideoPlayerScreen()
          : const AudioPlayerScreen(),
      transitionsBuilder: (_, anim, __, child) =>
          FadeTransition(opacity: anim, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final video = context.t('mode.video');
    final audio = context.t('mode.audio');
    return SegmentedButton<PlayMode>(
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        visualDensity: VisualDensity.compact,
        backgroundColor: Colors.black.withAlpha(110),
        selectedBackgroundColor: Theme.of(context).colorScheme.primary,
        selectedForegroundColor: Theme.of(context).colorScheme.onPrimary,
        foregroundColor: Colors.white,
      ),
      segments: [
        ButtonSegment(
            value: PlayMode.video,
            icon: const Icon(Icons.videocam_rounded, size: 18),
            label: Text(video)),
        ButtonSegment(
            value: PlayMode.audio,
            icon: const Icon(Icons.headphones_rounded, size: 18),
            label: Text(audio)),
      ],
      selected: {current},
      onSelectionChanged: (set) {
        final target = set.first;
        if (target == current) return;
        final app = context.read<AppState>();
        app.setMode(target);
        Navigator.of(context).pushReplacement(routeFor(target));
      },
    );
  }
}
