import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/app_settings.dart';
import '../models/station.dart';

enum ChatLanguage { he, ar, en }

/// Connection details for an OpenAI / xAI compatible chat-completions API.
/// Provide them in Admin > Settings or at build time:
///   flutter run --dart-define=AI_ENDPOINT=https://api.x.ai/v1/chat/completions \
///               --dart-define=AI_API_KEY=... --dart-define=AI_MODEL=grok-3-mini
/// When no endpoint/key is configured the built-in fallback responder is used,
/// so AI auto-reply works immediately without any API key.
///
/// SECURITY: an API key shipped inside a mobile app can be extracted. For
/// production, point [endpoint] at your own backend proxy that adds the key.
class AiConfig {
  const AiConfig(
      {this.endpoint = '', this.apiKey = '', this.model = 'grok-3-mini'});

  factory AiConfig.fromSettings(AppSettings s) =>
      AiConfig(endpoint: s.aiEndpoint, apiKey: s.aiApiKey, model: s.aiModel);

  final String endpoint;
  final String apiKey;
  final String model;

  bool get isConfigured =>
      endpoint.trim().isNotEmpty && apiKey.trim().isNotEmpty;
}

/// Pluggable LLM hook. Implement this to use any provider/SDK.
abstract class LlmClient {
  /// Return the assistant text, or null to let the fallback responder answer.
  Future<String?> complete(
      {required String systemPrompt, required String userMessage});
}

/// Default [LlmClient]: POSTs to an OpenAI/xAI-compatible endpoint.
class OpenAiCompatibleClient implements LlmClient {
  OpenAiCompatibleClient(this.config, {http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  final AiConfig config;
  final http.Client _http;

  @override
  Future<String?> complete(
      {required String systemPrompt, required String userMessage}) async {
    final response = await _http
        .post(
          Uri.parse(config.endpoint),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ' + config.apiKey,
          },
          body: jsonEncode({
            'model': config.model,
            'temperature': 0.7,
            'max_tokens': 160,
            'messages': [
              {'role': 'system', 'content': systemPrompt},
              {'role': 'user', 'content': userMessage},
            ],
          }),
        )
        .timeout(const Duration(seconds: 8));
    if (response.statusCode < 200 || response.statusCode >= 300) return null;
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    final choices = data is Map ? data['choices'] : null;
    if (choices is List && choices.isNotEmpty) {
      final content = choices.first['message']?['content'];
      if (content is String && content.trim().isNotEmpty) return content.trim();
    }
    return null;
  }
}

enum _Intent {
  greeting,
  human,
  problem,
  request,
  thanks,
  station,
  nowPlaying,
  schedule,
  about,
  other
}

/// Language-matched AI auto-reply for the chat.
class AiChatService {
  AiChatService({LlmClient? clientOverride}) : _clientOverride = clientOverride;

  final LlmClient? _clientOverride;

  static final RegExp hebrewChars = RegExp(r'[\u0590-\u05FF]');
  static final RegExp arabicChars = RegExp(r'[\u0600-\u06FF\u0750-\u077F]');

  /// Detects Hebrew (U+0590-U+05FF), Arabic (U+0600-U+06FF) or English
  /// (anything else). Mixed text is decided by the dominant script.
  static ChatLanguage detectLanguage(String text) {
    final he = hebrewChars.allMatches(text).length;
    final ar = arabicChars.allMatches(text).length;
    if (he == 0 && ar == 0) return ChatLanguage.en;
    return he >= ar ? ChatLanguage.he : ChatLanguage.ar;
  }

  /// Display name of the assistant in the chat (localized to the reply).
  static String assistantName(ChatLanguage lang) {
    switch (lang) {
      case ChatLanguage.he:
        return 'עוזר אוטומטי';
      case ChatLanguage.ar:
        return 'المساعد الآلي';
      case ChatLanguage.en:
        return 'Auto Assistant';
    }
  }

  /// Produce a reply in the same language as [message]. Uses the configured
  /// LLM when available, and falls back to the built-in responder on any
  /// error / timeout / missing configuration.
  Future<String> generateReply({
    required String message,
    required Station station,
    required String brandName,
    AiConfig config = const AiConfig(),
  }) async {
    final lang = detectLanguage(message);
    final LlmClient? client = _clientOverride ??
        (config.isConfigured ? OpenAiCompatibleClient(config) : null);
    if (client != null) {
      try {
        final text = await client.complete(
          systemPrompt: _systemPrompt(lang, station, brandName),
          userMessage: message,
        );
        if (text != null && text.trim().isNotEmpty) return text.trim();
      } catch (_) {
        // fall through to the offline responder
      }
    }
    return fallbackReply(message, station: station, brandName: brandName);
  }

