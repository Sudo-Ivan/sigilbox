import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:sigilbox/theme.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/ui/layout.dart';

class CountdownRing extends StatefulWidget {
  const CountdownRing({
    super.key,
    required this.progress,
    required this.urgent,
    required this.child,
    this.static = false,
    this.epoch = 0,
  });

  final double progress;
  final bool urgent;
  final Widget child;
  final bool static;
  final int epoch;

  @override
  State<CountdownRing> createState() => CountdownRingState();
}

class CountdownRingState extends State<CountdownRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void didUpdateWidget(CountdownRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.epoch != oldWidget.epoch && !widget.static) {
      final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
      if (!reduced) _pulse.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final palette = context.palette;
        final pulse = _pulse.isAnimating
            ? 1 - Curves.easeOut.transform(_pulse.value)
            : 0.0;
        return CustomPaint(
          foregroundPainter: context.sigilStyle.showRings
              ? RingPainter(
                  progress: widget.progress.clamp(0.0, 1.0),
                  color: widget.urgent ? palette.danger : palette.accent,
                  trackColor: palette.line,
                  pulseColor: palette.paper,
                  static: widget.static,
                  pulse: pulse,
                  stroke: isWide(context) ? 3.5 : 3.0,
                )
              : null,
          child: Padding(padding: const EdgeInsets.all(5), child: widget.child),
        );
      },
    );
  }
}

class RingPainter extends CustomPainter {
  RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.pulseColor,
    required this.static,
    required this.pulse,
    this.stroke = 3.0,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final Color pulseColor;
  final bool static;
  final double pulse;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 1.5;
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = trackColor;
    canvas.drawCircle(center, radius, track);
    if (static) return;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke + pulse * 1.5
      ..color = pulse > 0 ? Color.lerp(color, pulseColor, pulse)! : color;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      -2 * math.pi * progress,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(RingPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.pulse != pulse ||
      old.stroke != stroke ||
      old.static != static ||
      old.trackColor != trackColor ||
      old.pulseColor != pulseColor;
}
