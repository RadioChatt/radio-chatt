import 'package:flutter_test/flutter_test.dart';
import 'package:radio_chat/l10n/app_strings.dart';
import 'package:radio_chat/models/station.dart';
import 'package:radio_chat/services/ai_chat_service.dart';

void main() {
  const station = Station(
      id: 's',
      name: 'Groove Salad',
      streamUrl: 'https://example.com/a.mp3',
      genre: 'Chill');

  test('detects Hebrew, Arabic and English', () {
    expect(AiChatService.detectLanguage('שלום לכולם'), ChatLanguage.he);
    expect(AiChatService.detectLanguage('مرحبا بالجميع'), ChatLanguage.ar);
    expect(AiChatService.detectLanguage('hello everyone'), ChatLanguage.en);
    expect(AiChatService.detectLanguage('12345 :)'), ChatLanguage.en);
  });

  test('fallback reply matches language and mentions the station', () async {
    final service = AiChatService();
    final he = await service.generateReply(
        message: 'היי, מה נשמע?', station: station, brandName: "רדיו צ'אט");
    final ar = await service.generateReply(
        message: 'مرحبا', station: station, brandName: 'راديو شات');
    final en = await service.generateReply(
        message: 'hello there', station: station, brandName: 'Radio Chat');
    expect(AiChatService.detectLanguage(he), ChatLanguage.he);
    expect(AiChatService.detectLanguage(ar), ChatLanguage.ar);
    expect(AiChatService.detectLanguage(en), ChatLanguage.en);
    expect(he, contains('Groove Salad'));
    expect(en, contains('Groove Salad'));
  });

  test('falls back when the LLM client throws', () async {
    final service = AiChatService(clientOverride: _FailingClient());
    final reply = await service.generateReply(
        message: 'thanks!', station: station, brandName: 'Radio Chat');
    expect(reply, isNotEmpty);
  });

  test('uses the LLM client when it answers', () async {
    final service =
        AiChatService(clientOverride: _FixedClient('custom answer'));
    final reply = await service.generateReply(
        message: 'hi', station: station, brandName: 'Radio Chat');
    expect(reply, 'custom answer');
  });

  test('all languages define the same string keys', () {
    final he = AppStrings.table('he').keys.toSet();
    expect(AppStrings.table('ar').keys.toSet(), he);
    expect(AppStrings.table('en').keys.toSet(), he);
  });
}

class _FailingClient implements LlmClient {
  @override
  Future<String?> complete(
          {required String systemPrompt, required String userMessage}) async =>
      throw Exception('boom');
}

class _FixedClient implements LlmClient {
  _FixedClient(this.text);
  final String text;
  @override
  Future<String?> complete(
          {required String systemPrompt, required String userMessage}) async =>
      text;
}
