import 'package:brick_ui/src/feedback/brick_pressable.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickShutter extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.armed = false,
    this.showLabel = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final bool armed;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final enabled = onPressed != null && !busy;
    return BrickPressable(
      onTap: enabled ? onPressed : null,
      haptic: BrickHapticKind.impact,
      semanticLabel: label,
      borderRadius: tokens.radius.pill,
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ShutterFace(armed: armed, busy: busy, enabled: enabled),
            if (showLabel) ...[
              SizedBox(height: tokens.spacing.xs + tokens.spacing.xxs),
              ExcludeSemantics(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: tokens.typography.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ShutterFace extends StatelessWidget {
  const new({required this.armed, required this.busy, required this.enabled});

  final bool armed;
  final bool busy;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final motion = tokens.motion;
    final outer = tokens.spacing.xxxl + tokens.spacing.md;
    final ring = tokens.spacing.xs;
    final ringColor = switch ((enabled || busy, armed)) {
      (false, _) => colors.tertiary,
      (true, true) => colors.primary,
      (true, false) => colors.onSurface,
    };
    return SizedBox.square(
      dimension: outer,
      child: AnimatedContainer(
        duration: motion.standard,
        curve: motion.curve,
        padding: EdgeInsets.all(ring + ring / 2),
        decoration: ShapeDecoration(
          shape: CircleBorder(
            side: BorderSide(color: ringColor, width: ring),
          ),
        ),
        child: AnimatedScale(
          scale: busy ? motion.pressScale * motion.pressScale : 1,
          duration: motion.slow,
          curve: motion.springCurve(motion.springy),
          child: AnimatedContainer(
            duration: motion.standard,
            curve: motion.curve,
            decoration: ShapeDecoration(
              shape: const CircleBorder(),
              color: enabled || busy ? colors.onSurface : colors.fillStrong,
            ),
            child: busy
                ? Padding(
                    padding: EdgeInsets.all(tokens.spacing.lg),
                    child: CircularProgressIndicator(
                      strokeWidth: ring / 1.5,
                      strokeCap: StrokeCap.round,
                      color: colors.primary,
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
