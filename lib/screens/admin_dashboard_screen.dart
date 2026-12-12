import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/admin_user.dart';
import '../models/app_settings.dart';
import '../models/chat_message.dart';
import '../models/listener_user.dart';
import '../models/station.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/language_switcher.dart';
import '../widgets/live_listeners_badge.dart';

const Color _green = Color(0xFF51CF66);
const Color _orange = Color(0xFFFFA94D);
const Color _red = Color(0xFFFF5C6C);

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final admin = app.currentAdmin;
    if (admin == null)
      return const Scaffold(body: SizedBox.shrink()); // logged out -> popping

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.t('admin.title')),
          actions: [
            const LanguageSwitcher(compact: true),
            IconButton(
              tooltip: context.t('admin.logout'),
              onPressed: () {
                app.logoutAdmin();
                Navigator.of(context).maybePop();
              },
              icon: const Icon(Icons.logout_rounded),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(
                  icon: const Icon(Icons.groups_rounded),
                  text: context.t('admin.tab.listeners')),
              Tab(
                  icon: const Icon(Icons.radio_rounded),
                  text: context.t('admin.tab.stations')),
              Tab(
                  icon: const Icon(Icons.admin_panel_settings_rounded),
                  text: context.t('admin.tab.admins')),
              Tab(
                  icon: const Icon(Icons.tune_rounded),
                  text: context.t('admin.tab.settings')),
            ],
          ),
        ),
        body: Column(
          children: [
            _KpiBar(admin: admin),
            const Expanded(
              child: TabBarView(
                children: [
                  _ListenersTab(),
                  _StationsTab(),
                  _AdminsTab(),
                  _SettingsTab()
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiBar extends StatelessWidget {
  const _KpiBar({required this.admin});
  final AdminUser admin;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final online = app.listeners.where((u) => u.isOnline).length;
    final blocked = app.listeners.where((u) => u.isBlocked).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      child: Panel(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const LiveListenersBadge(large: true),
            const SizedBox(width: 12),
            Expanded(
              child: Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  Text(
                      context.t('admin.kpi.roster',
                          args: {'n': online.toString()}),
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12)),
                  Text(
                      context.t('admin.kpi.blocked',
                          args: {'n': blocked.toString()}),
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12)),
                  StatusPill(
                    label: admin.isPrimary
                        ? context.t('admin.role.primary')
                        : context.t('admin.role.secondary'),
                    color: admin.isPrimary
                        ? Theme.of(context).colorScheme.secondary
                        : Colors.white70,
                    icon: Icons.verified_user_rounded,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _noPermission(BuildContext context) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock_outline_rounded,
              size: 40, color: Colors.white38),
          const SizedBox(height: 10),
          Text(context.t('admin.noPermission'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white60)),
        ],
      ),
    ),
  );
}

// ======================================================================
//  Tab 1 – Live listeners & moderation (+ AI / admin presence controls)
// ======================================================================

enum _MsgFilter { all, ai, listeners }

class _ListenersTab extends StatefulWidget {
  const _ListenersTab();

  @override
  State<_ListenersTab> createState() => _ListenersTabState();
}

class _ListenersTabState extends State<_ListenersTab> {
  _MsgFilter _filter = _MsgFilter.all;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final admin = app.currentAdmin!;
    if (!admin.canModerateChat) return _noPermission(context);

    final users = [...app.listeners]..sort((a, b) {
        if (a.isOnline != b.isOnline) return a.isOnline ? -1 : 1;
        return a.joinedAt.compareTo(b.joinedAt);
      });
    var msgs = app.messages.reversed.toList();
    if (_filter == _MsgFilter.ai)
      msgs = msgs.where((m) => m.isAiReply).toList();
    if (_filter == _MsgFilter.listeners)
      msgs = msgs.where((m) => !m.isAiReply).toList();
    if (msgs.length > 60) msgs = msgs.sublist(0, 60);

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
      children: [
        const _AssistantPanel(),
        const SizedBox(height: 14),
        _SectionTitle(
            icon: Icons.groups_rounded,
            text: context.t('admin.listeners.title')),
        const SizedBox(height: 6),
        Panel(
          color: const Color(0xFF10141D),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Icon(Icons.block, size: 16, color: _red),
                const SizedBox(width: 6),
                Expanded(
                    child: Text(context.t('admin.legend.full'),
                        style: const TextStyle(
                            fontSize: 12, color: Colors.white70))),
              ]),
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.comments_disabled_rounded,
                    size: 16, color: _orange),
                const SizedBox(width: 6),
                Expanded(
                    child: Text(context.t('admin.legend.chat'),
                        style: const TextStyle(
                            fontSize: 12, color: Colors.white70))),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 8),
        for (final u in users) _ListenerTile(user: u),
        const SizedBox(height: 18),
        _SectionTitle(
            icon: Icons.forum_rounded, text: context.t('admin.chatlog.title')),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
                label: Text(context.t('admin.filter.all')),
                selected: _filter == _MsgFilter.all,
                onSelected: (_) => setState(() => _filter = _MsgFilter.all)),
            ChoiceChip(
              avatar: const AiBadge(compact: true),
              label: Text(context.t('admin.filter.ai')),
              selected: _filter == _MsgFilter.ai,
              onSelected: (_) => setState(() => _filter = _MsgFilter.ai),
            ),
            ChoiceChip(
                label: Text(context.t('admin.filter.listeners')),
                selected: _filter == _MsgFilter.listeners,
                onSelected: (_) =>
                    setState(() => _filter = _MsgFilter.listeners)),
          ],
        ),
        const SizedBox(height: 8),
        if (msgs.isEmpty)
          Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                  child: Text(context.t('admin.chatlog.empty'),
                      style: const TextStyle(color: Colors.white54)))),
        for (final m in msgs) _MessageTile(message: m),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, size: 20),
      const SizedBox(width: 8),
      Expanded(
          child: Text(text,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
    ]);
  }
}

