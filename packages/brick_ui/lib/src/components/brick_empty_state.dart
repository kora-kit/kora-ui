import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickEmptyState extends StatelessWidget {
  const new({
    required this.title,
    this.message,
    this.icon,
    this.action,
    this.framed = false,
    super.key,
  });

  final String title;
  final String? message;
  final IconData? icon;
  final Widget? action;
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final message = this.message;
    final action = this.action;
    final icon = this.icon;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.xl,
          vertical: spacing.lg,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.textScalerOf(context).scale(spacing.xxxl * 6),
          ),
          child: _Frame(
            framed: framed,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  _SoftIcon(icon: icon),
                  SizedBox(height: spacing.page),
                ],
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: tokens.typography.title3.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                ),
                if (message != null) ...[
                  SizedBox(height: spacing.sm),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: tokens.typography.callout.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ],
                if (action != null) ...[SizedBox(height: spacing.lg), action],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SoftIcon extends StatelessWidget {
  const new({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final spacing = tokens.spacing;
    final compact = MediaQuery.textScalerOf(context).scale(1) >= 1.6;
    final dimension = compact ? spacing.xxxl : spacing.xxxl + spacing.md;
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: tokens.colors.primaryTint,
        ),
        child: SizedBox.square(
          dimension: dimension,
          child: Icon(icon, size: dimension / 2, color: tokens.colors.primary),
        ),
      ),
    );
  }
}

class _Frame extends StatelessWidget {
  const new({required this.framed, required this.child});

  final bool framed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!framed) return child;
    final tokens = context.brick;
    final spacing = tokens.spacing;
    return CustomPaint(
      painter: _DashedFramePainter(
        stroke: tokens.colors.outline,
        fill: tokens.colors.fill,
        radius: tokens.radius.card,
        width: spacing.hairline * 3,
        dash: spacing.sm - spacing.xxs,
        gap: spacing.xs + spacing.xxs,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.lg,
          vertical: spacing.xl,
        ),
        child: child,
      ),
    );
  }
}

class _DashedFramePainter extends CustomPainter {
  const new({
    required this.stroke,
    required this.fill,
    required this.radius,
    required this.width,
    required this.dash,
    required this.gap,
  });

  final Color stroke;
  final Color fill;
  final BorderRadius radius;
  final double width;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(width / 2);
    final shape = radius.toRRect(rect);
    canvas.drawRRect(shape, Paint()..color = fill);
    final outline = Path()..addRRect(shape);
    final dashed = Path();
    for (final metric in outline.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        dashed.addPath(
          metric.extractPath(distance, distance + dash),
          Offset.zero,
        );
        distance += dash + gap;
      }
    }
    canvas.drawPath(
      dashed,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_DashedFramePainter oldDelegate) =>
      stroke != oldDelegate.stroke ||
      fill != oldDelegate.fill ||
      radius != oldDelegate.radius ||
      width != oldDelegate.width ||
      dash != oldDelegate.dash ||
      gap != oldDelegate.gap;
}
