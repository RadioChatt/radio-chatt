import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// Horizontal station strip + "all stations" bottom sheet.
/// Shared by the Video and Audio-only pages.
class StationSwitcher extends StatelessWidget {
  const StationSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final stations = app.activeStations;
    final primary = Theme.of(context).colorScheme.primary;
    return SizedBox(
      height: 64,
      child: Row(
        children: [
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: stations.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final s = stations[i];
                final selected = s.id == app.currentStation.id;
                return GestureDetector(
                  onTap: () => app.selectStation(s.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected
                          ? primary.withAlpha(70)
                          : Colors.black.withAlpha(120),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: selected ? primary : Colors.white24,
                          width: selected ? 1.6 : 1),
                    ),
                    child: Row(
                      children: [
                        LogoAvatar(logoUrl: s.logoUrl, name: s.name, size: 38),
                        const SizedBox(width: 8),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 13)),
                            if (s.genre.isNotEmpty)
                              Text(s.genre,
                                  style: const TextStyle(
                                      fontSize: 11, color: Colors.white60)),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          IconButton(
            tooltip: context.t('station.all'),
            onPressed: () => showStationSheet(context),
            icon: const Icon(Icons.queue_music_rounded),
          ),
        ],
      ),
    );
  }
}

Future<void> showStationSheet(BuildContext context) {
  final app = context.read<AppState>();
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppTheme.card,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
    builder: (sheetContext) {
      return Directionality(
        textDirection: app.textDirection,
        child: SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(12),
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(app.t('station.all'),
                    style: Theme.of(sheetContext).textTheme.titleMedium),
              ),
              for (final s in app.activeStations)
                ListTile(
                  leading: LogoAvatar(logoUrl: s.logoUrl, name: s.name),
                  title: Text(s.name),
                  subtitle: Text(s.genre +
                      (s.hasVideo ? '  •  ' + app.t('station.hasVideo') : '')),
                  trailing: s.id == app.currentStation.id
                      ? const Icon(Icons.graphic_eq_rounded)
                      : null,
                  onTap: () {
                    app.selectStation(s.id);
                    Navigator.pop(sheetContext);
                  },
                ),
            ],
          ),
        ),
      );
    },
  );
}