/// AI Auto-Reply toggle + Admin Online/Offline toggle.
class _AssistantPanel extends StatelessWidget {
  const _AssistantPanel();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final s = app.settings;
    final answering = app.aiIsAnswering;
    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: Column(
        children: [
          SwitchListTile(
            value: s.aiAutoReplyEnabled,
            onChanged: app.setAiAutoReplyEnabled,
            secondary: const AiBadge(),
            title: Text(context.t('admin.ai.toggle'),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(context.t('admin.ai.toggleHint')),
          ),
          const Divider(height: 1),
          SwitchListTile(
            value: s.isAdminOnline,
            onChanged: app.setAdminOnline,
            secondary: Icon(Icons.circle,
                size: 16, color: s.isAdminOnline ? _green : Colors.white38),
            title: Text(
                s.isAdminOnline
                    ? context.t('admin.presence.online')
                    : context.t('admin.presence.offline'),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(context.t('admin.presence.hint')),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusPill(
                label: answering
                    ? context.t('admin.ai.active')
                    : context.t('admin.ai.inactive'),
                color: answering ? _green : Colors.white54,
                icon: answering
                    ? Icons.smart_toy_rounded
                    : Icons.pause_circle_outline_rounded,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ListenerTile extends StatelessWidget {
  const _ListenerTile({required this.user});
  final ListenerUser user;

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final (label, color, icon) = switch (user.blockStatus) {
      BlockStatus.fullApp => (
          context.t('status.appBlocked'),
          _red,
          Icons.block
        ),
      BlockStatus.chatOnly => (
          context.t('status.chatBlocked'),
          _orange,
          Icons.comments_disabled_rounded
        ),
      BlockStatus.none => user.isOnline
          ? (context.t('status.active'), _green, Icons.check_circle_rounded)
          : (
              context.t('status.offline'),
              Colors.white54,
              Icons.circle_outlined
            ),
    };
    final isMe = user.id == AppState.meId;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Panel(
        padding: const EdgeInsets.all(12),
        borderColor: user.isBlocked ? color.withAlpha(130) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CircleAvatar(
                      backgroundColor: AppTheme.cardAlt,
                      child: Text(user.username.characters.first.toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                    ),
                    PositionedDirectional(
                      end: -1,
                      bottom: -1,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: user.isOnline ? _green : Colors.grey,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppTheme.card, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          isMe
                              ? user.username +
                                  '  (' +
                                  context.t('admin.you') +
                                  ')'
                              : user.username,
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text(
                          context.t('admin.joinedAt', args: {
                            'time': DateFormat.Hm().format(user.joinedAt)
                          }),
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 12)),
                    ],
                  ),
                ),
                StatusPill(label: label, color: color, icon: icon),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                // (1) Block from the whole app
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                      foregroundColor: _red,
                      side: const BorderSide(color: _red)),
                  onPressed: user.blockStatus == BlockStatus.fullApp
                      ? null
                      : () => app.blockUserFull(user.id),
                  icon: const Icon(Icons.block, size: 18),
                  label: Text(context.t('action.blockApp')),
                ),
                // (2) Block from chat only (can still listen)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                      foregroundColor: _orange,
                      side: const BorderSide(color: _orange)),
                  onPressed: user.blockStatus == BlockStatus.chatOnly
                      ? null
                      : () => app.blockUserChatOnly(user.id),
                  icon: const Icon(Icons.comments_disabled_rounded, size: 18),
                  label: Text(context.t('action.blockChat')),
                ),
                // (3) Unblock – lifts either block type
                if (user.isBlocked)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                        backgroundColor: _green, foregroundColor: Colors.black),
                    onPressed: () => app.unblockUser(user.id),
                    icon: const Icon(Icons.lock_open_rounded, size: 18),
                    label: Text(user.blockStatus == BlockStatus.fullApp
                        ? context.t('action.unblockApp')
                        : context.t('action.unblockChat')),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageTile extends StatelessWidget {
  const _MessageTile({required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final deleted = message.isDeleted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Panel(
        padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
        borderColor: message.isAiReply
            ? Theme.of(context).colorScheme.secondary.withAlpha(90)
            : null,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (message.isAiReply) ...[
                        const AiBadge(),
                        const SizedBox(width: 6)
                      ],
                      Flexible(
                          child: Text(message.username,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 13))),
                      const SizedBox(width: 8),
                      Text(DateFormat.Hm().format(message.timestamp),
                          style: const TextStyle(
                              color: Colors.white38, fontSize: 11)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message.text,
                    style: TextStyle(
                      color: deleted ? Colors.white38 : Colors.white,
                      decoration: deleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ],
              ),
            ),
            if (deleted)
              StatusPill(
                  label: context.t('admin.msg.deleted'), color: Colors.white54)
            else
              IconButton(
                tooltip: context.t('admin.msg.delete'),
                onPressed: () => app.deleteMessage(message.id),
                icon: const Icon(Icons.delete_outline_rounded, color: _red),
              ),
          ],
        ),
      ),
    );
  }
}

