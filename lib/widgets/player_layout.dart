import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'chat_overlay.dart';
import 'language_switcher.dart';
import 'live_listeners_badge.dart';
import 'mode_switcher.dart';
import 'station_switcher.dart';
import 'player_controls.dart';

/// Layout shared by the Video and Audio-only pages:
///   background [stage] (video / artwork) -> top bar -> station switcher ->
///   player controls -> YouTube-style chat overlay pinned to the bottom.
class PlayerLayout extends StatelessWidget {
  const PlayerLayout({
    super.key,
    required this.mode,
    required this.stage,
    required this.isLoading,
    this.errorText,
    this.foreground,
  });

  final PlayMode mode;
  final Widget stage;
  final bool isLoading;
  final String? errorText;

  /// Optional extra content between the station strip and the controls.
  final Widget? foreground;

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) app.stopPlayback();
      },
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, c) {
            final chatHeight = math.min(c.maxHeight * 0.44, 380.0);
            return Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(child: stage),
                // top scrim so the top bar stays readable over video
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: 170,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppTheme.background.withAlpha(200),
                            AppTheme.background.withAlpha(0)
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      _TopBar(mode: mode),
                      Expanded(
                        child: SingleChildScrollView(
                          padding:
                              EdgeInsets.fromLTRB(14, 6, 14, chatHeight + 8),
                          child: Column(
                            children: [
                              const StationSwitcher(),
                              const SizedBox(height: 10),
                              if (foreground != null) ...[
                                foreground!,
                                const SizedBox(height: 10)
                              ],
                              PlayerControls(
                                  isLoading: isLoading, errorText: errorText),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: ChatOverlay(height: chatHeight),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.mode});
  final PlayMode mode;

  @override
  Widget build(BuildContext context) {
    final brand =
        context.select<AppState, String>((s) => s.settings.stationBrandName);
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 10, 0),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: context.t('common.back'),
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const BackButtonIcon(),
              ),
              Expanded(
                child: Text(brand,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 17)),
              ),
              const LiveListenersBadge(),
              const SizedBox(width: 8),
              const LanguageSwitcher(compact: true),
            ],
          ),
          const SizedBox(height: 6),
          ModeSwitcher(current: mode),
        ],
      ),
    );
  }
}
