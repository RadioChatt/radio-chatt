import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import 'app_strings.dart';

/// Use inside build(): context.t('key'). Rebuilds only when the language changes.
extension AppL10n on BuildContext {
  String t(String key, {Map<String, String>? args}) {
    final code = select<AppState, String>((s) => s.localeCode);
    return AppStrings.get(code, key, args: args);
  }
}