// ======================================================================
//  Tab 2 – Stations CRUD (audio URL + optional video URL + logo)
// ======================================================================

class _StationsTab extends StatelessWidget {
  const _StationsTab();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    if (!app.currentAdmin!.canManageStations) return _noPermission(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
      children: [
        Row(
          children: [
            Expanded(
                child: _SectionTitle(
                    icon: Icons.radio_rounded,
                    text: context.t('admin.stations.title'))),
            FilledButton.icon(
              onPressed: () => _editStation(context, null),
              icon: const Icon(Icons.add_rounded),
              label: Text(context.t('admin.stations.add')),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final s in app.stations)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Panel(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LogoAvatar(logoUrl: s.logoUrl, name: s.name, size: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Flexible(
                              child: Text(s.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16))),
                          const SizedBox(width: 8),
                          if (!s.isActive)
                            StatusPill(
                                label: context.t('admin.stations.inactive'),
                                color: Colors.white54),
                        ]),
                        if (s.genre.isNotEmpty)
                          Text(s.genre,
                              style: const TextStyle(
                                  color: Colors.white60, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(
                            context.t('admin.stations.audioUrl') +
                                ': ' +
                                s.streamUrl,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 11)),
                        Text(
                          context.t('admin.stations.videoUrl') +
                              ': ' +
                              (s.hasVideo
                                  ? s.videoStreamUrl!
                                  : context.t('admin.stations.noVideo')),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                      tooltip: context.t('common.edit'),
                      onPressed: () => _editStation(context, s),
                      icon: const Icon(Icons.edit_outlined)),
                  IconButton(
                      tooltip: context.t('common.delete'),
                      onPressed: () => _removeStation(context, s),
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: _red)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _removeStation(BuildContext context, Station s) async {
    final app = context.read<AppState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.t('admin.stations.removeTitle')),
        content:
            Text(ctx.t('admin.stations.removeBody', args: {'name': s.name})),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(ctx.t('common.cancel'))),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _red),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(ctx.t('common.delete'))),
        ],
      ),
    );
    if (ok != true) return;
    if (!app.removeStation(s.id) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(app.t('admin.stations.lastOne'))));
    }
  }

  Future<void> _editStation(BuildContext context, Station? existing) async {
    final app = context.read<AppState>();
    final result = await showDialog<Station>(
      context: context,
      builder: (ctx) =>
          _StationDialog(existing: existing, newId: app.newId('st_')),
    );
    if (result == null) return;
    if (existing == null) {
      app.addStation(result);
    } else {
      app.updateStation(result);
    }
  }
}

