import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'l10n/app_strings.dart';
import 'models/app_settings.dart';
import 'screens/landing_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider<AppState>(
      // To use a real chat/presence backend: AppState(backend: MyBackend())
      create: (_) => AppState()..init(),
      child: const RadioChatApp(),
    ),
  );
}

class RadioChatApp extends StatelessWidget {
  const RadioChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<AppState, (String, AppSettings)>(
      selector: (_, s) => (s.localeCode, s.settings),
      builder: (context, data, _) {
        final (code, settings) = data;
        return MaterialApp(
          title: "רדיו צ'אט / Radio Chat",
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(settings, code),
          darkTheme: AppTheme.build(settings, code),
          themeMode: ThemeMode.dark,
          locale: Locale(code),
          supportedLocales: [for (final c in AppStrings.supported) Locale(c)],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          // Explicit RTL mirroring for he/ar, LTR for en.
          builder: (context, child) => Directionality(
            textDirection: context.read<AppState>().textDirection,
            child: child ?? const SizedBox.shrink(),
          ),
          home: const LandingScreen(),
        );
      },
    );
  }
}
