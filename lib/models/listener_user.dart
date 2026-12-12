/// Moderation state of a listener.
/// - [none]: normal listener.
/// - [chatOnly]: can still listen to the radio, but cannot see or send chat.
/// - [fullApp]: blocked from the whole app (no entry, no stream).
enum BlockStatus { none, chatOnly, fullApp }

class ListenerUser {
  const ListenerUser({
    required this.id,
    required this.username,
    required this.joinedAt,
    this.isOnline = true,
    this.blockStatus = BlockStatus.none,
  });

  final String id;
  final String username;
  final DateTime joinedAt;
  final bool isOnline;
  final BlockStatus blockStatus;

  bool get isBlocked => blockStatus != BlockStatus.none;

  ListenerUser copyWith({bool? isOnline, BlockStatus? blockStatus}) {
    return ListenerUser(
      id: id,
      username: username,
      joinedAt: joinedAt,
      isOnline: isOnline ?? this.isOnline,
      blockStatus: blockStatus ?? this.blockStatus,
    );
  }
}