class _StationDialog extends StatefulWidget {
  const _StationDialog({required this.existing, required this.newId});
  final Station? existing;
  final String newId;

  @override
  State<_StationDialog> createState() => _StationDialogState();
}

class _StationDialogState extends State<_StationDialog> {
  late final TextEditingController _name =
      TextEditingController(text: widget.existing?.name ?? '');
  late final TextEditingController _audio =
      TextEditingController(text: widget.existing?.streamUrl ?? '');
  late final TextEditingController _video =
      TextEditingController(text: widget.existing?.videoStreamUrl ?? '');
  late final TextEditingController _logo =
      TextEditingController(text: widget.existing?.logoUrl ?? '');
  late final TextEditingController _genre =
      TextEditingController(text: widget.existing?.genre ?? '');
  late bool _active = widget.existing?.isActive ?? true;
  bool _submitted = false;

  @override
  void dispose() {
    for (final c in [_name, _audio, _video, _logo, _genre]) {
      c.dispose();
    }
    super.dispose();
  }

  bool _validUrl(String v) {
    final u = Uri.tryParse(v.trim());
    return u != null &&
        (u.scheme == 'http' || u.scheme == 'https') &&
        u.host.isNotEmpty;
  }

  void _save() {
    setState(() => _submitted = true);
    final nameOk = _name.text.trim().isNotEmpty;
    final audioOk = _validUrl(_audio.text);
    final videoOk = _video.text.trim().isEmpty || _validUrl(_video.text);
    final logoOk = _logo.text.trim().isEmpty || _validUrl(_logo.text);
    if (!nameOk || !audioOk || !videoOk || !logoOk) return;
    final base =
        widget.existing ?? Station(id: widget.newId, name: '', streamUrl: '');
    Navigator.pop(
      context,
      base.copyWith(
        name: _name.text.trim(),
        streamUrl: _audio.text.trim(),
        videoStreamUrl: _video.text.trim().isEmpty ? null : _video.text.trim(),
        clearVideoStreamUrl: _video.text.trim().isEmpty,
        logoUrl: _logo.text.trim(),
        genre: _genre.text.trim(),
        isActive: _active,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final urlError = context.t('admin.stations.urlError');
    return AlertDialog(
      title: Text(widget.existing == null
          ? context.t('admin.stations.add')
          : context.t('admin.stations.edit')),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: _name,
                  decoration: InputDecoration(
                      labelText: context.t('admin.stations.name'),
                      errorText: _submitted && _name.text.trim().isEmpty
                          ? context.t('common.required')
                          : null)),
              const SizedBox(height: 10),
              TextField(
                controller: _audio,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                    labelText: context.t('admin.stations.audioUrl'),
                    hintText: 'https://…/stream.mp3',
                    errorText: _submitted && !_validUrl(_audio.text)
                        ? urlError
                        : null),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _video,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: context.t('admin.stations.videoUrl') +
                      ' (' +
                      context.t('common.optional') +
                      ')',
                  hintText: 'https://…/live.m3u8',
                  helperText: context.t('admin.stations.videoHint'),
                  helperMaxLines: 2,
                  errorText: _submitted &&
                          _video.text.trim().isNotEmpty &&
                          !_validUrl(_video.text)
                      ? urlError
                      : null,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _logo,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                    labelText: context.t('admin.stations.logoUrl'),
                    errorText: _submitted &&
                            _logo.text.trim().isNotEmpty &&
                            !_validUrl(_logo.text)
                        ? urlError
                        : null),
              ),
              const SizedBox(height: 10),
              TextField(
                  controller: _genre,
                  decoration: InputDecoration(
                      labelText: context.t('admin.stations.genre'))),
              SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _active,
                  onChanged: (v) => setState(() => _active = v),
                  title: Text(context.t('admin.stations.active'))),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.t('common.cancel'))),
        FilledButton(onPressed: _save, child: Text(context.t('common.save'))),
      ],
    );
  }
}

