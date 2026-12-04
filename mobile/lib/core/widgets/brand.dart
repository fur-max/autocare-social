import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// AutoCare Social mark: a road arc that closes into a circle (care / continuity) with a
/// node on it (connection to other drivers). Drawn in code so it stays crisp at any size.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 48, this.color, this.accent});
  final double size;
  final Color? color;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.onSurface;
    final a = accent ?? Theme.of(context).colorScheme.primary;
    return SizedBox.square(dimension: size, child: CustomPaint(painter: _LogoPainter(c, a)));
  }
}

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.color, this.accent);
  final Color color;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final center = Offset(s / 2, s / 2);
    final stroke = s * 0.11;
    final r = s / 2 - stroke / 2;
    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    // Open ring (≈ 300°) — the gap reads as a road entering the circle.
    canvas.drawArc(Rect.fromCircle(center: center, radius: r), math.pi * 0.62, math.pi * 1.62, false, arc);
    // Inner chevron: stylised car roofline.
    final path = Path()
      ..moveTo(s * 0.27, s * 0.60)
      ..lineTo(s * 0.40, s * 0.42)
      ..lineTo(s * 0.62, s * 0.42)
      ..lineTo(s * 0.73, s * 0.60);
    canvas.drawPath(path, arc..strokeWidth = stroke * 0.85);
    // Accent node where the road meets the ring.
    const nodeAngle = math.pi * 0.62;
    final node = center + Offset(math.cos(nodeAngle) * r, math.sin(nodeAngle) * r);
    canvas.drawCircle(node, stroke * 0.95, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.color != color || old.accent != accent;
}

/// Original side-profile car illustration used when a vehicle has no photo. Tinted with the
/// vehicle colour; no third-party artwork or brand shapes are used.
class CarIllustration extends StatelessWidget {
  const CarIllustration({super.key, required this.tint, this.bodyStyle = 'hatchback'});
  final Color tint;
  final String bodyStyle;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AspectRatio(aspectRatio: 2.3, child: CustomPaint(painter: _CarPainter(tint, dark, bodyStyle)));
  }
}

class _CarPainter extends CustomPainter {
  _CarPainter(this.tint, this.dark, this.bodyStyle);
  final Color tint;
  final bool dark;
  final String bodyStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final ground = h * 0.84;
    final suv = bodyStyle == 'suv';
    final sedan = bodyStyle == 'sedan';

    // Soft ground shadow.
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.5, ground + h * 0.03), width: w * 0.86, height: h * 0.07),
      Paint()
        ..color = Colors.black.withValues(alpha: dark ? 0.55 : 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    final roofTop = suv ? h * 0.20 : h * 0.26;
    final beltLine = suv ? h * 0.50 : h * 0.53;
    final body = Path()
      ..moveTo(w * 0.05, ground - h * 0.10)
      ..quadraticBezierTo(w * 0.04, beltLine + h * 0.02, w * 0.12, beltLine - h * 0.02)
      ..lineTo(w * 0.27, beltLine - h * 0.06)
      ..quadraticBezierTo(w * 0.36, roofTop + h * 0.02, w * 0.46, roofTop)
      ..lineTo(sedan ? w * 0.66 : w * 0.72, roofTop + h * 0.01)
      ..quadraticBezierTo(sedan ? w * 0.76 : w * 0.82, roofTop + h * 0.06, sedan ? w * 0.80 : w * 0.88, beltLine - h * 0.05)
      ..lineTo(w * 0.93, beltLine)
      ..quadraticBezierTo(w * 0.97, beltLine + h * 0.06, w * 0.96, ground - h * 0.10)
      ..lineTo(w * 0.05, ground - h * 0.10)
      ..close();

    final hsl = HSLColor.fromColor(tint);
    final top = hsl.withLightness((hsl.lightness + 0.12).clamp(0.0, 1.0)).toColor();
    final bottom = hsl.withLightness((hsl.lightness - 0.12).clamp(0.0, 1.0)).toColor();
    canvas.drawPath(
      body,
      Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [top, tint, bottom]).createShader(Rect.fromLTWH(0, roofTop, w, ground - roofTop)),
    );

    // Glasshouse.
    final glass = Path()
      ..moveTo(w * 0.31, beltLine - h * 0.07)
      ..quadraticBezierTo(w * 0.38, roofTop + h * 0.06, w * 0.47, roofTop + h * 0.05)
      ..lineTo(sedan ? w * 0.64 : w * 0.70, roofTop + h * 0.06)
      ..quadraticBezierTo(sedan ? w * 0.72 : w * 0.78, roofTop + h * 0.09, sedan ? w * 0.75 : w * 0.82, beltLine - h * 0.07)
      ..close();
    canvas.drawPath(glass, Paint()..color = (dark ? const Color(0xFF0B1220) : const Color(0xFF1E293B)).withValues(alpha: 0.92));
    // B-pillar.
    canvas.drawRect(Rect.fromLTWH(w * 0.555, roofTop + h * 0.05, w * 0.018, beltLine - roofTop - h * 0.12), Paint()..color = tint.withValues(alpha: 0.9));
    // Reflection line.
    canvas.drawLine(Offset(w * 0.14, beltLine + h * 0.04), Offset(w * 0.9, beltLine + h * 0.05), Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..strokeWidth = h * 0.012);
    // Lights.
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.905, beltLine + h * 0.03, w * 0.05, h * 0.04), Radius.circular(h * 0.02)), Paint()..color = const Color(0xFFF8FAFC));
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.05, beltLine + h * 0.04, w * 0.035, h * 0.04), Radius.circular(h * 0.02)), Paint()..color = const Color(0xFFDC2626));

    // Wheels.
    for (final x in [w * 0.24, w * 0.77]) {
      final c = Offset(x, ground - h * 0.10);
      final r = h * 0.13;
      canvas.drawCircle(c, r * 1.12, Paint()..color = dark ? const Color(0xFF0B0F14) : const Color(0xFFE5E7EB));
      canvas.drawCircle(c, r, Paint()..color = const Color(0xFF111827));
      canvas.drawCircle(c, r * 0.62, Paint()..color = const Color(0xFF9CA3AF));
      canvas.drawCircle(c, r * 0.18, Paint()..color = const Color(0xFF374151));
      final spoke = Paint()
        ..color = const Color(0xFF6B7280)
        ..strokeWidth = r * 0.12
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 5; i++) {
        final a = i * 2 * math.pi / 5;
        canvas.drawLine(c + Offset(math.cos(a), math.sin(a)) * r * 0.2, c + Offset(math.cos(a), math.sin(a)) * r * 0.58, spoke);
      }
    }
  }

  @override
  bool shouldRepaint(_CarPainter old) => old.tint != tint || old.dark != dark || old.bodyStyle != bodyStyle;
}
