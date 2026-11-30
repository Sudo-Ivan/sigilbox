import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:sigilbox/ui/palette.dart';

class SigilArt extends StatelessWidget {
  const SigilArt({super.key, this.size = 160, this.glow = true});

  final double size;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: SigilPainter(
          glow: glow,
          accent: context.palette.accent,
          glowAlpha: context.palette.glowAlpha,
        ),
      ),
    );
  }
}

class SigilPainter extends CustomPainter {
  SigilPainter({
    required this.glow,
    required this.accent,
    this.glowAlpha = 0.09,
  });

  final bool glow;
  final Color accent;
  final double glowAlpha;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final unit = size.shortestSide / 2;
    if (glow) {
      final glowPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            accent.withValues(alpha: glowAlpha),
            accent.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: unit));
      canvas.drawCircle(center, unit, glowPaint);
    }
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = accent.withValues(alpha: 0.55);
    final faint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = accent.withValues(alpha: 0.28);
    canvas.drawCircle(center, unit * 0.62, line);
    canvas.drawCircle(center, unit * 0.82, faint);
    for (var i = 0; i < 6; i++) {
      final angle = i * math.pi / 3 - math.pi / 2;
      final outer =
          center + Offset(math.cos(angle), math.sin(angle)) * unit * 0.82;
      final inner =
          center + Offset(math.cos(angle), math.sin(angle)) * unit * 0.62;
      canvas.drawLine(inner, outer, faint);
    }
    final key = Path()
      ..addArc(
        Rect.fromCircle(
          center: center + Offset(0, -unit * 0.14),
          radius: unit * 0.17,
        ),
        math.pi * 0.85,
        math.pi * 1.3,
      )
      ..moveTo(center.dx - unit * 0.11, center.dy + unit * 0.02)
      ..lineTo(center.dx - unit * 0.11, center.dy + unit * 0.3)
      ..lineTo(center.dx + unit * 0.11, center.dy + unit * 0.3)
      ..lineTo(center.dx + unit * 0.11, center.dy + unit * 0.02);
    canvas.drawPath(key, line);
    canvas.drawCircle(
      center + Offset(0, -unit * 0.14),
      unit * 0.05,
      Paint()..color = accent.withValues(alpha: 0.8),
    );
  }

  @override
  bool shouldRepaint(SigilPainter old) =>
      old.glow != glow || old.accent != accent || old.glowAlpha != glowAlpha;
}

class HeroGlow extends StatelessWidget {
  const HeroGlow({super.key, this.size = 320});

  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              palette.accent.withValues(alpha: palette.glowAlpha),
              palette.accent.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}