  String _systemPrompt(ChatLanguage lang, Station station, String brand) {
    const names = {
      ChatLanguage.he: 'Hebrew',
      ChatLanguage.ar: 'Arabic',
      ChatLanguage.en: 'English'
    };
    final genre = station.genre.isEmpty ? '' : ' (' + station.genre + ')';
    return 'You are the friendly automated assistant of the live radio chat "' +
        brand +
        '". '
            'The human admin is offline right now. Current station: "' +
        station.name +
        '"' +
        genre +
        '. '
            'Reply ONLY in ' +
        names[lang]! +
        ', in one or two short sentences, warm and helpful. '
            'Never claim to be human and never invent song titles or schedules you do not know.';
  }

  // ------------------------------------------------------------------
  // Built-in fallback responder (works offline, no API key needed)
  // ------------------------------------------------------------------

  String fallbackReply(String message,
      {required Station station, required String brandName}) {
    final lang = detectLanguage(message);
    final intent = _detectIntent(message.toLowerCase(), lang);
    final variants = _replies[lang]![intent]!;
    final index =
        message.codeUnits.fold<int>(0, (a, b) => a + b) % variants.length;
    return variants[index]
        .replaceAll('{station}', station.name)
        .replaceAll('{brand}', brandName)
        .replaceAll('{genre}', station.genre);
  }

  _Intent _detectIntent(String text, ChatLanguage lang) {
    final table = _keywords[lang]!;
    // Order matters: the most specific intents first.
    const order = [
      _Intent.human,
      _Intent.problem,
      _Intent.request,
      _Intent.thanks,
      _Intent.greeting,
      _Intent.station,
      _Intent.nowPlaying,
      _Intent.schedule,
      _Intent.about,
    ];
    for (final intent in order) {
      for (final k in table[intent]!) {
        if (text.contains(k)) return intent;
      }
    }
    return _Intent.other;
  }

  static const Map<ChatLanguage, Map<_Intent, List<String>>> _keywords = {
    ChatLanguage.he: {
      _Intent.human: ['מנהל', 'אדמין', 'נציג', 'בן אדם', 'מנחה'],
      _Intent.problem: [
        'לא שומע',
        'אין קול',
        'מקרטע',
        'מתקטע',
        'נתקע',
        'לא עובד',
        'איכות',
        'עוצמה',
        'ווליום',
        'לא נטען'
      ],
      _Intent.request: ['בקשה', 'תשמיעו', 'להשמיע', 'תשים', 'תנגנו', 'הקדשה'],
      _Intent.thanks: ['תודה', 'אחלה', 'מעולה', 'כל הכבוד'],
      _Intent.greeting: [
        'שלום',
        'היי',
        'הי ',
        'אהלן',
        'בוקר טוב',
        'ערב טוב',
        'מה נשמע',
        'מה קורה',
        'הלו'
      ],
      _Intent.station: ['תחנה', 'תחנות', 'ערוץ', 'להחליף', 'לעבור'],
      _Intent.nowPlaying: [
        'איזה שיר',
        'מה השיר',
        'מי שר',
        'מה מתנגן',
        'מה מנגן',
        'מה משמיעים'
      ],
      _Intent.schedule: ['מתי', 'שעות', 'לוח', 'תוכנית', 'משדר', 'שידור'],
      _Intent.about: ['מה זה', 'מי אתם', 'על האפליקציה', 'אפליקציה'],
    },
    ChatLanguage.ar: {
      _Intent.human: ['مدير', 'ادمن', 'أدمن', 'مشرف', 'موظف', 'شخص'],
      _Intent.problem: [
        'لا اسمع',
        'لا أسمع',
        'لا يوجد صوت',
        'ما في صوت',
        'يقطع',
        'متقطع',
        'لا يعمل',
        'مش شغال',
        'جودة',
        'بطيء',
        'الصوت'
      ],
      _Intent.request: ['طلب', 'اطلب', 'شغلوا', 'شغل', 'إهداء', 'اهداء'],
      _Intent.thanks: ['شكرا', 'شكراً', 'مشكور', 'رائع', 'ممتاز', 'تسلم'],
      _Intent.greeting: [
        'مرحبا',
        'مرحباً',
        'أهلا',
        'اهلا',
        'السلام',
        'سلام',
        'صباح',
        'مساء',
        'هلا'
      ],
      _Intent.station: ['محطة', 'المحطة', 'محطات', 'قناة', 'تغيير'],
      _Intent.nowPlaying: [
        'اسم الأغنية',
        'ما هذه الأغنية',
        'من يغني',
        'مين يغني',
        'شو الأغنية',
        'أغنية',
        'اغنية'
      ],
      _Intent.schedule: ['متى', 'مواعيد', 'جدول', 'برنامج', 'بث', 'موعد'],
      _Intent.about: ['ما هذا', 'من انتم', 'من أنتم', 'التطبيق'],
    },
    ChatLanguage.en: {
      _Intent.human: [
        'admin',
        'moderator',
        'human',
        'real person',
        'host',
        'manager'
      ],
      _Intent.problem: [
        "can't hear",
        'cannot hear',
        'no sound',
        'no audio',
        'lag',
        'buffering',
        'not working',
        'stuck',
        'quality',
        'volume'
      ],
      _Intent.request: [
        'request',
        'can you play',
        'could you play',
        'please play',
        'dedicate',
        'play some'
      ],
      _Intent.thanks: [
        'thanks',
        'thank you',
        'great',
        'awesome',
        'love it',
        'love this'
      ],
      _Intent.greeting: [
        'hello',
        'hi ',
        'hey',
        'good morning',
        'good evening',
        "what's up",
        'whats up'
      ],
      _Intent.station: ['station', 'channel', 'switch', 'change'],
      _Intent.nowPlaying: [
        'what song',
        "what's playing",
        'whats playing',
        'who sings',
        'song name',
        'what is playing'
      ],
      _Intent.schedule: ['when', 'schedule', 'what time', 'program', 'show'],
      _Intent.about: ['what is this', 'who are you', 'about', 'app'],
    },
  };

