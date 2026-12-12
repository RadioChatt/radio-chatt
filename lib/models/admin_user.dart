enum AdminRole { primary, secondary }

class AdminUser {
  const AdminUser({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
    this.canManageStations = true,
    this.canModerateChat = true,
    this.canManageSettings = true,
  });

  final String id;
  final String username;
  final String email;
  final AdminRole role;
  final bool canManageStations;
  final bool canModerateChat;
  final bool canManageSettings;

  bool get isPrimary => role == AdminRole.primary;

  AdminUser copyWith({
    bool? canManageStations,
    bool? canModerateChat,
    bool? canManageSettings,
  }) {
    return AdminUser(
      id: id,
      username: username,
      email: email,
      role: role,
      canManageStations: canManageStations ?? this.canManageStations,
      canModerateChat: canModerateChat ?? this.canModerateChat,
      canManageSettings: canManageSettings ?? this.canManageSettings,
    );
  }
}
