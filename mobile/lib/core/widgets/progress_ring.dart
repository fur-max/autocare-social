import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/tokens.dart';

/// Circular gauge that animates from 0 to [value] (0..1).
class ProgressRing extends StatelessWidget {
  const ProgressRing({super.key, required this.value, required this.color, this.size = 76, this.stroke = 7, this.child});
  final double? value;
  final Color color;
  final double size;
  final double stroke;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final track = context.colors.surfaceSunken;
    return SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: (value ?? 0).clamp(0, 1)),
        duration: context.reduceMotion ? Duration.zero : Motion.count,
        curve: Motion.emphasized,
        builder: (_, v, child) => CustomPaint(painter: _RingPainter(v, color, track, stroke, value == null), child: Center(child: child)),
        child: child,
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.color, this.track, this.stroke, this.empty);
  final double value;
  final Color color;
  final Color track;
  final double stroke;
  final bool empty;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    final base = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, -math.pi / 2, 2 * math.pi, false, base);
    if (empty || value <= 0) return;
    canvas.drawArc(r, -math.pi / 2, 2 * math.pi * value, false, base..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.value != value || o.color != color || o.track != track;
}

/// Thin horizontal progress bar for interval usage (0..1, overflow shown in danger colour).
class IntervalBar extends StatelessWidget {
  const IntervalBar({super.key, required this.progress, required this.color, this.height = 6});
  final double? progress;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        child: Stack(children: [
          Positioned.fill(child: ColoredBox(color: c.surfaceSunken)),
          if (progress != null)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress!.clamp(0.0, 1.0)),
              duration: context.reduceMotion ? Duration.zero : Motion.slow,
              curve: Motion.emphasized,
              builder: (_, v, __) => FractionallySizedBox(widthFactor: v, child: ColoredBox(color: color)),
            ),
        ]),
      ),
    );
  }
}