  static const Map<ChatLanguage, Map<_Intent, List<String>>> _replies = {
    ChatLanguage.he: {
      _Intent.greeting: [
        'שלום וברוכים הבאים ל{brand}! 👋 כרגע מתנגנת התחנה {station}. נשמח לשמוע מה דעתכם!',
        'היי! שמחים שהצטרפת להאזנה ל{station} 🎧 אפשר לכתוב כאן בחופשיות.',
      ],
      _Intent.human: [
        'המנהל לא מחובר כרגע, ואני העוזר האוטומטי של {brand} 🤖. השאירו הודעה והוא יראה אותה כשיחזור.',
      ],
      _Intent.problem: [
        'אם יש בעיה בשמע: בדקו את עוצמת הקול במכשיר ובנגן, נסו לעבור למצב "אודיו בלבד" שחוסך נתונים או להחליף תחנה.',
        'נראה שיש תקלה בהאזנה 🔧 נסו להפעיל מחדש עם כפתור ההשמעה, ואם זה נמשך – עברו לאודיו בלבד.',
      ],
      _Intent.request: [
        'תודה על הבקשה! 🎵 המנהל לא מחובר כרגע ולכן אי אפשר לאשר אותה עכשיו – השאירו אותה כאן והוא יראה כשיחזור.',
      ],
      _Intent.thanks: [
        'בשמחה! 💙 תודה שאתם איתנו ב{station}.',
        'איזה כיף לשמוע! 🙌 תמשיכו ליהנות מ{station}.',
      ],
      _Intent.station: [
        'אפשר להחליף תחנה בלחיצה על התחנות בפס שמעל הנגן. התחנה הנוכחית: {station}.',
      ],
      _Intent.nowPlaying: [
        'אתם מאזינים כרגע ל{station}. אין לי כרגע את פרטי השיר המדויקים 🎶 – המנחה יעדכן כשיחזור.',
      ],
      _Intent.schedule: [
        'אנחנו משדרים ברצף, 24/7. את לוח התוכניות המדויק יעדכן המנהל כשיחזור למצב מחובר.',
      ],
      _Intent.about: [
        '{brand} – רדיו חי עם צ\'אט בזמן אמת, בווידאו או באודיו בלבד. כרגע: {station}.',
      ],
      _Intent.other: [
        'תודה על ההודעה! 🙏 אני העוזר האוטומטי של {brand} כי המנהל לא מחובר כרגע. אתם מאזינים ל{station} – מוזמנים להמשיך לצ\'וטט.',
        'קיבלתי 👍 המנהל לא מחובר כרגע, אבל הצ\'אט פתוח ו{station} ממשיכה לנגן בשבילכם.',
      ],
    },
    ChatLanguage.ar: {
      _Intent.greeting: [
        'أهلاً وسهلاً بكم في {brand}! 👋 المحطة الحالية هي {station}. يسعدنا سماع رأيكم!',
        'مرحباً! سعداء بانضمامك للاستماع إلى {station} 🎧 تفضّل بالكتابة هنا بحرية.',
      ],
      _Intent.human: [
        'المشرف غير متصل حالياً، وأنا المساعد الآلي لـ{brand} 🤖. اترك رسالتك وسيراها عند عودته.',
      ],
      _Intent.problem: [
        'إذا واجهت مشكلة في الصوت: تحقق من مستوى الصوت في جهازك وفي المشغّل، جرّب وضع "الصوت فقط" الذي يوفّر البيانات أو بدّل المحطة.',
        'يبدو أن هناك مشكلة في الاستماع 🔧 جرّب إعادة التشغيل بزر التشغيل، وإن استمرت جرّب وضع الصوت فقط.',
      ],
      _Intent.request: [
        'شكراً على طلبك! 🎵 المشرف غير متصل حالياً فلا يمكن تأكيده الآن – اترك الطلب هنا وسيراه عند عودته.',
      ],
      _Intent.thanks: [
        'على الرحب والسعة! 💙 شكراً لكونك معنا في {station}.',
        'يسعدنا ذلك! 🙌 استمتع بالاستماع إلى {station}.',
      ],
      _Intent.station: [
        'يمكنك تغيير المحطة بالضغط على المحطات في الشريط أعلى المشغّل. المحطة الحالية: {station}.',
      ],
      _Intent.nowPlaying: [
        'أنت تستمع الآن إلى {station}. لا تتوفر لدي تفاصيل الأغنية الحالية 🎶 – سيوضحها المقدّم عند عودته.',
      ],
      _Intent.schedule: [
        'نحن نبث بشكل متواصل على مدار الساعة. سيحدّث المشرف جدول البرامج عند عودته.',
      ],
      _Intent.about: [
        '{brand} – راديو مباشر مع دردشة فورية، بالفيديو أو بالصوت فقط. المحطة الحالية: {station}.',
      ],
      _Intent.other: [
        'شكراً على رسالتك! 🙏 أنا المساعد الآلي لـ{brand} لأن المشرف غير متصل حالياً. أنت تستمع إلى {station} – تابع الدردشة معنا.',
        'وصلتني رسالتك 👍 المشرف غير متصل الآن، لكن الدردشة مفتوحة و{station} تواصل البث لك.',
      ],
    },
    ChatLanguage.en: {
      _Intent.greeting: [
        'Hello and welcome to {brand}! 👋 You are listening to {station}. We would love to hear what you think!',
        'Hey! Glad you joined us on {station} 🎧 Feel free to chat away.',
      ],
      _Intent.human: [
        'The admin is offline right now and I am the automated assistant of {brand} 🤖. Leave a message and they will see it when they are back.',
      ],
      _Intent.problem: [
        'If the audio misbehaves: check the volume on your device and in the player, try the data-saving Audio-only mode, or switch station.',
        'Sounds like a playback hiccup 🔧 Try pressing play again, and if it keeps happening, switch to Audio-only mode.',
      ],
      _Intent.request: [
        'Thanks for the request! 🎵 The admin is offline so it cannot be confirmed right now – leave it here and they will see it when they are back.',
      ],
      _Intent.thanks: [
        'You are very welcome! 💙 Thanks for being with us on {station}.',
        'Great to hear! 🙌 Enjoy {station}.',
      ],
      _Intent.station: [
        'You can switch stations from the station strip above the player. Current station: {station}.',
      ],
      _Intent.nowPlaying: [
        'You are listening to {station}. I do not have the exact track info right now 🎶 – the host will update you when back.',
      ],
      _Intent.schedule: [
        'We broadcast around the clock, 24/7. The admin will post the exact program schedule when back online.',
      ],
      _Intent.about: [
        '{brand} is live radio with a real-time chat, in video or audio-only mode. Now playing: {station}.',
      ],
      _Intent.other: [
        'Thanks for your message! 🙏 I am the automated assistant of {brand} while the admin is offline. You are tuned to {station} – keep chatting!',
        'Got it 👍 The admin is away, but the chat is open and {station} keeps playing for you.',
      ],
    },
  };
}
