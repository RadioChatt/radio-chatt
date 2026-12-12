import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:radio_chat/main.dart';
import 'package:radio_chat/models/listener_user.dart';
import 'package:radio_chat/models/station.dart';
import 'package:radio_chat/services/radio_audio_controller.dart';
import 'package:radio_chat/services/realtime_backend.dart';
import 'package:radio_chat/state/app_state.dart';

/// Audio controller that never touches the just_audio platform plugin.
class _FakeAudio extends RadioAudioController {
  @override
  Future<void> init() async {}
  @override
  Future<void> load(Station station, {bool autoPlay = true}) async {}
  @override
  Future<void> pause() async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> setVolume(double value) async {}
}

/// Backend with no timers, so tests are deterministic.
class _QuietBackend extends SimulatedBackend {
  @override
  Future<void> start() async {}
}

Future<AppState> _pumpApp(WidgetTester tester) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final state =
      AppState(backend: _QuietBackend(), audioController: _FakeAudio());
  await tester.pumpWidget(ChangeNotifierProvider<AppState>.value(
      value: state, child: const RadioChatApp()));
  await tester.pump();
  return state;
}

/// Pump long enough for a route transition (animations repeat forever, so no pumpAndSettle).
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('landing page shows bilingual brand and defaults to Hebrew RTL',
      (tester) async {
    final state = await _pumpApp(tester);
    expect(find.text("רדיו צ'אט"), findsWidgets);
    expect(find.text('Radio Chat'), findsOneWidget);
    expect(state.localeCode, 'he');
    expect(state.isRtl, isTrue);
    expect(find.text('כניסה לשידור וידאו'), findsOneWidget);
    expect(find.text('כניסה לאודיו בלבד'), findsOneWidget);
    state.setLocale('en');
    await tester.pump();
    expect(find.text('Enter the video stream'), findsOneWidget);
    state.setLocale('ar');
    await tester.pump();
    expect(find.text('الدخول بالصوت فقط'), findsOneWidget);
  });

  testWidgets('audio page: chat overlay, AI auto-reply and chat-only block',
      (tester) async {
    final state = await _pumpApp(tester);
    await tester.tap(find.text('כניסה לאודיו בלבד'));
    await _settle(tester);
    expect(find.byType(TextField), findsOneWidget); // chat input bar

    // admin offline + AI on (defaults) -> AI reply after the delay
    await tester.enterText(find.byType(TextField), 'hello there');
    await tester.tap(find.byTooltip('שליחה'));
    await tester.pump();
    expect(state.messages.last.text, 'hello there');
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 500));
    expect(state.messages.last.isAiReply, isTrue);
    expect(find.text('AI'), findsWidgets);

    // admin online -> no AI reply
    state.setAdminOnline(true);
    final before = state.messages.length;
    state.sendMessage('שלום');
    await tester.pump(const Duration(seconds: 4));
    expect(state.messages.length, before + 1);

    // chat-only block hides the input but keeps the player
    state.blockUserChatOnly(AppState.meId);
    await tester.pump();
    expect(find.byType(TextField), findsNothing);
    expect(
        find.text('נחסמת מהצ׳אט. ההאזנה לרדיו ממשיכה כרגיל.'), findsOneWidget);
    expect(state.sendMessage('x'), isFalse);

    // unblock restores it
    state.unblockUser(AppState.meId);
    await tester.pump();
    expect(find.byType(TextField), findsOneWidget);

    // full block -> blocked screen
    state.blockUserFull(AppState.meId);
    await tester.pump();
    expect(find.text('הגישה לאפליקציה נחסמה'), findsOneWidget);
    state.unblockUser(AppState.meId);
    await tester.pump();
  });

  testWidgets(
      'mode switcher moves between video and audio pages, deleted message disappears',
      (tester) async {
    final state = await _pumpApp(tester);
    await tester.tap(find.text('כניסה לשידור וידאו'));
    await _settle(tester);
    expect(find.text('וידאו'), findsOneWidget);
    expect(find.text('אודיו בלבד'), findsOneWidget);
    await tester.tap(find.text('אודיו בלבד'));
    await _settle(tester);
    expect(state.mode, PlayMode.audio);

    state.deleteMessage('seed_1');
    await tester.pump(const Duration(milliseconds: 400));
    expect(
        state.messages.firstWhere((m) => m.id == 'seed_1').isDeleted, isTrue);
  });

  testWidgets(
      'admin: login, moderation actions, AI toggles, stations CRUD fields',
      (tester) async {
    final state = await _pumpApp(tester);
    await tester.drag(find.byType(ListView).first, const Offset(0, -2500));
    await tester.pump();
    await tester.tap(find.text('כניסת מנהלים'));
    await _settle(tester);
    await tester.enterText(find.byType(TextField).at(0), 'admin');
    await tester.enterText(find.byType(TextField).at(1), 'admin123');
    await tester.tap(find.text('התחברות'));
    await _settle(tester);
    expect(find.text('לוח ניהול'), findsOneWidget);
    expect(find.text('חסימה מהאפליקציה'), findsWidgets);
    expect(find.text('חסימה מהצ׳אט'), findsWidgets);

    state.blockUserChatOnly(AppState.meId);
    await tester.pump();
    expect(find.text('חסום מהצ׳אט'), findsOneWidget);
    expect(find.text('ביטול חסימה (צ׳אט)'), findsOneWidget);
    state.blockUserFull(AppState.meId);
    await tester.pump();
    expect(find.text('חסום מהאפליקציה'), findsOneWidget);
    expect(find.text('ביטול חסימה (אפליקציה)'), findsOneWidget);
    await tester.tap(find.text('ביטול חסימה (אפליקציה)'));
    await tester.pump();
    expect(state.me.blockStatus, BlockStatus.none);

    expect(find.text('מענה אוטומטי AI'), findsOneWidget);
    expect(find.text('המנהל לא מחובר'), findsOneWidget);

    await tester.tap(find.text('תחנות'));
    await _settle(tester);
    await tester.tap(find.text('הוספת תחנה'));
    await _settle(tester);
    expect(find.text('כתובת שידור אודיו'), findsOneWidget);
    expect(find.text('כתובת שידור וידאו (אופציונלי)'), findsOneWidget);

    final fields = find.descendant(
        of: find.byType(AlertDialog), matching: find.byType(TextField));
    await tester.enterText(fields.at(0), 'Test FM');
    await tester.enterText(fields.at(1), 'https://example.com/live.mp3');
    await tester.enterText(fields.at(2), 'https://example.com/live.m3u8');
    await tester.tap(find.text('שמירה'));
    await _settle(tester);
    final added = state.stations.last;
    expect(added.name, 'Test FM');
    expect(added.streamUrl, 'https://example.com/live.mp3');
    expect(added.videoStreamUrl, 'https://example.com/live.m3u8');
    expect(added.hasVideo, isTrue);
  });
}

RealtimeBackend quietBackend() => _QuietBackend();
RadioAudioController fakeAudio() => _FakeAudio();
