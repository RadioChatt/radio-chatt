import 'strings_ar.dart';
import 'strings_en.dart';
import 'strings_he.dart';

/// Lightweight in-app localization (he / ar / en). Hebrew is the default.
/// The Material/Cupertino widgets are localized through flutter_localizations
/// (see main.dart); app strings live in strings_*.dart.
class AppStrings {
  AppStrings._();

  static const List<String> supported = ['he', 'ar', 'en'];

  static const Map<String, Map<String, String>> _data = {
    'he': stringsHe,
    'ar': stringsAr,
    'en': stringsEn,
  };

  /// Native names for the language switcher.
  static String languageName(String code) {
    switch (code) {
      case 'he':
        return 'עברית';
      case 'ar':
        return 'العربية';
      default:
        return 'English';
    }
  }

  static bool isRtl(String code) => code == 'he' || code == 'ar';

  static Map<String, String> table(String code) => _data[code] ?? stringsHe;

  /// Looks up [key] (falls back to English, then to the key itself).
  /// {placeholders} are replaced from [args].
  static String get(String code, String key, {Map<String, String>? args}) {
    var text = _data[code]?[key] ?? stringsEn[key] ?? key;
    if (args != null) {
      args.forEach((k, v) => text = text.replaceAll('{' + k + '}', v));
    }
    return text;
  }
}
