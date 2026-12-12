# רדיו צ'אט / Radio Chat

**English** · [עברית](#עברית)

Live radio mobile app (Flutter) with a real-time, YouTube-Live-style chat overlay.
Hebrew (RTL, default), Arabic (RTL) and English (LTR), dark theme, **separate Video and Audio-only pages**, live listener counter, AI auto-reply and a full admin dashboard.

## Features

- **Landing + survey preview page** – bilingual "רדיו צ'אט / Radio Chat" branding, language switcher, live listeners badge, live player preview, live chat preview, short survey, buttons to enter **Video** or **Audio-only** mode, discreet admin entry.
- **Video page** (`video_player_screen.dart`) – live video stream (`video_player`, HLS/MP4) full-bleed behind the controls; if a station has no video URL or the stream fails, a dark *live studio* visualizer is shown and the audio stream plays instead.
- **Audio-only page** (`audio_player_screen.dart`) – lighter on data, audio only (`just_audio`), artwork + visualizer.
- Both pages share: play/pause, volume, station switcher, live listeners counter, language switcher, a **Video ⇄ Audio-only toggle** in the top bar and the **YouTube-style chat overlay** (semi-transparent feed pinned to the bottom, messages slide in from the bottom, input bar at the very bottom edge). Shared widgets: `lib/widgets/chat_overlay.dart`, `live_listeners_badge.dart`, `station_switcher.dart`.
- **Moderation** – block from the whole app (blocked screen, audio stopped), block from chat only (radio keeps playing, chat hidden + notice), unblock either.
- **AI Auto-Reply** – when the admin is *offline* and auto-reply is *on*, listeners get a language-matched reply (Hebrew / Arabic / English) after a short delay, flagged with an **AI** badge in the chat and in the moderation log. Works out of the box with a built-in responder; optionally plug in any OpenAI/xAI-compatible endpoint.
- **Admin dashboard** – live listener KPI; listeners list with *Block from app* / *Block from chat* / *Unblock*; chat moderation log (delete message, AI filter); stations CRUD (audio URL, optional video URL, logo, genre); primary admin manages secondary admins + permissions; settings (brand name, primary/accent colors with live preview, AI connection); toggles for **AI Auto-Reply** and **Admin Online/Offline**.

## Run it

```bash
# 1. Install Flutter (>= 3.22): https://docs.flutter.dev/get-started/install
# 2. First time only – generate the platform folders (android/, ios/, ...):
flutter create . --project-name radio_chat --org com.radiochat --platforms=android,ios
# 3. Install packages & run
flutter pub get
flutter run
flutter test        # unit tests (AI service, localization keys)
```

Platform notes (after `flutter create .`):
- **Android** – add `<uses-permission android:name="android.permission.INTERNET"/>` in `android/app/src/main/AndroidManifest.xml`; for plain-http streams add `android:usesCleartextTraffic="true"` to `<application>`; for background audio follow the `just_audio` docs.
- **iOS** – for plain-http streams add an ATS exception in `ios/Runner/Info.plist`; for background audio enable the *Audio* background mode.
- Fonts (Heebo for Hebrew/English, Cairo for Arabic) are loaded by `google_fonts` at runtime. For offline use, bundle them under `assets/fonts` (see the google_fonts docs).

### Demo admin credentials

| Role | Username | Password | Permissions |
|------|----------|----------|-------------|
| Primary admin | `admin` | `admin123` | everything, manages secondary admins |
| Secondary admin | `moderator` | `mod123` | chat moderation only (toggle permissions as primary) |

Open it from the small **Admin login** button at the bottom of the landing page. **Demo only – replace with real authentication (Firebase Auth / Supabase Auth / your API) before going live.**
To test blocking on one device the roster includes your own session (`Guest_7421` – marked "you"): block it from the admin and go back to the player.

## Plugging in a real backend (chat / presence)

All real-time behavior goes through one interface: `lib/services/realtime_backend.dart` → `RealtimeBackend`. The default `SimulatedBackend` fakes the listener counter, listeners joining/leaving and chatter. Implement the interface and pass it in `lib/main.dart`:

```dart
create: (_) => AppState(backend: MyBackend())..init(),
```

| Stream / method | WebSocket | Firebase | Supabase |
|---|---|---|---|
| `listenerCount` | server broadcasts `{type:"count",n}` | Cloud Function keeps `/presence/count`; listen with `onValue` | Realtime *presence* channel size |
| `incomingMessages` | `{type:"message"}` frames | Firestore `messages` ordered by time (`snapshots()`) | `postgres_changes` / broadcast on `messages` |
| `deletedMessageIds` | `{type:"delete"}` | `isDeleted` field changes | update events |
| `presence` | `join` / `leave` frames | `onDisconnect()` presence nodes | presence sync/join/leave |
| `sendMessage` / `deleteMessage` / `setBlockStatus` | send frames | write docs (enforce rules server-side) | insert/update rows (use RLS) |

Add the needed package to `pubspec.yaml` (`web_socket_channel`, `firebase_core` + `cloud_firestore`/`firebase_database`, or `supabase_flutter`). **Enforce blocks and admin rights on the server too** – the client-side checks in this scaffold are for UX only.

### AI Auto-Reply setup

- Works immediately with the built-in responder (Hebrew/Arabic/English, mentions the current station) – no key required.
- To use a real model: Admin → Settings → *AI connection*, or build with
  `flutter run --dart-define=AI_ENDPOINT=https://api.x.ai/v1/chat/completions --dart-define=AI_API_KEY=... --dart-define=AI_MODEL=grok-3-mini`.
  Any OpenAI-compatible *chat completions* endpoint works. Or implement `LlmClient` in `lib/services/ai_chat_service.dart` for another SDK. Any error/timeout falls back to the built-in responder.
- **Security:** keys inside a mobile app can be extracted – in production point the endpoint to your own proxy. Also run the auto-reply on the server/cloud function so each message is answered exactly once for all listeners.

### Demo streams

The three demo stations (SomaFM, Radio Paradise) and the Apple HLS test video are public placeholders. Replace them in **Admin → Stations** (or `AppState._seed()`).

## Project structure

```
lib/
  main.dart                      app entry, theme, localization, RTL/LTR
  l10n/                          app_strings.dart + strings_he/ar/en.dart
  theme/app_theme.dart           dark theme (#0B0E14 / #141923) + dynamic colors
  models/                        Station, ChatMessage, ListenerUser(BlockStatus), AdminUser, AppSettings
  state/app_state.dart           ChangeNotifier: language, player, presence, chat, moderation, admin, AI, survey
  services/                      radio_audio_controller (just_audio), realtime_backend (adapter), ai_chat_service
  widgets/                       chat_overlay, live_listeners_badge, station_switcher, mode_switcher,
                                 language_switcher, player_controls, player_layout, studio_visualizer, common
  screens/                       landing, video_player, audio_player, blocked, admin_login, admin_dashboard
test/ai_chat_service_test.dart
```

---

<a id="עברית"></a>
<div dir="rtl">

# רדיו צ'אט / Radio Chat (עברית)

אפליקציית רדיו חי ב-Flutter עם צ'אט בזמן אמת בסגנון YouTube Live. עברית (RTL) כברירת מחדל, ערבית (RTL) ואנגלית (LTR), ערכת נושא כהה, **עמודים נפרדים לווידאו ולאודיו בלבד**, מונה מאזינים חי, מענה אוטומטי של AI ולוח ניהול מלא.

## יכולות

- **עמוד נחיתה + סקר** – מיתוג דו-לשוני, החלפת שפה, מונה מאזינים חי, תצוגה מקדימה של הנגן והצ'אט, סקר קצר, כפתורי כניסה לווידאו או לאודיו בלבד וכניסת מנהלים דיסקרטית.
- **עמוד וידאו** – שידור וידאו חי (`video_player`). אם לתחנה אין כתובת וידאו או שהשידור נכשל – מוצג אולפן חי כהה והאודיו מתנגן.
- **עמוד אודיו בלבד** – חוסך נתונים, אודיו בלבד (`just_audio`).
- בשני העמודים: הפעלה/השהיה, עוצמת קול, החלפת תחנות, מונה מאזינים, מתג וידאו ⇄ אודיו, וצ'אט שקוף למחצה בתחתית המסך שהודעות חדשות נכנסות אליו מלמטה.
- **מודרציה** – חסימה מהאפליקציה כולה, חסימה מהצ'אט בלבד, וביטול חסימה לשני הסוגים (בעברית, ערבית ואנגלית).
- **מענה אוטומטי AI** – כשהמנהל *לא מחובר* והמענה *פעיל*, המאזינים מקבלים תשובה באותה שפה (עברית/ערבית/אנגלית) עם תגית **AI** בצ'אט וביומן המודרציה. עובד מיד עם מענה מובנה, ואפשר לחבר מודל תואם OpenAI/xAI.
- **לוח ניהול** – מונה מאזינים, רשימת מאזינים עם פעולות חסימה, יומן צ'אט (מחיקה וסינון AI), ניהול תחנות (כתובת אודיו, כתובת וידאו אופציונלית, לוגו), מנהל ראשי שמנהל מנהלים משניים, הגדרות (שם מותג, צבעים עם תצוגה מקדימה, חיבור AI), ומתגים ל-**מענה AI** ול-**מנהל מחובר/לא מחובר**.

## הרצה

```bash
# 1. התקינו Flutter (גרסה 3.22 ומעלה)
# 2. פעם ראשונה – יצירת תיקיות הפלטפורמה:
flutter create . --project-name radio_chat --org com.radiochat --platforms=android,ios
# 3. התקנת חבילות והרצה
flutter pub get
flutter run
flutter test
```

הערות פלטפורמה: באנדרואיד הוסיפו הרשאת `INTERNET` (ו-`usesCleartextTraffic` לשידורי http); ב-iOS הוסיפו חריג ATS לשידורי http ואפשרו מצב רקע Audio.

### פרטי כניסה להדגמה

- מנהל ראשי: `admin` / `admin123`
- מנהל משני: `moderator` / `mod123` (מודרציית צ'אט בלבד)

הכניסה בכפתור **כניסת מנהלים** בתחתית עמוד הנחיתה. **להדגמה בלבד – יש להחליף באימות אמיתי.** כדי לנסות חסימה במכשיר אחד, ברשימת המאזינים מופיע המשתמש שלכם (`Guest_7421`, מסומן "אתה").

## חיבור שרת אמיתי (צ'אט ונוכחות)

כל הזמן-האמת עובר דרך `RealtimeBackend` בקובץ `lib/services/realtime_backend.dart`. ברירת המחדל היא `SimulatedBackend` (נתוני הדגמה). ממשו את הממשק מעל **WebSocket**, **Firebase** (Firestore / Realtime Database + Cloud Function למונה) או **Supabase** (Realtime presence + broadcast), והעבירו אותו ב-`main.dart`: `AppState(backend: MyBackend())`. את החסימות והרשאות המנהלים חובה לאכוף גם בשרת.

### הגדרת מענה AI

- עובד מיד עם המענה המובנה, בלי מפתח.
- למודל אמיתי: לוח ניהול ← הגדרות ← *חיבור AI*, או `--dart-define=AI_ENDPOINT=... --dart-define=AI_API_KEY=...`.
- אבטחה: מפתח בתוך אפליקציה ניתן לחילוץ – בייצור עדיפה כתובת של שרת-ביניים משלכם, והרצת המענה בצד השרת.

</div>
