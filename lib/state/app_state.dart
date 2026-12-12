import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/admin_user.dart';
import '../models/app_settings.dart';
import '../models/chat_message.dart';
import '../models/listener_user.dart';
import '../models/station.dart';
import '../services/ai_chat_service.dart';
import '../services/radio_audio_controller.dart';
import '../services/realtime_backend.dart';

/// Which of the two player pages is active.
enum PlayMode { video, audio }

/// Central app state: language, radio player, live presence, chat,
/// moderation, admin auth, stations, settings, AI auto-reply and survey.
class AppState extends ChangeNotifier {
  AppState({
    RealtimeBackend? backend,
    AiChatService? aiService,
    RadioAudioController? audioController,
  })  : backend = backend ?? SimulatedBackend(),
        ai = aiService ?? AiChatService(),
        audio = audioController ?? RadioAudioController() {
    _seed();
  }

  final RealtimeBackend backend;
  final AiChatService ai;
  final RadioAudioController audio;

  static const String meId = 'me';
  static const String aiUserId = 'ai-assistant';

  final Random _random = Random();
  final List<StreamSubscription<dynamic>> _subs = [];
  bool _disposed = false;
  int _idSeq = 0;

  // ---------------------------------------------------------------- language
  String _localeCode = 'he';
  String get localeCode => _localeCode;
  Locale get locale => Locale(_localeCode);
  bool get isRtl => _localeCode == 'he' || _localeCode == 'ar';
  TextDirection get textDirection =>
      isRtl ? TextDirection.rtl : TextDirection.ltr;

  String t(String key, {Map<String, String>? args}) =>
      AppStrings.get(_localeCode, key, args: args);

  void setLocale(String code) {
    if (!AppStrings.supported.contains(code) || code == _localeCode) return;
    _localeCode = code;
    notifyListeners();
  }

  // ---------------------------------------------------------------- settings
  AppSettings _settings = const AppSettings();
  AppSettings get settings => _settings;

  void updateSettings(AppSettings s) {
    _settings = s;
    notifyListeners();
  }

  void setAiAutoReplyEnabled(bool value) =>
      updateSettings(_settings.copyWith(aiAutoReplyEnabled: value));
  void setAdminOnline(bool value) =>
      updateSettings(_settings.copyWith(isAdminOnline: value));

  /// True while the AI assistant is answering listeners.
  bool get aiIsAnswering =>
      _settings.aiAutoReplyEnabled && !_settings.isAdminOnline;

  // ---------------------------------------------------------------- stations
  final List<Station> _stations = [];
  String _currentStationId = 'st_demo';

  List<Station> get stations => List.unmodifiable(_stations);
  List<Station> get activeStations =>
      _stations.where((s) => s.isActive).toList();
  Station get currentStation => _stations.firstWhere(
        (s) => s.id == _currentStationId,
        orElse: () => _stations.first,
      );

  void selectStation(String id) {
    if (id == _currentStationId || !_stations.any((s) => s.id == id)) return;
    _currentStationId = id;
    if (_audioDriven && _playIntent && !fullyBlocked)
      audio.load(currentStation);
    notifyListeners();
  }

  void addStation(Station s) {
    _stations.add(s);
    notifyListeners();
  }

  void updateStation(Station s) {
    final i = _stations.indexWhere((x) => x.id == s.id);
    if (i < 0) return;
    _stations[i] = s;
    if (s.id == _currentStationId &&
        _audioDriven &&
        _playIntent &&
        !fullyBlocked) {
      audio.load(s);
    }
    notifyListeners();
  }

  /// Returns false when it is the last station (at least one must remain).
  bool removeStation(String id) {
    if (_stations.length <= 1) return false;
    _stations.removeWhere((s) => s.id == id);
    if (_currentStationId == id) {
      _currentStationId = _stations.first.id;
      if (_audioDriven && _playIntent) audio.load(currentStation);
    }
    notifyListeners();
    return true;
  }

