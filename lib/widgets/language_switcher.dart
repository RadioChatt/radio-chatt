import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

/// Runtime language switcher: עברית / العربية / English.
class LanguageSwitcher extends StatelessWidget {
  const LanguageSwitcher({super.key, this.compact = false});

  /// compact: a small popup button (top bars). Otherwise a segmented row.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final current = context.select<AppState, String>((s) => s.localeCode);
    final app = context.read<AppState>();
    if (compact) {
      return PopupMenuButton<String>(
        tooltip: 'Language',
        color: AppTheme.cardAlt,
        onSelected: app.setLocale,
        itemBuilder: (_) => [
          for (final code in AppStrings.supported)
            PopupMenuItem<String>(
              value: code,
              child: Row(
                children: [
                  Icon(
                      code == current
                          ? Icons.check_circle
                          : Icons.circle_outlined,
                      size: 18),
                  const SizedBox(width: 8),
                  Text(AppStrings.languageName(code)),
                ],
              ),
            ),
        ],
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black.withAlpha(120),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.language, size: 16),
              const SizedBox(width: 4),
              Text(AppStrings.languageName(current),
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final code in AppStrings.supported)
          ChoiceChip(
            label: Text(AppStrings.languageName(code)),
            selected: code == current,
            onSelected: (_) => app.setLocale(code),
          ),
      ],
    );
  }
}
