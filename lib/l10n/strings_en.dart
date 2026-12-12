// English (LTR).
const Map<String, String> stringsEn = {
  // common
  'common.back': 'Back',
  'common.cancel': 'Cancel',
  'common.delete': 'Delete',
  'common.edit': 'Edit',
  'common.optional': 'optional',
  'common.required': 'Required',
  'common.save': 'Save',
  'badge.listeners': 'listening now',

  // modes / player
  'mode.video': 'Video',
  'mode.audio': 'Audio only',
  'audio.dataSaver': 'Audio-only mode – saves data',
  'player.live': 'LIVE',
  'player.paused': 'Paused',
  'player.loading': 'Connecting…',
  'player.error':
      'Cannot play the stream right now. Try again or switch station.',
  'player.volume': 'Volume',
  'station.all': 'All stations',
  'station.hasVideo': 'includes video',
  'video.onAir': 'ON AIR',
  'video.noStream':
      'No video stream for this station – playing audio from the live studio',
  'video.failed':
      'Video stream unavailable – falling back to audio from the live studio',

  // chat
  'chat.hint': 'Write a message…',
  'chat.send': 'Send',
  'chat.blocked':
      'You are blocked from the chat. Radio keeps playing as usual.',

  // blocked screen
  'blocked.title': 'Access to the app is blocked',
  'blocked.body':
      'The administrator has blocked your access to the app and the stream. If you think this is a mistake, contact the station manager.',

  // landing
  'landing.tagline':
      'Live radio with a real-time chat – in video or audio-only. Join the listeners, let the music play and talk in the chat.',
  'landing.feat.dark': 'Dark design',
  'landing.feat.langs': 'עברית · العربية · English',
  'landing.feat.chat': 'Live chat',
  'landing.enterVideo': 'Enter the video stream',
  'landing.enterAudio': 'Enter audio-only',
  'landing.audioHint': 'Audio-only saves data and suits slow connections',
  'landing.previewPlayer': 'Preview: the live player',
  'landing.previewChat': 'Preview: the live chat',
  'landing.listenNow': 'Listen now',
  'landing.joinChat': 'Join the chat',
  'landing.admin': 'Admin login',

  // survey
  'survey.title': 'Quick survey',
  'survey.q1': 'Which music style do you like most?',
  'survey.q2': 'Anything you would like us to improve or play?',
  'survey.hint': 'Your feedback…',
  'survey.pick': 'Pick a music style before submitting',
  'survey.submit': 'Submit survey',
  'survey.thanks': 'Thanks for your feedback!',
  'survey.thanksBody': 'Your answers help us improve the station.',
  'survey.again': 'Fill in another survey',
  'survey.style.pop': 'Pop',
  'survey.style.rock': 'Rock',
  'survey.style.mizrahi': 'Mizrahi',
  'survey.style.arabic': 'Arabic music',
  'survey.style.electronic': 'Electronic',
  'survey.style.talk': 'Talk shows',

  // admin login
  'admin.login.title': 'Admin login',
  'admin.login.username': 'Username',
  'admin.login.password': 'Password',
  'admin.login.submit': 'Log in',
  'admin.login.error': 'Wrong username or password',
  'admin.login.demoTitle': 'Demo credentials',
  'admin.login.demoPrimary': 'Primary admin: admin / admin123',
  'admin.login.demoSecondary':
      'Secondary admin: moderator / mod123 (limited permissions)',
  'admin.login.demoNote':
      'For demo only – replace with real authentication before going live.',

  // admin general
  'admin.title': 'Admin dashboard',
  'admin.logout': 'Log out',
  'admin.noPermission':
      'You do not have permission for this area. Ask the primary admin.',
  'admin.you': 'you',
  'admin.role.primary': 'Primary admin',
  'admin.role.secondary': 'Secondary admin',
  'admin.tab.listeners': 'Listeners & moderation',
  'admin.tab.stations': 'Stations',
  'admin.tab.admins': 'Admins',
  'admin.tab.settings': 'Settings',
  'admin.kpi.roster': '{n} listeners on the roster',
  'admin.kpi.blocked': '{n} blocked',

  // admin listeners & moderation
  'admin.listeners.title': 'Live listeners',
  'admin.joinedAt': 'Joined at {time}',
  'admin.legend.full':
      'Block from app: the listener cannot enter, listen or see anything.',
  'admin.legend.chat':
      'Block from chat: the listener keeps hearing the radio, but cannot see or send chat messages.',
  'status.active': 'Active',
  'status.offline': 'Offline',
  'status.chatBlocked': 'Chat-blocked',
  'status.appBlocked': 'App-blocked',
  'action.blockApp': 'Block from app',
  'action.blockChat': 'Block from chat',
  'action.unblockApp': 'Unblock (app)',
  'action.unblockChat': 'Unblock (chat)',
  'admin.chatlog.title': 'Chat moderation log',
  'admin.chatlog.empty': 'No messages to show',
  'admin.filter.all': 'All',
  'admin.filter.ai': 'AI replies',
  'admin.filter.listeners': 'Listeners',
  'admin.msg.delete': 'Delete message',
  'admin.msg.deleted': 'Deleted',

  // AI auto-reply + admin presence
  'admin.ai.toggle': 'AI Auto-Reply',
  'admin.ai.toggleHint':
      'While the admin is offline, an AI assistant answers listeners in the language they wrote in.',
  'admin.ai.active': 'AI is answering listeners now',
  'admin.ai.inactive': 'AI is not answering right now',
  'admin.presence.online': 'Admin online',
  'admin.presence.offline': 'Admin offline',
  'admin.presence.hint':
      'When the admin is offline and auto-reply is on, the AI answers in the chat.',

  // admin stations
  'admin.stations.title': 'Manage stations',
  'admin.stations.add': 'Add station',
  'admin.stations.edit': 'Edit station',
  'admin.stations.name': 'Station name',
  'admin.stations.audioUrl': 'Audio stream URL',
  'admin.stations.videoUrl': 'Video stream URL',
  'admin.stations.videoHint':
      'If empty, the video page shows a live studio and plays the audio.',
  'admin.stations.noVideo': 'no video',
  'admin.stations.logoUrl': 'Logo URL',
  'admin.stations.genre': 'Genre',
  'admin.stations.active': 'Active station',
  'admin.stations.inactive': 'Inactive',
  'admin.stations.urlError': 'Enter a valid URL (http/https)',
  'admin.stations.removeTitle': 'Delete station',
  'admin.stations.removeBody': 'Delete the station “{name}”?',
  'admin.stations.lastOne': 'The last station cannot be deleted',

  // admin admins
  'admin.admins.title': 'Manage admins',
  'admin.admins.add': 'Add secondary admin',
  'admin.admins.email': 'Email',
  'admin.admins.remove': 'Remove admin',
  'admin.admins.permissions': 'Permissions',
  'admin.admins.primaryOnly': 'Only the primary admin can manage admins.',
  'admin.admins.addError':
      'Could not add – check the username is unique and a password is set.',
  'admin.perm.stations': 'Manage stations',
  'admin.perm.chat': 'Moderate chat',
  'admin.perm.settings': 'Manage settings',

  // admin settings
  'admin.settings.title': 'App settings',
  'admin.settings.brand': 'Station / brand name',
  'admin.settings.primary': 'Primary color',
  'admin.settings.accent': 'Accent color',
  'admin.settings.preview': 'Live preview',
  'admin.settings.previewPrimary': 'Primary',
  'admin.settings.previewAccent': 'Accent',
  'admin.settings.previewMsg': 'What a great station! 🎶',
  'admin.settings.save': 'Save settings',
  'admin.settings.saved': 'Settings saved',
  'admin.settings.aiTitle': 'AI connection (optional)',
  'admin.settings.aiHint':
      'With no setup, a built-in responder works instantly without a key. To use an external model enter an OpenAI/xAI-compatible endpoint and key.',
  'admin.settings.aiEndpoint': 'API endpoint',
  'admin.settings.aiModel': 'Model',
  'admin.settings.aiKey': 'API key',
};