  String newId(String prefix) {
    _idSeq++;
    return prefix +
        DateTime.now().microsecondsSinceEpoch.toString() +
        '_' +
        _idSeq.toString();
  }

  // ------------------------------------------------------------------ player
  PlayMode _mode = PlayMode.audio;
  PlayMode get mode => _mode;
  void setMode(PlayMode m) {
    _mode = m;
    notifyListeners();
  }

  bool _playIntent = false;
  bool _audioDriven = true;
  double _volume = 0.8;

  /// The user's play/pause intent (shared by the audio and video pages).
  bool get playIntent => _playIntent;
  double get volume => _volume;
  RadioStatus get audioStatus => audio.status;

  /// The audio page always uses just_audio; the video page uses it only as a
  /// fallback when the station has no video stream (or it failed).
  void useAudioOutput(bool value) {
    if (_audioDriven == value) return;
    _audioDriven = value;
    if (!value) {
      audio.pause();
    } else if (_playIntent && !fullyBlocked) {
      audio.load(currentStation);
    }
    notifyListeners();
  }

  void setPlayIntent(bool value) {
    if (fullyBlocked) value = false;
    _playIntent = value;
    if (_audioDriven) {
      if (value) {
        audio.load(currentStation);
      } else {
        audio.pause();
      }
    }
    notifyListeners();
  }

  void togglePlay() => setPlayIntent(!_playIntent);

  void stopPlayback() {
    _playIntent = false;
    audio.stop();
    notifyListeners();
  }

  void setVolume(double v) {
    _volume = v.clamp(0.0, 1.0).toDouble();
    audio.setVolume(_volume);
    notifyListeners();
  }

  // ---------------------------------------------------------------- presence
  int _listenerCount = 0;
  int get listenerCount => _listenerCount;

  final List<ListenerUser> _listeners = [];
  List<ListenerUser> get listeners => List.unmodifiable(_listeners);

  ListenerUser get me => _listeners.firstWhere((u) => u.id == meId);
  bool get fullyBlocked => me.blockStatus == BlockStatus.fullApp;
  bool get chatBlocked => me.blockStatus != BlockStatus.none;

  void _onPresence(PresenceEvent e) {
    final i = _listeners.indexWhere((u) => u.id == e.user.id);
    final keepBlock = i >= 0 ? _listeners[i].blockStatus : BlockStatus.none;
    final user = e.user.copyWith(isOnline: e.joined, blockStatus: keepBlock);
    if (i >= 0) {
      _listeners[i] = user;
    } else {
      _listeners.add(user);
    }
    notifyListeners();
  }

  // -------------------------------------------------------------- moderation
  void blockUserFull(String userId) => _setBlock(userId, BlockStatus.fullApp);
  void blockUserChatOnly(String userId) =>
      _setBlock(userId, BlockStatus.chatOnly);
  void unblockUser(String userId) => _setBlock(userId, BlockStatus.none);

  void _setBlock(String userId, BlockStatus status) {
    final i = _listeners.indexWhere((u) => u.id == userId);
    if (i < 0) return;
    _listeners[i] = _listeners[i].copyWith(blockStatus: status);
    backend.setBlockStatus(userId, status);
    if (userId == meId && status == BlockStatus.fullApp) {
      // Full block: kill the stream immediately.
      _playIntent = false;
      audio.stop();
    }
    notifyListeners();
  }

  // -------------------------------------------------------------------- chat
  final List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => List.unmodifiable(_messages);

  void _addMessage(ChatMessage m) {
    if (_messages.any((x) => x.id == m.id)) return;
    _messages.add(m);
    if (_messages.length > 300) _messages.removeAt(0);
    notifyListeners();
  }

  void _onIncoming(ChatMessage m) {
    final i = _listeners.indexWhere((u) => u.id == m.userId);
    if (i >= 0 && _listeners[i].isBlocked && !m.isAiReply) return;
    _addMessage(m);
  }

