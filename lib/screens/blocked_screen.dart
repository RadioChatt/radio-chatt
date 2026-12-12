import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../widgets/language_switcher.dart';

/// Full-screen notice for listeners blocked from the whole app.
class BlockedScreen extends StatelessWidget {
  const BlockedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final red = Theme.of(context).colorScheme.error;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: LanguageSwitcher(compact: true)),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: red.withAlpha(36),
                      border: Border.all(color: red.withAlpha(120), width: 2)),
                  child: Icon(Icons.block_rounded, size: 64, color: red),
                ),
                const SizedBox(height: 24),
                Text(context.t('blocked.title'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Text(context.t('blocked.body'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, height: 1.5)),
                const SizedBox(height: 28),
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: Text(context.t('common.back')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
