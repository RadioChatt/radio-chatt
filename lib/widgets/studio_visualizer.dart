import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Animated equalizer bars. Used by the audio page, the landing preview and
/// the live-studio fallback of the video page.
class StudioVisualizer extends StatefulWidget {
  const StudioVisualizer(
      {super.key, required this.active, this.height = 90, this.bars = 32});

  final bool active;
  final double height;
  final int bars;

  @override
  State<StudioVisualizer> createState() => _StudioVisualizerState();
}

class _StudioVisualizerState extends State<StudioVisualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 4))
        ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(
          painter: _BarsPainter(
              t: _c.value,
              active: widget.active,
              bars: widget.bars,
              a: cs.primary,
              b: cs.secondary),
        ),
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter(
      {required this.t,
      required this.active,
      required this.bars,
      required this.a,
      required this.b});

  final double t;
  final bool active;
  final int bars;
  final Color a;
  final Color b;

  @override
  void paint(Canvas canvas, Size size) {
    final gap = 4.0;
    final w = (size.width - gap * (bars - 1)) / bars;
    for (var i = 0; i < bars; i++) {
      final phase = t * math.pi * 2;
      final wave = (math.sin(phase * 2 + i * 0.55) * 0.5 + 0.5) *
          (math.cos(phase * 3 - i * 0.31) * 0.3 + 0.7);
      final level = active ? 0.12 + 0.88 * wave : 0.06;
      final h = size.height * level;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(i * (w + gap), size.height - h, w, h),
        const Radius.circular(3),
      );
      final paint = Paint()
        ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [a, b]).createShader(rect.outerRect);
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BarsPainter old) =>
      old.t != t || old.active != active;
}

/// Dark "live studio" backdrop shown on the video page when a station has no
/// video stream (or the stream failed): on-air light, glow and visualizer.
class LiveStudioBackdrop extends StatelessWidget {
  const LiveStudioBackdrop(
      {super.key,
      required this.active,
      required this.label,
      required this.onAirLabel});

  final bool active;
  final String label;
  final String onAirLabel;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -0.5),
          radius: 1.1,
          colors: [cs.primary.withAlpha(90), AppTheme.background],
        ),
      ),
      child: Stack(
        children: [
          Align(
            alignment: const Alignment(0, -0.35),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: active ? const Color(0xFFE5384A) : Colors.white24,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(onAirLabel,
                      style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.4,
                          fontSize: 12)),
                ),
                const SizedBox(height: 10),
                Text(label,
                    style:
                        const TextStyle(color: Colors.white60, fontSize: 13)),
              ],
            ),
          ),
          Align(
            alignment: const Alignment(0, 0.15),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: StudioVisualizer(active: active, height: 110, bars: 36),
            ),
          ),
        ],
      ),
    );
  }
}
