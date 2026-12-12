import 'dart:async';
import 'dart:math';

import '../models/chat_message.dart';
import '../models/listener_user.dart';

/// A listener joined (or left) – used to keep the admin "live listeners" list.
class PresenceEvent {
  const PresenceEvent(this.user, {required this.joined});
  final ListenerUser user;
  final bool joined;
}

/// ============================================================
///  BACKEND ADAPTER POINT
/// ============================================================
/// Everything real-time (chat, presence / live listener count, moderation
/// broadcasts) goes through this interface. [SimulatedBackend] below works
/// out-of-the-box with fake data. To go live, implement this interface with:
///
///  * WebSocket  – connect with web_socket_channel, map JSON frames
///                 {type: "count"|"message"|"delete"|"join"|"leave"} to the streams.
///  * Firebase   – Realtime Database / Firestore listeners for /messages and
///                 /presence, a Cloud Function that maintains the counter.
///  * Supabase   – Realtime channel (broadcast + presence) on "radio-chat".
///
/// then pass it to AppState(backend: MyBackend()) in main.dart.
/// See README.md ("Plugging in a real backend").
abstract class RealtimeBackend {
  /// Number of currently connected listeners (updates as users join/leave).
  Stream<int> get listenerCount;

  /// Chat messages written by OTHER users (and AI/admin replies).
  Stream<ChatMessage> get incomingMessages;

  /// Ids of messages deleted by a moderator.
  Stream<String> get deletedMessageIds;

  /// Join / leave events for the admin roster.
  Stream<PresenceEvent> get presence;

  Future<void> start();
  Future<void> sendMessage(ChatMessage message);
  Future<void> deleteMessage(String messageId);

  /// Persist/broadcast a moderation decision so every client enforces it.
  Future<void> setBlockStatus(String userId, BlockStatus status);

  Future<void> dispose();
}

/// Local, in-memory simulation: random-walk listener counter, fake listeners
/// joining/leaving and occasional chatter in Hebrew/Arabic/English.
class SimulatedBackend implements RealtimeBackend {
  SimulatedBackend({Random? random}) : _random = random ?? Random();

  final Random _random;
  final _count = StreamController<int>.broadcast();
  final _messages = StreamController<ChatMessage>.broadcast();
  final _deleted = StreamController<String>.broadcast();
  final _presence = StreamController<PresenceEvent>.broadcast();
  final List<Timer> _timers = [];
  final List<ListenerUser> _roster = [];
  int _current = 128;
  int _seq = 0;

  static const _names = [
    'דני_הנהג',
    'נועה🎧',
    'Omar_92',
    'ليلى',
    'Sarah_K',
    'יוסי רוק',
    'Karim',
    'מאיה',
  ];

  static const _lines = [
    'איזה שיר מעולה! 🔥',
    'שלום מחיפה! 👋',
    'مرحباً من الناصرة 🌙',
    'هذه الأغنية رائعة',
    'Loving this station 🎶',
    'Hello from Tel Aviv!',
    'אפשר להשמיע משהו ישן?',
    'الصوت واضح جداً',
    'Turn it up!',
    'בוקר טוב לכולם ☀️',
    'מי עוד מקשיב בנסיעה?',
    'Great vibes tonight',
  ];

  @override
  Stream<int> get listenerCount => _count.stream;
  @override
  Stream<ChatMessage> get incomingMessages => _messages.stream;
  @override
  Stream<String> get deletedMessageIds => _deleted.stream;
  @override
  Stream<PresenceEvent> get presence => _presence.stream;

  @override
  Future<void> start() async {
    final now = DateTime.now();
    for (var i = 0; i < _names.length; i++) {
      _roster.add(ListenerUser(
        id: 'sim_$i',
        username: _names[i],
        joinedAt: now.subtract(Duration(minutes: 3 + i * 7)),
        isOnline: i != 5,
      ));
    }
    // Emit the initial roster + counter after listeners had a chance to attach.
    scheduleMicrotask(() {
      for (final u in _roster) {
        _presence.add(PresenceEvent(u, joined: u.isOnline));
      }
      _count.add(_current);
    });

    // Presence simulation hook: replace by your real presence channel.
    _timers.add(Timer.periodic(const Duration(seconds: 4), (_) {
      _current = (_current + _random.nextInt(9) - 4).clamp(40, 900);
      _count.add(_current);
    }));
    _timers.add(Timer.periodic(const Duration(seconds: 17), (_) {
      final i = _random.nextInt(_roster.length);
      final u = _roster[i];
      final nowOnline = !u.isOnline;
      _roster[i] = u.copyWith(isOnline: nowOnline);
      _presence.add(PresenceEvent(_roster[i], joined: nowOnline));
    }));
    _timers.add(Timer.periodic(const Duration(seconds: 7), (_) {
      final online = _roster.where((u) => u.isOnline).toList();
      if (online.isEmpty) return;
      final u = online[_random.nextInt(online.length)];
      _seq++;
      _messages.add(ChatMessage(
        id: 'sim_msg_' + _seq.toString(),
        userId: u.id,
        username: u.username,
        text: _lines[_random.nextInt(_lines.length)],
        timestamp: DateTime.now(),
      ));
    }));
  }

  // Own messages are added locally by AppState; a real backend would
  // broadcast them to every other client here.
  @override
  Future<void> sendMessage(ChatMessage message) async {}

  @override
  Future<void> deleteMessage(String messageId) async {}

  @override
  Future<void> setBlockStatus(String userId, BlockStatus status) async {}

  @override
  Future<void> dispose() async {
    for (final t in _timers) {
      t.cancel();
    }
    await _count.close();
    await _messages.close();
    await _deleted.close();
    await _presence.close();
  }
}
