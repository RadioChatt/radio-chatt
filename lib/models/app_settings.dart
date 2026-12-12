class AppSettings {
  const AppSettings({
    this.stationBrandName = "רדיו צ'אט",
    this.primaryColorValue = 0xFF6C5CE7,
    this.accentColorValue = 0xFF00D1B2,
    this.aiAutoReplyEnabled = true,
    this.isAdminOnline = false,
    this.aiEndpoint = const String.fromEnvironment('AI_ENDPOINT'),
    this.aiApiKey = const String.fromEnvironment('AI_API_KEY'),
    this.aiModel =
        const String.fromEnvironment('AI_MODEL', defaultValue: 'grok-3-mini'),
  });

  final String stationBrandName;
  final int primaryColorValue;
  final int accentColorValue;

  /// When true (and the admin is offline) the AI assistant answers listeners.
  final bool aiAutoReplyEnabled;

  /// Admin presence toggle. The AI only answers while the admin is offline.
  final bool isAdminOnline;

  /// Optional OpenAI/xAI-compatible chat-completions endpoint. Leave empty to
  /// use the built-in offline responder (no API key needed).
  final String aiEndpoint;
  final String aiApiKey;
  final String aiModel;

  AppSettings copyWith({
    String? stationBrandName,
    int? primaryColorValue,
    int? accentColorValue,
    bool? aiAutoReplyEnabled,
    bool? isAdminOnline,
    String? aiEndpoint,
    String? aiApiKey,
    String? aiModel,
  }) {
    return AppSettings(
      stationBrandName: stationBrandName ?? this.stationBrandName,
      primaryColorValue: primaryColorValue ?? this.primaryColorValue,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      aiAutoReplyEnabled: aiAutoReplyEnabled ?? this.aiAutoReplyEnabled,
      isAdminOnline: isAdminOnline ?? this.isAdminOnline,
      aiEndpoint: aiEndpoint ?? this.aiEndpoint,
      aiApiKey: aiApiKey ?? this.aiApiKey,
      aiModel: aiModel ?? this.aiModel,
    );
  }
}