// ======================================================================
//  Tab 3 – Admins (primary manages secondary admins)
// ======================================================================

class _AdminsTab extends StatelessWidget {
  const _AdminsTab();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    if (!app.currentAdmin!.isPrimary) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(context.t('admin.admins.primaryOnly'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white60)),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
      children: [
        Row(
          children: [
            Expanded(
                child: _SectionTitle(
                    icon: Icons.admin_panel_settings_rounded,
                    text: context.t('admin.admins.title'))),
            FilledButton.icon(
                onPressed: () => _addAdmin(context),
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: Text(context.t('admin.admins.add'))),
          ],
        ),
        const SizedBox(height: 10),
        for (final a in app.admins)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Panel(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                          backgroundColor: AppTheme.cardAlt,
                          child: Icon(Icons.person_rounded)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(a.username,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800)),
                            Text(a.email,
                                style: const TextStyle(
                                    color: Colors.white54, fontSize: 12)),
                          ],
                        ),
                      ),
                      StatusPill(
                        label: a.isPrimary
                            ? context.t('admin.role.primary')
                            : context.t('admin.role.secondary'),
                        color: a.isPrimary
                            ? Theme.of(context).colorScheme.secondary
                            : Colors.white70,
                      ),
                      if (!a.isPrimary)
                        IconButton(
                          tooltip: context.t('admin.admins.remove'),
                          onPressed: () => app.removeSecondaryAdmin(a.id),
                          icon: const Icon(Icons.person_remove_alt_1_rounded,
                              color: _red),
                        ),
                    ],
                  ),
                  if (!a.isPrimary) ...[
                    const Divider(),
                    Text(context.t('admin.admins.permissions'),
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 12)),
                    SwitchListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        value: a.canManageStations,
                        onChanged: (v) =>
                            app.updateAdminPermissions(a.id, stations: v),
                        title: Text(context.t('admin.perm.stations'))),
                    SwitchListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        value: a.canModerateChat,
                        onChanged: (v) =>
                            app.updateAdminPermissions(a.id, chat: v),
                        title: Text(context.t('admin.perm.chat'))),
                    SwitchListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        value: a.canManageSettings,
                        onChanged: (v) =>
                            app.updateAdminPermissions(a.id, settings: v),
                        title: Text(context.t('admin.perm.settings'))),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _addAdmin(BuildContext context) async {
    final app = context.read<AppState>();
    final user = TextEditingController();
    final email = TextEditingController();
    final pass = TextEditingController();
    String? error;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(ctx.t('admin.admins.add')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: user,
                  decoration: InputDecoration(
                      labelText: ctx.t('admin.login.username'))),
              const SizedBox(height: 10),
              TextField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration:
                      InputDecoration(labelText: ctx.t('admin.admins.email'))),
              const SizedBox(height: 10),
              TextField(
                  controller: pass,
                  obscureText: true,
                  decoration: InputDecoration(
                      labelText: ctx.t('admin.login.password'),
                      errorText: error)),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(ctx.t('common.cancel'))),
            FilledButton(
              onPressed: () {
                final ok = app.addSecondaryAdmin(
                    username: user.text,
                    email: email.text,
                    password: pass.text);
                if (ok) {
                  Navigator.pop(ctx);
                } else {
                  setState(() => error = ctx.t('admin.admins.addError'));
                }
              },
              child: Text(ctx.t('common.save')),
            ),
          ],
        ),
      ),
    );
    user.dispose();
    email.dispose();
    pass.dispose();
  }
}

// ======================================================================
//  Tab 4 – Settings (brand name, theme colors, AI endpoint)
// ======================================================================

const List<int> _palette = [
  0xFF6C5CE7,
  0xFF00D1B2,
  0xFFFF6B6B,
  0xFFFFA94D,
  0xFF4DABF7,
  0xFFF06595,
  0xFF69DB7C,
  0xFFFFD43B
];

class _SettingsTab extends StatefulWidget {
  const _SettingsTab();

