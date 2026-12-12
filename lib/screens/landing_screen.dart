import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/language_switcher.dart';
import '../widgets/live_listeners_badge.dart';
import '../widgets/mode_switcher.dart';
import '../widgets/studio_visualizer.dart';
import 'admin_dashboard_screen.dart';
import 'admin_login_screen.dart';

/// Landing + survey preview page. Shows the bilingual brand immediately,
/// the live listeners counter, a player preview, a chat preview, a short
/// survey and the entry points to the Video / Audio-only pages.
class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  void _enter(BuildContext context, PlayMode mode) {
    final app = context.read<AppState>();
    app.setMode(mode);
    // Entering is a user gesture: start playing right away.
    if (mode == PlayMode.video) app.useAudioOutput(false);
    app.setPlayIntent(true);
    Navigator.of(context).push(ModeSwitcher.routeFor(mode));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                Row(
                  children: [
                    const Expanded(child: LanguageSwitcher()),
                    const SizedBox(width: 8),
                    const LiveListenersBadge(large: true),
                  ],
                ),
                const SizedBox(height: 16),
                _Hero(
                    onVideo: () => _enter(context, PlayMode.video),
                    onAudio: () => _enter(context, PlayMode.audio)),
                const SizedBox(height: 16),
                _PlayerPreview(onOpen: () => _enter(context, PlayMode.audio)),
                const SizedBox(height: 16),
                _ChatPreview(onJoin: () => _enter(context, PlayMode.audio)),
                const SizedBox(height: 16),
                const _Survey(),
                const SizedBox(height: 20),
                Center(
                  child: TextButton.icon(
                    onPressed: () {
                      final app = context.read<AppState>();
                      Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => app.isAdminLoggedIn
                            ? const AdminDashboardScreen()
                            : const AdminLoginScreen(),
                      ));
                    },
                    icon: const Icon(Icons.admin_panel_settings_outlined,
                        size: 16, color: Colors.white38),
                    label: Text(context.t('landing.admin'),
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 12)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.onVideo, required this.onAudio});
  final VoidCallback onVideo;
  final VoidCallback onAudio;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            cs.primary.withAlpha(150),
            AppTheme.card,
            cs.secondary.withAlpha(90)
          ],
        ),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          const Icon(Icons.radio_rounded, size: 46),
          const SizedBox(height: 10),
          // Bilingual brand, always visible regardless of the UI language.
          const Directionality(
            textDirection: TextDirection.rtl,
            child: Text("רדיו צ'אט",
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 44, fontWeight: FontWeight.w900, height: 1.1)),
          ),
          const Directionality(
            textDirection: TextDirection.ltr,
            child: Text('Radio Chat',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                    color: Colors.white70)),
          ),
          const SizedBox(height: 12),
          Text(context.t('landing.tagline'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 15, height: 1.45)),
          const SizedBox(height: 18),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              _Feature(
                  icon: Icons.dark_mode_rounded,
                  label: context.t('landing.feat.dark')),
              _Feature(
                  icon: Icons.translate_rounded,
                  label: context.t('landing.feat.langs')),
              _Feature(
                  icon: Icons.forum_rounded,
                  label: context.t('landing.feat.chat')),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onVideo,
              icon: const Icon(Icons.videocam_rounded),
              label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(context.t('landing.enterVideo'))),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              onPressed: onAudio,
              icon: const Icon(Icons.headphones_rounded),
              label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(context.t('landing.enterAudio'))),
            ),
          ),
          const SizedBox(height: 8),
          Text(context.t('landing.audioHint'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white54, fontSize: 12)),
        ],
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
          color: Colors.black.withAlpha(90),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white12)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12))
      ]),
    );
  }
}

class _PlayerPreview extends StatelessWidget {
  const _PlayerPreview({required this.onOpen});
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final station = app.currentStation;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.graphic_eq_rounded),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(context.t('landing.previewPlayer'),
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 16))),
              StatusPill(
                  label: context.t('player.live'),
                  color: const Color(0xFFFF4D5E),
                  icon: Icons.circle),
            ],
          ),
          const SizedBox(height: 14),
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
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 17)),
                    Text(station.genre,
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 12)),
                  ],
                ),
              ),
              IconButton.filled(
                  onPressed: onOpen,
                  icon: const Icon(Icons.play_arrow_rounded),
                  tooltip: context.t('landing.listenNow')),
            ],
          ),
          const SizedBox(height: 12),
          const StudioVisualizer(active: true, height: 54, bars: 36),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in app.activeStations)
                ChoiceChip(
                  label: Text(s.name),
                  selected: s.id == station.id,
                  onSelected: (_) => app.selectStation(s.id),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChatPreview extends StatelessWidget {
  const _ChatPreview({required this.onJoin});
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final live = app.messages.where((m) => !m.isDeleted).toList();
    final recent = live.length > 4 ? live.sublist(live.length - 4) : live;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.forum_rounded),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(context.t('landing.previewChat'),
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 16))),
            ],
          ),
          const SizedBox(height: 12),
          for (final m in recent)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                  color: AppTheme.cardAlt,
                  borderRadius: BorderRadius.circular(12)),
              child: Text.rich(TextSpan(children: [
                if (m.isAiReply) ...[
                  const WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: AiBadge(compact: true)),
                  const TextSpan(text: ' '),
                ],
                TextSpan(
                    text: m.username,
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).colorScheme.secondary)),
                const TextSpan(text: '  '),
                TextSpan(text: m.text),
              ])),
            ),
          const SizedBox(height: 6),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
                onPressed: onJoin,
                icon: const Icon(Icons.chat_bubble_outline_rounded),
                label: Text(context.t('landing.joinChat'))),
          ),
        ],
      ),
    );
  }
}

class _Survey extends StatefulWidget {
  const _Survey();

  @override
  State<_Survey> createState() => _SurveyState();
}

class _SurveyState extends State<_Survey> {
  static const _styles = [
    'pop',
    'rock',
    'mizrahi',
    'arabic',
    'electronic',
    'talk'
  ];
  final TextEditingController _feedback = TextEditingController();
  String? _style;

  @override
  void dispose() {
    _feedback.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    if (app.surveySubmitted) {
      return Panel(
        child: Column(
          children: [
            const Icon(Icons.check_circle_rounded,
                color: Color(0xFF51CF66), size: 44),
            const SizedBox(height: 8),
            Text(context.t('survey.thanks'),
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
            const SizedBox(height: 4),
            Text(context.t('survey.thanksBody'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white60)),
            TextButton(
              onPressed: () {
                _feedback.clear();
                setState(() => _style = null);
                app.resetSurvey();
              },
              child: Text(context.t('survey.again')),
            ),
          ],
        ),
      );
    }
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.poll_rounded),
            const SizedBox(width: 8),
            Expanded(
                child: Text(context.t('survey.title'),
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 16))),
          ]),
          const SizedBox(height: 12),
          Text(context.t('survey.q1'),
              style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in _styles)
                ChoiceChip(
                  label: Text(context.t('survey.style.' + s)),
                  selected: _style == s,
                  onSelected: (_) => setState(() => _style = s),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(context.t('survey.q2'),
              style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          TextField(
            controller: _feedback,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(hintText: context.t('survey.hint')),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                if (_style == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(context.t('survey.pick'))));
                  return;
                }
                app.submitSurvey(style: _style!, feedback: _feedback.text);
              },
              child: Text(context.t('survey.submit')),
            ),
          ),
        ],
      ),
    );
  }
}
