// العربية – Arabic (RTL), fully translated.
const Map<String, String> stringsAr = {
  // common
  'common.back': 'رجوع',
  'common.cancel': 'إلغاء',
  'common.delete': 'حذف',
  'common.edit': 'تعديل',
  'common.optional': 'اختياري',
  'common.required': 'حقل مطلوب',
  'common.save': 'حفظ',
  'badge.listeners': 'مستمعون الآن',

  // modes / player
  'mode.video': 'فيديو',
  'mode.audio': 'صوت فقط',
  'audio.dataSaver': 'وضع الصوت فقط – يوفّر البيانات',
  'player.live': 'بث مباشر',
  'player.paused': 'متوقف مؤقتاً',
  'player.loading': 'جارٍ الاتصال…',
  'player.error': 'تعذّر تشغيل البث حالياً. حاول مجدداً أو بدّل المحطة.',
  'player.volume': 'مستوى الصوت',
  'station.all': 'كل المحطات',
  'station.hasVideo': 'يتضمن فيديو',
  'video.onAir': 'على الهواء',
  'video.noStream':
      'لا يوجد بث فيديو لهذه المحطة – يعمل الصوت من الاستوديو المباشر',
  'video.failed':
      'بث الفيديو غير متاح حالياً – ننتقل إلى الصوت من الاستوديو المباشر',

  // chat
  'chat.hint': 'اكتب رسالة…',
  'chat.send': 'إرسال',
  'chat.blocked': 'تم حظرك من الدردشة. يستمر الاستماع إلى الراديو كالمعتاد.',

  // blocked screen
  'blocked.title': 'تم حظر وصولك إلى التطبيق',
  'blocked.body':
      'قام مدير النظام بحظر وصولك إلى التطبيق والبث. إذا كنت تعتقد أن ذلك خطأ، تواصل مع مدير المحطة.',

  // landing
  'landing.tagline':
      'راديو مباشر مع دردشة فورية – بالفيديو أو بالصوت فقط. انضم إلى المستمعين ودع الأغنية تعمل وشارك في الدردشة.',
  'landing.feat.dark': 'تصميم داكن',
  'landing.feat.langs': 'עברית · العربية · English',
  'landing.feat.chat': 'دردشة مباشرة',
  'landing.enterVideo': 'الدخول إلى بث الفيديو',
  'landing.enterAudio': 'الدخول بالصوت فقط',
  'landing.audioHint': 'وضع الصوت فقط يوفّر البيانات ومناسب للشبكات البطيئة',
  'landing.previewPlayer': 'معاينة: المشغّل المباشر',
  'landing.previewChat': 'معاينة: الدردشة المباشرة',
  'landing.listenNow': 'استمع الآن',
  'landing.joinChat': 'انضم إلى الدردشة',
  'landing.admin': 'دخول المديرين',

  // survey
  'survey.title': 'استبيان قصير',
  'survey.q1': 'ما هو نوع الموسيقى المفضّل لديك؟',
  'survey.q2': 'هل هناك ما تودّ تحسينه أو سماعه؟',
  'survey.hint': 'ملاحظاتك…',
  'survey.pick': 'اختر نوع الموسيقى قبل الإرسال',
  'survey.submit': 'إرسال الاستبيان',
  'survey.thanks': 'شكراً على ملاحظاتك!',
  'survey.thanksBody': 'إجاباتك تساعدنا على تحسين المحطة.',
  'survey.again': 'ملء استبيان آخر',
  'survey.style.pop': 'بوب',
  'survey.style.rock': 'روك',
  'survey.style.mizrahi': 'شرقي',
  'survey.style.arabic': 'موسيقى عربية',
  'survey.style.electronic': 'إلكترونية',
  'survey.style.talk': 'برامج حوارية',

  // admin login
  'admin.login.title': 'دخول المديرين',
  'admin.login.username': 'اسم المستخدم',
  'admin.login.password': 'كلمة المرور',
  'admin.login.submit': 'تسجيل الدخول',
  'admin.login.error': 'اسم المستخدم أو كلمة المرور غير صحيحة',
  'admin.login.demoTitle': 'بيانات تجريبية',
  'admin.login.demoPrimary': 'المدير الرئيسي: admin / admin123',
  'admin.login.demoSecondary':
      'مدير ثانوي: moderator / mod123 (صلاحيات محدودة)',
  'admin.login.demoNote':
      'للعرض التجريبي فقط – استبدلها بمصادقة حقيقية قبل النشر.',

  // admin general
  'admin.title': 'لوحة الإدارة',
  'admin.logout': 'تسجيل الخروج',
  'admin.noPermission': 'ليست لديك صلاحية لهذا القسم. تواصل مع المدير الرئيسي.',
  'admin.you': 'أنت',
  'admin.role.primary': 'مدير رئيسي',
  'admin.role.secondary': 'مدير ثانوي',
  'admin.tab.listeners': 'المستمعون والإشراف',
  'admin.tab.stations': 'المحطات',
  'admin.tab.admins': 'المديرون',
  'admin.tab.settings': 'الإعدادات',
  'admin.kpi.roster': '{n} مستمعين في القائمة',
  'admin.kpi.blocked': '{n} محظورون',

  // admin listeners & moderation
  'admin.listeners.title': 'المستمعون المباشرون',
  'admin.joinedAt': 'انضم الساعة {time}',
  'admin.legend.full':
      'الحظر من التطبيق: لا يستطيع المستمع الدخول أو الاستماع أو رؤية أي شيء.',
  'admin.legend.chat':
      'الحظر من الدردشة: يستمر المستمع في سماع الراديو لكنه لا يرى الرسائل ولا يرسلها.',
  'status.active': 'نشط',
  'status.offline': 'غير متصل',
  'status.chatBlocked': 'محظور من الدردشة',
  'status.appBlocked': 'محظور من التطبيق',
  'action.blockApp': 'حظر من التطبيق',
  'action.blockChat': 'حظر من الدردشة',
  'action.unblockApp': 'إلغاء الحظر (التطبيق)',
  'action.unblockChat': 'إلغاء الحظر (الدردشة)',
  'admin.chatlog.title': 'سجل الإشراف على الدردشة',
  'admin.chatlog.empty': 'لا توجد رسائل لعرضها',
  'admin.filter.all': 'الكل',
  'admin.filter.ai': 'ردود الذكاء الاصطناعي',
  'admin.filter.listeners': 'المستمعون',
  'admin.msg.delete': 'حذف الرسالة',
  'admin.msg.deleted': 'محذوفة',

  // AI auto-reply + admin presence
  'admin.ai.toggle': 'الرد التلقائي بالذكاء الاصطناعي',
  'admin.ai.toggleHint':
      'عندما يكون المدير غير متصل، يردّ مساعد ذكي على المستمعين بنفس اللغة التي كتبوا بها.',
  'admin.ai.active': 'الذكاء الاصطناعي يردّ على المستمعين الآن',
  'admin.ai.inactive': 'الذكاء الاصطناعي لا يردّ حالياً',
  'admin.presence.online': 'المدير متصل',
  'admin.presence.offline': 'المدير غير متصل',
  'admin.presence.hint':
      'عندما يكون المدير غير متصل والرد التلقائي مفعّل – يردّ الذكاء الاصطناعي في الدردشة.',

  // admin stations
  'admin.stations.title': 'إدارة المحطات',
  'admin.stations.add': 'إضافة محطة',
  'admin.stations.edit': 'تعديل المحطة',
  'admin.stations.name': 'اسم المحطة',
  'admin.stations.audioUrl': 'رابط بث الصوت',
  'admin.stations.videoUrl': 'رابط بث الفيديو',
  'admin.stations.videoHint':
      'إن تُرك فارغاً – تعرض صفحة الفيديو استوديو مباشراً ويُشغَّل الصوت.',
  'admin.stations.noVideo': 'بدون فيديو',
  'admin.stations.logoUrl': 'رابط الشعار',
  'admin.stations.genre': 'النوع',
  'admin.stations.active': 'محطة نشطة',
  'admin.stations.inactive': 'غير نشطة',
  'admin.stations.urlError': 'أدخل رابطاً صحيحاً (http/https)',
  'admin.stations.removeTitle': 'حذف المحطة',
  'admin.stations.removeBody': 'هل تريد حذف المحطة “{name}”؟',
  'admin.stations.lastOne': 'لا يمكن حذف المحطة الأخيرة',

  // admin admins
  'admin.admins.title': 'إدارة المديرين',
  'admin.admins.add': 'إضافة مدير ثانوي',
  'admin.admins.email': 'البريد الإلكتروني',
  'admin.admins.remove': 'إزالة المدير',
  'admin.admins.permissions': 'الصلاحيات',
  'admin.admins.primaryOnly': 'المدير الرئيسي فقط يمكنه إدارة المديرين.',
  'admin.admins.addError':
      'تعذّرت الإضافة – تأكد أن اسم المستخدم فريد وأنك أدخلت كلمة مرور.',
  'admin.perm.stations': 'إدارة المحطات',
  'admin.perm.chat': 'الإشراف على الدردشة',
  'admin.perm.settings': 'إدارة الإعدادات',

  // admin settings
  'admin.settings.title': 'إعدادات التطبيق',
  'admin.settings.brand': 'اسم المحطة / العلامة',
  'admin.settings.primary': 'اللون الأساسي',
  'admin.settings.accent': 'اللون الثانوي',
  'admin.settings.preview': 'معاينة مباشرة',
  'admin.settings.previewPrimary': 'أساسي',
  'admin.settings.previewAccent': 'ثانوي',
  'admin.settings.previewMsg': 'محطة رائعة! 🎶',
  'admin.settings.save': 'حفظ الإعدادات',
  'admin.settings.saved': 'تم حفظ الإعدادات',
  'admin.settings.aiTitle': 'ربط الذكاء الاصطناعي (اختياري)',
  'admin.settings.aiHint':
      'بدون إعداد يعمل ردّ مدمج فوراً دون مفتاح. لربط نموذج خارجي أدخل رابطاً متوافقاً مع OpenAI/xAI ومفتاحاً.',
  'admin.settings.aiEndpoint': 'رابط الـ API',
  'admin.settings.aiModel': 'النموذج',
  'admin.settings.aiKey': 'مفتاح الـ API',
};
