import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/chat_message.dart';
import '../models/listener_user.dart';
import '../state/app_state.dart';
import 'common.dart';

/// YouTube-Live-style chat overlay, pinned to the lower part of the player:
/// a semi-transparent scrolling feed (new messages slide in from the bottom)
/// and a message input bar at the very bottom edge.
///
/// Block enforcement:
///  * chat-only block -> feed and input are replaced by a subtle notice
///    (the radio keeps playing);
///  * full block is handled by the player screens (blocked screen).
class ChatOverlay extends StatefulWidget {
  const ChatOverlay({super.key, required this.height});

  final double height;

  @override
  State<ChatOverlay> createState() => _ChatOverlayState();
}

class _ChatOverlayState extends State<ChatOverlay> {
  static const int _maxVisible = 40;

  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  final List<ChatMessage> _items = []; // newest first (list is reversed)
  final TextEditingController _input = TextEditingController();
  late final AppState _app;

  @override
  void initState() {
    super.initState();
    _app = context.read<AppState>();
    _items.addAll(_visible());
    _app.addListener(_sync);
  }

  @override
  void dispose() {
    _app.removeListener(_sync);
    _input.dispose();
    super.dispose();
  }

  List<ChatMessage> _visible() {
    final live = _app.messages.where((m) => !m.isDeleted).toList();
    final tail = live.length > _maxVisible
        ? live.sublist(live.length - _maxVisible)
        : live;
    return tail.reversed.toList();
  }

  void _sync() {
    if (!mounted) return;
    final next = _visible();
    final nextIds = next.map((m) => m.id).toSet();
    final state = _listKey.currentState;

    // Removed (deleted by a moderator / scrolled out of the window).
    for (var i = _items.length - 1; i >= 0; i--) {
      if (!nextIds.contains(_items[i].id)) {
        final removed = _items.removeAt(i);
        state?.removeItem(
          i,
          (context, animation) => _animated(removed, animation),
          duration: const Duration(milliseconds: 220),
        );
      }
    }
    // New messages slide in from the bottom (index 0 of the reversed list).
    final known = _items.map((m) => m.id).toSet();
    final fresh = next.where((m) => !known.contains(m.id)).toList();
    for (final m in fresh.reversed) {
      _items.insert(0, m);
      state?.insertItem(0, duration: const Duration(milliseconds: 380));
    }
  }

  void _send() {
    final ok = _app.sendMessage(_input.text);
    if (ok) _input.clear();
  }

  Widget _animated(ChatMessage m, Animation<double> animation) {
    final curved =
        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    return SizeTransition(
      sizeFactor: curved,
      child: FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.8), end: Offset.zero)
              .animate(curved),
          child: _MessageBubble(message: m),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status =
        context.select<AppState, BlockStatus>((s) => s.me.blockStatus);
    final blocked = status != BlockStatus.none;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
      height: widget.height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x000B0E14), Color(0x990B0E14), Color(0xE60B0E14)],
          stops: [0.0, 0.45, 1.0],
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: blocked
                ? _BlockedNotice(text: context.t('chat.blocked'))
                : ShaderMask(
                    shaderCallback: (rect) => const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black],
                      stops: [0.0, 0.3],
                    ).createShader(rect),
                    blendMode: BlendMode.dstIn,
                    child: AnimatedList(
                      key: _listKey,
                      reverse: true,
                      padding: const EdgeInsets.fromLTRB(12, 24, 12, 6),
                      initialItemCount: _items.length,
                      itemBuilder: (context, index, animation) =>
                          _animated(_items[index], animation),
                    ),
                  ),
          ),
          if (!blocked)
            Padding(
              padding: EdgeInsets.fromLTRB(10, 4, 10, 8 + bottomInset),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      maxLength: 200,
                      maxLines: 1,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: context.t('chat.hint'),
                        isDense: true,
                        fillColor: const Color(0xCC141923),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(999),
                            borderSide: BorderSide.none),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(999),
                            borderSide:
                                const BorderSide(color: Colors.white24)),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(999),
                          borderSide: BorderSide(
                              color: Theme.of(context).colorScheme.primary),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: context.t('chat.send'),
                    onPressed: _send,
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _BlockedNotice extends StatelessWidget {
  const _BlockedNotice({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(140),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFFFA94D).withAlpha(140)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.comments_disabled_rounded,
                color: Color(0xFFFFA94D), size: 20),
            const SizedBox(width: 10),
            Flexible(
                child: Text(text,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 13))),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});
  final ChatMessage message;

  Color _nameColor(BuildContext context) {
    if (message.isAiReply) return Theme.of(context).colorScheme.secondary;
    return Colors
        .primaries[message.userId.hashCode.abs() % Colors.primaries.length]
        .shade200;
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        constraints: const BoxConstraints(maxWidth: 420),
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(message.isAiReply ? 150 : 115),
          borderRadius: BorderRadius.circular(14),
          border: message.isAiReply
              ? Border.all(
                  color: Theme.of(context).colorScheme.secondary.withAlpha(90))
              : null,
        ),
        child: Text.rich(
          TextSpan(
            children: [
              if (message.isAiReply) ...[
                const WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: AiBadge(compact: true)),
                const TextSpan(text: ' '),
              ],
              TextSpan(
                text: message.username,
                style: TextStyle(
                    color: _nameColor(context),
                    fontWeight: FontWeight.w800,
                    fontSize: 13),
              ),
              const TextSpan(text: '  '),
              TextSpan(
                  text: message.text,
                  style: const TextStyle(fontSize: 14, height: 1.3)),
            ],
          ),
        ),
      ),
    );
  }
}
