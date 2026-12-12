import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/app_settings.dart';

/// Dark theme. Primary/accent colors come from the Admin > Settings tab.
class AppTheme {
  AppTheme._();

  static const Color background = Color(0xFF0B0E14);
  static const Color card = Color(0xFF141923);
  static const Color cardAlt = Color(0xFF1B2230);
  static const Color border = Color(0xFF242C3D);
  static const Color muted = Color(0xFF9AA4B8);

  static ThemeData build(AppSettings settings, String localeCode) {
    final primary = Color(settings.primaryColorValue);
    final accent = Color(settings.accentColorValue);
    final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);
    final plain = base.textTheme
        .apply(bodyColor: Colors.white, displayColor: Colors.white);
    // Heebo covers Hebrew + Latin, Cairo covers Arabic + Latin.
    final textTheme = localeCode == 'ar'
        ? GoogleFonts.cairoTextTheme(plain)
        : GoogleFonts.heeboTextTheme(plain);

    return base.copyWith(
      scaffoldBackgroundColor: background,
      cardColor: card,
      dividerColor: border,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      colorScheme: ColorScheme.dark(
        primary: primary,
        onPrimary: onColor(primary),
        secondary: accent,
        onSecondary: onColor(accent),
        surface: card,
        onSurface: Colors.white,
        error: const Color(0xFFFF5C6C),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle:
            textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardAlt,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: border)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: primary, width: 1.5)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(color: muted),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primary,
        thumbColor: accent,
        inactiveTrackColor: border,
        overlayColor: primary.withAlpha(40),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: cardAlt,
        contentTextStyle: textTheme.bodyMedium,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Readable foreground for a given background color.
  static Color onColor(Color c) =>
      c.computeLuminance() > 0.5 ? Colors.black : Colors.white;
}
