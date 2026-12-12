// עברית – שפת ברירת המחדל. Hebrew (RTL), the default / first-class language.
const Map<String, String> stringsHe = {
  // common
  'common.back': 'חזרה',
  'common.cancel': 'ביטול',
  'common.delete': 'מחיקה',
  'common.edit': 'עריכה',
  'common.optional': 'אופציונלי',
  'common.required': 'שדה חובה',
  'common.save': 'שמירה',
  'badge.listeners': 'מאזינים עכשיו',

  // modes / player
  'mode.video': 'וידאו',
  'mode.audio': 'אודיו בלבד',
  'audio.dataSaver': 'מצב אודיו בלבד – חוסך נתונים',
  'player.live': 'שידור חי',
  'player.paused': 'מושהה',
  'player.loading': 'מתחבר…',
  'player.error': 'לא ניתן לנגן את השידור כרגע. נסו שוב או החליפו תחנה.',
  'player.volume': 'עוצמת קול',
  'station.all': 'כל התחנות',
  'station.hasVideo': 'כולל וידאו',
  'video.onAir': 'בשידור',
  'video.noStream': 'אין שידור וידאו לתחנה זו – מתנגן האודיו מהאולפן החי',
  'video.failed': 'שידור הווידאו לא זמין כרגע – עוברים לאודיו מהאולפן החי',

  // chat
  'chat.hint': 'כתבו הודעה…',
  'chat.send': 'שליחה',
  'chat.blocked': 'נחסמת מהצ׳אט. ההאזנה לרדיו ממשיכה כרגיל.',

  // blocked screen
  'blocked.title': 'הגישה לאפליקציה נחסמה',
  'blocked.body':
      'מנהל המערכת חסם את הגישה שלך לאפליקציה ולשידור. אם לדעתך מדובר בטעות, פנו למנהל התחנה.',

  // landing
  'landing.tagline':
      'רדיו חי עם צ׳אט בזמן אמת – בווידאו או באודיו בלבד. הצטרפו למאזינים, תנו לשיר להתנגן וכתבו בצ׳אט.',
  'landing.feat.dark': 'עיצוב כהה',
  'landing.feat.langs': 'עברית · العربية · English',
  'landing.feat.chat': 'צ׳אט חי',
  'landing.enterVideo': 'כניסה לשידור וידאו',
  'landing.enterAudio': 'כניסה לאודיו בלבד',
  'landing.audioHint': 'מצב אודיו בלבד חוסך נתונים ומתאים לרשת איטית',
  'landing.previewPlayer': 'תצוגה מקדימה: הנגן החי',
  'landing.previewChat': 'תצוגה מקדימה: הצ׳אט החי',
  'landing.listenNow': 'האזנה עכשיו',
  'landing.joinChat': 'הצטרפו לצ׳אט',
  'landing.admin': 'כניסת מנהלים',

  // survey
  'survey.title': 'סקר קצר',
  'survey.q1': 'איזה סגנון מוזיקה אתם הכי אוהבים?',
  'survey.q2': 'יש משהו שהייתם רוצים לשפר או לשמוע?',
  'survey.hint': 'המשוב שלכם…',
  'survey.pick': 'בחרו סגנון מוזיקה לפני השליחה',
  'survey.submit': 'שליחת הסקר',
  'survey.thanks': 'תודה על המשוב!',
  'survey.thanksBody': 'התשובות שלכם עוזרות לנו לשפר את התחנה.',
  'survey.again': 'מילוי סקר נוסף',
  'survey.style.pop': 'פופ',
  'survey.style.rock': 'רוק',
  'survey.style.mizrahi': 'מזרחית',
  'survey.style.arabic': 'מוזיקה ערבית',
  'survey.style.electronic': 'אלקטרונית',
  'survey.style.talk': 'תוכניות שיחה',

  // admin login
  'admin.login.title': 'כניסת מנהלים',
  'admin.login.username': 'שם משתמש',
  'admin.login.password': 'סיסמה',
  'admin.login.submit': 'התחברות',
  'admin.login.error': 'שם משתמש או סיסמה שגויים',
  'admin.login.demoTitle': 'פרטי הדגמה',
  'admin.login.demoPrimary': 'מנהל ראשי: admin / admin123',
  'admin.login.demoSecondary': 'מנהל משני: moderator / mod123 (הרשאות מוגבלות)',
  'admin.login.demoNote':
      'לצורכי הדגמה בלבד – יש להחליף באימות אמיתי לפני עלייה לאוויר.',

  // admin general
  'admin.title': 'לוח ניהול',
  'admin.logout': 'התנתקות',
  'admin.noPermission': 'אין לך הרשאה לאזור זה. פנו למנהל הראשי.',
  'admin.you': 'אתה',
  'admin.role.primary': 'מנהל ראשי',
  'admin.role.secondary': 'מנהל משני',
  'admin.tab.listeners': 'מאזינים ומודרציה',
  'admin.tab.stations': 'תחנות',
  'admin.tab.admins': 'מנהלים',
  'admin.tab.settings': 'הגדרות',
  'admin.kpi.roster': '{n} מאזינים ברשימה',
  'admin.kpi.blocked': '{n} חסומים',

  // admin listeners & moderation
  'admin.listeners.title': 'מאזינים בשידור חי',
  'admin.joinedAt': 'הצטרף ב-{time}',
  'admin.legend.full':
      'חסימה מהאפליקציה: המאזין לא יכול להיכנס, לשמוע או לראות כלום.',
  'admin.legend.chat':
      'חסימה מהצ׳אט: המאזין ממשיך להאזין לרדיו, אך לא רואה ולא שולח הודעות.',
  'status.active': 'פעיל',
  'status.offline': 'לא מחובר',
  'status.chatBlocked': 'חסום מהצ׳אט',
  'status.appBlocked': 'חסום מהאפליקציה',
  'action.blockApp': 'חסימה מהאפליקציה',
  'action.blockChat': 'חסימה מהצ׳אט',
  'action.unblockApp': 'ביטול חסימה (אפליקציה)',
  'action.unblockChat': 'ביטול חסימה (צ׳אט)',
  'admin.chatlog.title': 'יומן מודרציה של הצ׳אט',
  'admin.chatlog.empty': 'אין הודעות להצגה',
  'admin.filter.all': 'הכול',
  'admin.filter.ai': 'תשובות AI',
  'admin.filter.listeners': 'מאזינים',
  'admin.msg.delete': 'מחיקת הודעה',
  'admin.msg.deleted': 'נמחקה',

  // AI auto-reply + admin presence
  'admin.ai.toggle': 'מענה אוטומטי AI',
  'admin.ai.toggleHint':
      'כשהמנהל לא מחובר, עוזר AI יענה למאזינים באותה שפה שבה כתבו.',
  'admin.ai.active': 'ה-AI עונה למאזינים כרגע',
  'admin.ai.inactive': 'ה-AI לא עונה כרגע',
  'admin.presence.online': 'המנהל מחובר',
  'admin.presence.offline': 'המנהל לא מחובר',
  'admin.presence.hint':
      'כשהמנהל לא מחובר והמענה האוטומטי פעיל – ה-AI עונה בצ׳אט.',

  // admin stations
  'admin.stations.title': 'ניהול תחנות',
  'admin.stations.add': 'הוספת תחנה',
  'admin.stations.edit': 'עריכת תחנה',
  'admin.stations.name': 'שם התחנה',
  'admin.stations.audioUrl': 'כתובת שידור אודיו',
  'admin.stations.videoUrl': 'כתובת שידור וידאו',
  'admin.stations.videoHint':
      'אם ריק – בעמוד הווידאו יוצג אולפן חי ויתנגן האודיו.',
  'admin.stations.noVideo': 'ללא וידאו',
  'admin.stations.logoUrl': 'כתובת לוגו',
  'admin.stations.genre': 'ז׳אנר',
  'admin.stations.active': 'תחנה פעילה',
  'admin.stations.inactive': 'לא פעילה',
  'admin.stations.urlError': 'הזינו כתובת תקינה (http/https)',
  'admin.stations.removeTitle': 'מחיקת תחנה',
  'admin.stations.removeBody': 'למחוק את התחנה “{name}”?',
  'admin.stations.lastOne': 'לא ניתן למחוק את התחנה האחרונה',

  // admin admins
  'admin.admins.title': 'ניהול מנהלים',
  'admin.admins.add': 'הוספת מנהל משני',
  'admin.admins.email': 'אימייל',
  'admin.admins.remove': 'הסרת מנהל',
  'admin.admins.permissions': 'הרשאות',
  'admin.admins.primaryOnly': 'רק המנהל הראשי יכול לנהל מנהלים.',
  'admin.admins.addError':
      'לא ניתן להוסיף – בדקו ששם המשתמש ייחודי ושהוזנה סיסמה.',
  'admin.perm.stations': 'ניהול תחנות',
  'admin.perm.chat': 'מודרציית צ׳אט',
  'admin.perm.settings': 'ניהול הגדרות',

  // admin settings
  'admin.settings.title': 'הגדרות האפליקציה',
  'admin.settings.brand': 'שם התחנה / המותג',
  'admin.settings.primary': 'צבע ראשי',
  'admin.settings.accent': 'צבע משני',
  'admin.settings.preview': 'תצוגה מקדימה חיה',
  'admin.settings.previewPrimary': 'ראשי',
  'admin.settings.previewAccent': 'משני',
  'admin.settings.previewMsg': 'איזו תחנה מעולה! 🎶',
  'admin.settings.save': 'שמירת הגדרות',
  'admin.settings.saved': 'ההגדרות נשמרו',
  'admin.settings.aiTitle': 'חיבור AI (אופציונלי)',
  'admin.settings.aiHint':
      'ללא הגדרה פועל מענה מובנה שעובד מיד, בלי מפתח. לחיבור מודל חיצוני הזינו כתובת תואמת OpenAI/xAI ומפתח.',
  'admin.settings.aiEndpoint': 'כתובת API',
  'admin.settings.aiModel': 'מודל',
  'admin.settings.aiKey': 'מפתח API',
};
