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
    final outer = tokens.spacing.xxxl + tokens.spacing.md;
    final ring = tokens.spacing.xs;
    final enabled = onPressed != null && !busy;
    return Opacity(
      opacity: enabled || busy ? 1 : 0.45,
      child: BrickPressable(
        onTap: enabled ? onPressed : null,
        haptic: BrickHapticKind.impact,
        semanticLabel: label,
        borderRadius: tokens.radius.pill,
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: outer,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: armed ? colors.primary : colors.onSurface,
                      width: ring,
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(ring * 1.5),
                    child: AnimatedContainer(
                      duration: tokens.motion.standard,
                      curve: tokens.motion.emphasized,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: armed ? colors.primary : colors.onSurface,
                      ),
                      child: busy
                          ? Padding(
                              padding: EdgeInsets.all(tokens.spacing.lg),
                              child: CircularProgressIndicator(
                                strokeWidth: ring / 1.5,
                                color: armed
                                    ? colors.onPrimary
                                    : colors.surface,
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
              ),
              if (showLabel) ...[
                SizedBox(height: tokens.spacing.xs),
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
      ),
    );
  }
}
