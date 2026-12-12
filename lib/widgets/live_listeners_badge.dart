import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../state/app_state.dart';

/// Real-time "connected listeners" counter (landing page, players, admin).
class LiveListenersBadge extends StatelessWidget {
  const LiveListenersBadge({super.key, this.large = false});

  final bool large;

  @override
  Widget build(BuildContext context) {
    final count = context.select<AppState, int>((s) => s.listenerCount);
    final code = context.select<AppState, String>((s) => s.localeCode);
    final label = context.t('badge.listeners');
    final formatted = NumberFormat.decimalPattern(code).format(count);
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: large ? 16 : 10, vertical: large ? 10 : 6),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(120),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _PulseDot(),
          SizedBox(width: large ? 10 : 6),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, anim) =>
                FadeTransition(opacity: anim, child: child),
            child: Text(
              formatted,
              key: ValueKey<int>(count),
              style: TextStyle(
                  fontWeight: FontWeight.w800, fontSize: large ? 20 : 14),
            ),
          ),
          SizedBox(width: large ? 8 : 5),
          Text(label,
              style:
                  TextStyle(fontSize: large ? 14 : 12, color: Colors.white70)),
        ],
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  const _PulseDot();

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(
          color: const Color(0xFFFF4D5E),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
                color: const Color(0xFFFF4D5E)
                    .withAlpha((90 + 120 * _c.value).round()),
                blurRadius: 4 + 6 * _c.value)
          ],
        ),
      ),
    );
  }
}