  void _applyDelete(String id) {
    final i = _messages.indexWhere((m) => m.id == id);
    if (i < 0) return;
    _messages[i] = _messages[i].copyWith(isDeleted: true);
    notifyListeners();
  }

  void deleteMessage(String id) {
    _applyDelete(id);
    backend.deleteMessage(id);
  }

  /// Returns false when the message was rejected (empty or blocked).
  bool sendMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty || chatBlocked) return false;
    final msg = ChatMessage(
      id: newId('m_'),
      userId: meId,
      username: me.username,
      text: trimmed,
      timestamp: DateTime.now(),
    );
    _addMessage(msg);
    backend.sendMessage(msg);
    _maybeAiReply(msg);
    return true;
  }

  /// AI auto-reply: only when the admin is offline AND the toggle is on.
  /// In production run this on your server / cloud function so that every
  /// listener's message is answered once (see README).
  Future<void> _maybeAiReply(ChatMessage userMessage) async {
    if (!aiIsAnswering) return;
    await Future<void>.delayed(
        Duration(milliseconds: 1200 + _random.nextInt(1300)));
    if (_disposed || !aiIsAnswering) return; // admin came online meanwhile
    final lang = AiChatService.detectLanguage(userMessage.text);
    String text;
    try {
      text = await ai.generateReply(
        message: userMessage.text,
        station: currentStation,
        brandName: _settings.stationBrandName,
        config: AiConfig.fromSettings(_settings),
      );
    } catch (_) {
      return;
    }
    if (_disposed || !aiIsAnswering) return;
    final reply = ChatMessage(
      id: newId('ai_'),
      userId: aiUserId,
      username: AiChatService.assistantName(lang),
      text: text,
      timestamp: DateTime.now(),
      isAiReply: true,
    );
    _addMessage(reply);
    backend.sendMessage(reply);
  }

  // ------------------------------------------------------------- admin / auth
  final List<AdminUser> _admins = [];
  final Map<String, String> _passwords =
      {}; // demo only – use real auth in production
  AdminUser? _currentAdmin;

  List<AdminUser> get admins => List.unmodifiable(_admins);
  AdminUser? get currentAdmin => _currentAdmin;
  bool get isAdminLoggedIn => _currentAdmin != null;

  bool loginAdmin(String username, String password) {
    for (final a in _admins) {
      if (a.username.toLowerCase() == username.trim().toLowerCase() &&
          _passwords[a.id] == password) {
        _currentAdmin = a;
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  void logoutAdmin() {
    _currentAdmin = null;
    notifyListeners();
  }

  /// Primary admin only. Returns false when not allowed or username taken.
  bool addSecondaryAdmin({
    required String username,
    required String email,
    required String password,
    bool canManageStations = false,
    bool canModerateChat = true,
    bool canManageSettings = false,
  }) {
    if (_currentAdmin?.isPrimary != true) return false;
    final name = username.trim();
    if (name.isEmpty || password.isEmpty) return false;
    if (_admins.any((a) => a.username.toLowerCase() == name.toLowerCase()))
      return false;
    final admin = AdminUser(
      id: newId('adm_'),
      username: name,
      email: email.trim(),
      role: AdminRole.secondary,
      canManageStations: canManageStations,
      canModerateChat: canModerateChat,
      canManageSettings: canManageSettings,
    );
    _admins.add(admin);
    _passwords[admin.id] = password;
    notifyListeners();
    return true;
  }

  bool removeSecondaryAdmin(String id) {
    if (_currentAdmin?.isPrimary != true) return false;
    final i = _admins.indexWhere((a) => a.id == id && !a.isPrimary);
    if (i < 0) return false;
    _admins.removeAt(i);
    _passwords.remove(id);
    notifyListeners();
    return true;
  }

  void updateAdminPermissions(String id,
      {bool? stations, bool? chat, bool? settings}) {
    if (_currentAdmin?.isPrimary != true) return;
    final i = _admins.indexWhere((a) => a.id == id && !a.isPrimary);
    if (i < 0) return;
    _admins[i] = _admins[i].copyWith(
      canManageStations: stations,
      canModerateChat: chat,
      canManageSettings: settings,
    );
    notifyListeners();
  }

  // ------------------------------------------------------------------ survey
  bool _surveySubmitted = false;
  String? _surveyStyle;
  String _surveyFeedback = '';
  bool get surveySubmitted => _surveySubmitted;
  String? get surveyStyle => _surveyStyle;
  String get surveyFeedback => _surveyFeedback;

  /// Hook: send the answers to your backend here.
  void submitSurvey({required String style, required String feedback}) {
    _surveyStyle = style;
    _surveyFeedback = feedback.trim();
    _surveySubmitted = true;
    notifyListeners();
  }

  void resetSurvey() {
    _surveySubmitted = false;
    notifyListeners();
  }

  // ----------------------------------------------------------------- startup
  Future<void> init() async {
    audio.addListener(_onAudio);
    await audio.init();
    await backend.start();
    _subs.add(backend.listenerCount.listen((c) {
      _listenerCount = c;
      notifyListeners();
    }));
    _subs.add(backend.incomingMessages.listen(_onIncoming));
    _subs.add(backend.deletedMessageIds.listen(_applyDelete));
    _subs.add(backend.presence.listen(_onPresence));
  }

  void _onAudio() {
    if (!_disposed) notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();
    _stations.addAll(const [
      Station(
        id: 'st_demo',
        name: 'Groove Salad',
        genre: 'Chill / Ambient',
        streamUrl: 'https://ice1.somafm.com/groovesalad-128-mp3',
        // Demo HLS test stream so the Video page has something to show.
        videoStreamUrl:
            'https://devstreaming-cdn.apple.com/videos/streaming/examples/bipbop_4x3/bipbop_4x3_variant.m3u8',
      ),
      Station(
        id: 'st_def',
        name: 'DEF CON Radio',
        genre: 'Electronic',
        streamUrl: 'https://ice1.somafm.com/defcon-128-mp3',
      ),
      Station(
        id: 'st_rp',
        name: 'Radio Paradise',
        genre: 'Eclectic Rock',
        streamUrl: 'https://stream.radioparadise.com/mp3-128',
      ),
    ]);
    _listeners.add(ListenerUser(
      id: meId,
      username: 'Guest_7421',
      joinedAt: now,
    ));
    _messages.addAll([
      ChatMessage(
        id: 'seed_1',
        userId: 'sim_0',
        username: 'דני_הנהג',
        text: 'ערב טוב לכולם! 🎶',
        timestamp: now.subtract(const Duration(minutes: 4)),
      ),
      ChatMessage(
        id: 'seed_2',
        userId: 'sim_3',
        username: 'ليلى',
        text: 'مرحباً بالجميع 🌙',
        timestamp: now.subtract(const Duration(minutes: 3)),
      ),
      ChatMessage(
        id: 'seed_3',
        userId: 'sim_4',
        username: 'Sarah_K',
        text: 'Great station, thanks!',
        timestamp: now.subtract(const Duration(minutes: 2)),
      ),
    ]);
    // Demo credentials (documented in README). Replace with real auth.
    const primary = AdminUser(
      id: 'adm_primary',
      username: 'admin',
      email: 'admin@radiochat.app',
      role: AdminRole.primary,
    );
    const secondary = AdminUser(
      id: 'adm_mod',
      username: 'moderator',
      email: 'mod@radiochat.app',
      role: AdminRole.secondary,
      canManageStations: false,
      canModerateChat: true,
      canManageSettings: false,
    );
    _admins.addAll([primary, secondary]);
    _passwords[primary.id] = 'admin123';
    _passwords[secondary.id] = 'mod123';
  }

  @override
  void dispose() {
    _disposed = true;
    for (final s in _subs) {
      s.cancel();
    }
    audio.removeListener(_onAudio);
    audio.dispose();
    backend.dispose();
    super.dispose();
  }
}
