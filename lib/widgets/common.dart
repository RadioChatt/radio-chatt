import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Rounded dark card used across the app.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    // Material (not a bare DecoratedBox) so ListTile/Switch ink renders correctly.
    return Material(
      color: color ?? AppTheme.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: borderColor ?? AppTheme.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Station logo with a graceful fallback (initial letter / radio icon).
class LogoAvatar extends StatelessWidget {
  const LogoAvatar(
      {super.key, required this.logoUrl, required this.name, this.size = 44});

  final String logoUrl;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
            colors: [primary, Theme.of(context).colorScheme.secondary]),
      ),
      child: name.isEmpty
          ? Icon(Icons.radio, size: size * 0.5, color: Colors.white)
          : Text(
              name.characters.first.toUpperCase(),
              style: TextStyle(
                  fontSize: size * 0.42,
                  fontWeight: FontWeight.w800,
                  color: Colors.white),
            ),
    );
    if (logoUrl.trim().isEmpty) return fallback;
    return ClipOval(
      child: Image.network(
        logoUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : fallback,
      ),
    );
  }
}

/// Small colored status pill.
class StatusPill extends StatelessWidget {
  const StatusPill(
      {super.key, required this.label, required this.color, this.icon});

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(36),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withAlpha(120)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

/// Subtle "AI" badge shown on AI-generated chat replies.
class AiBadge extends StatelessWidget {
  const AiBadge({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.secondary;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 4 : 6, vertical: 1),
      decoration: BoxDecoration(
        color: accent.withAlpha(40),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: accent.withAlpha(140), width: 0.8),
      ),
      child: Text(
        'AI',
        style: TextStyle(
            color: accent,
            fontSize: compact ? 9 : 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6),
      ),
    );
  }
}
