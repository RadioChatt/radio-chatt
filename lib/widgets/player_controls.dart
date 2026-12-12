import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../state/app_state.dart';
import 'common.dart';

/// Play/pause + volume + now-playing header, shared by both player pages.
class PlayerControls extends StatelessWidget {
  const PlayerControls({super.key, required this.isLoading, this.errorText});

  /// Buffering / connecting indicator on the play button.
  final bool isLoading;

  /// Localized error text to show instead of "LIVE" (stream failed).
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final station = app.currentStation;
    final playing = app.playIntent;
    final cs = Theme.of(context).colorScheme;
    final status = errorText ??
        (isLoading
            ? context.t('player.loading')
            : (playing
                ? context.t('player.live')
                : context.t('player.paused')));
    final statusColor = errorText != null
        ? cs.error
        : (playing && !isLoading ? const Color(0xFFFF4D5E) : Colors.white60);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(120),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              LogoAvatar(
                  logoUrl: station.logoUrl, name: station.name, size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(station.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 18)),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.circle, size: 8, color: statusColor),
                        const SizedBox(width: 6),
                        Flexible(
                            child: Text(status,
                                maxLines: 2,
                                style: TextStyle(
                                    color: statusColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700))),
                        if (station.genre.isNotEmpty) ...[
                          const Text('  •  ',
                              style: TextStyle(color: Colors.white38)),
                          Flexible(
                              child: Text(station.genre,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: Colors.white60, fontSize: 12))),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 60,
                height: 60,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                      shape: const CircleBorder(), padding: EdgeInsets.zero),
                  onPressed: app.togglePlay,
                  child: isLoading && playing
                      ? SizedBox(
                          width: 26,
                          height: 26,
                          child: CircularProgressIndicator(
                              strokeWidth: 3, color: cs.onPrimary))
                      : Icon(
                          playing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 34),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              IconButton(
                tooltip: context.t('player.volume'),
                onPressed: () => app.setVolume(app.volume == 0 ? 0.8 : 0),
                icon: Icon(app.volume == 0
                    ? Icons.volume_off_rounded
                    : (app.volume < 0.5
                        ? Icons.volume_down_rounded
                        : Icons.volume_up_rounded)),
              ),
              Expanded(
                child: Slider(
                  value: app.volume,
                  onChanged: app.setVolume,
                ),
              ),
              SizedBox(
                  width: 38,
                  child: Text((app.volume * 100).round().toString() + '%',
                      style: const TextStyle(
                          fontSize: 12, color: Colors.white70))),
            ],
          ),
        ],
      ),
    );
  }
}