  @override
  State<_SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<_SettingsTab> {
  late final TextEditingController _brand;
  late final TextEditingController _endpoint;
  late final TextEditingController _model;
  late final TextEditingController _key;
  late int _primary;
  late int _accent;

  @override
  void initState() {
    super.initState();
    final s = context.read<AppState>().settings;
    _brand = TextEditingController(text: s.stationBrandName);
    _endpoint = TextEditingController(text: s.aiEndpoint);
    _model = TextEditingController(text: s.aiModel);
    _key = TextEditingController(text: s.aiApiKey);
    _primary = s.primaryColorValue;
    _accent = s.accentColorValue;
  }

  @override
  void dispose() {
    for (final c in [_brand, _endpoint, _model, _key]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save(AppState app) {
    final AppSettings next = app.settings.copyWith(
      stationBrandName: _brand.text.trim().isEmpty
          ? app.settings.stationBrandName
          : _brand.text.trim(),
      primaryColorValue: _primary,
      accentColorValue: _accent,
      aiEndpoint: _endpoint.text.trim(),
      aiModel: _model.text.trim(),
      aiApiKey: _key.text.trim(),
    );
    app.updateSettings(next);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(app.t('admin.settings.saved'))));
  }

  Widget _swatches(int selected, ValueChanged<int> onPick) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final c in _palette)
          GestureDetector(
            onTap: () => setState(() => onPick(c)),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Color(c),
                shape: BoxShape.circle,
                border: Border.all(
                    color: selected == c ? Colors.white : Colors.transparent,
                    width: 3),
              ),
              child: selected == c
                  ? Icon(Icons.check,
                      size: 20, color: AppTheme.onColor(Color(c)))
                  : null,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    if (!app.currentAdmin!.canManageSettings) return _noPermission(context);
    final p = Color(_primary);
    final a = Color(_accent);
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
      children: [
        _SectionTitle(
            icon: Icons.tune_rounded, text: context.t('admin.settings.title')),
        const SizedBox(height: 10),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                  controller: _brand,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                      labelText: context.t('admin.settings.brand'))),
              const SizedBox(height: 16),
              Text(context.t('admin.settings.primary'),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              _swatches(_primary, (c) => _primary = c),
              const SizedBox(height: 16),
              Text(context.t('admin.settings.accent'),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              _swatches(_accent, (c) => _accent = c),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(context.t('admin.settings.preview'),
            style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
                colors: [p.withAlpha(200), AppTheme.card, a.withAlpha(130)]),
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            children: [
              Text(
                  _brand.text.isEmpty
                      ? app.settings.stationBrandName
                      : _brand.text,
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: p,
                          foregroundColor: AppTheme.onColor(p)),
                      onPressed: () {},
                      child: Text(context.t('admin.settings.previewPrimary'))),
                  const SizedBox(width: 10),
                  FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: a,
                          foregroundColor: AppTheme.onColor(a)),
                      onPressed: () {},
                      child: Text(context.t('admin.settings.previewAccent'))),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                    color: Colors.black.withAlpha(120),
                    borderRadius: BorderRadius.circular(14)),
                child: Text.rich(TextSpan(children: [
                  TextSpan(
                      text: 'Sarah_K  ',
                      style: TextStyle(color: a, fontWeight: FontWeight.w800)),
                  TextSpan(text: context.t('admin.settings.previewMsg')),
                ])),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionTitle(
            icon: Icons.smart_toy_rounded,
            text: context.t('admin.settings.aiTitle')),
        const SizedBox(height: 8),
        Panel(
          child: Column(
            children: [
              Text(context.t('admin.settings.aiHint'),
                  style: const TextStyle(
                      color: Colors.white60, fontSize: 12, height: 1.4)),
              const SizedBox(height: 10),
              TextField(
                  controller: _endpoint,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                      labelText: context.t('admin.settings.aiEndpoint'),
                      hintText: 'https://api.x.ai/v1/chat/completions')),
              const SizedBox(height: 10),
              TextField(
                  controller: _model,
                  decoration: InputDecoration(
                      labelText: context.t('admin.settings.aiModel'))),
              const SizedBox(height: 10),
              TextField(
                  controller: _key,
                  obscureText: true,
                  decoration: InputDecoration(
                      labelText: context.t('admin.settings.aiKey'))),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => _save(app),
          icon: const Icon(Icons.save_rounded),
          label: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(context.t('admin.settings.save'))),
        ),
      ],
    );
  }
}
