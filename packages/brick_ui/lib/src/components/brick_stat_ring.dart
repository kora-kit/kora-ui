import 'dart:math' as math;

import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickStatRing extends StatelessWidget {
  const new({
    required this.fraction,
    required this.value,
    required this.label,
    this.size,
    this.onHero = false,
    super.key,
  });

  final double fraction;
  final String value;
  final String label;
  final double? size;
  final bool onHero;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final dimension = size ?? tokens.spacing.ring;
    final shown = fraction.isFinite ? fraction.clamp(0, 1).toDouble() : 0.0;
    final ink = onHero ? colors.onHero : colors.onSurface;
    final track = onHero
        ? colors.onHero.withValues(alpha: 0.22)
        : colors.fillStrong;
    final fill = onHero ? colors.onHero : colors.primary;
    return Semantics(
      label: label,
      value: value,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: dimension,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: shown),
          duration: tokens.motion.celebrate,
          curve: tokens.motion.emphasized,
          builder: (context, animated, child) => CustomPaint(
            painter: _RingPainter(
              fraction: animated,
              track: track,
              fill: fill,
              stroke: dimension * 0.08,
            ),
            child: child,
          ),
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(dimension * 0.16),
              child: FittedBox(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      value,
                      style: tokens.typography.display.copyWith(
                        color: ink,
                        fontFeatures: tokens.typography.hero.fontFeatures,
                      ),
                    ),
                    Text(
                      label,
                      style: tokens.typography.footnote.copyWith(
                        color: onHero ? ink : colors.muted,
                        fontWeight: tokens.typography.label.fontWeight,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const new({
    required this.fraction,
    required this.track,
    required this.fill,
    required this.stroke,
  });

  final double fraction;
  final Color track;
  final Color fill;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arc = rect.deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(arc, 0, math.pi * 2, false, base..color = track);
    if (fraction <= 0) return;
    canvas.drawArc(
      arc,
      -math.pi / 2,
      math.pi * 2 * fraction.clamp(0, 1),
      false,
      base..color = fill,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.track != track ||
      oldDelegate.fill != fill;
}
