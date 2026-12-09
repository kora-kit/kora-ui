import 'package:brick_ui/src/feedback/brick_pressable.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

enum BrickRoundTone { neutral, accent, danger, success }

class BrickRoundButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.tone = BrickRoundTone.neutral,
    this.large = false,
    this.showLabel = true,
    this.haptic = BrickHapticKind.impact,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final BrickRoundTone tone;
  final bool large;
  final bool showLabel;
  final BrickHapticKind haptic;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final (fill, ink) = switch (tone) {
      BrickRoundTone.neutral => (colors.surfaceRaised, colors.onSurface),
      BrickRoundTone.accent => (colors.primary, colors.onPrimary),
      BrickRoundTone.danger => (colors.dangerContainer, colors.danger),
      BrickRoundTone.success => (colors.successContainer, colors.success),
    };
    final size = large
        ? tokens.spacing.xxxl + tokens.spacing.sm
        : tokens.spacing.controlHeight;
    final onPressed = this.onPressed;
    return Opacity(
      opacity: onPressed == null ? 0.45 : 1,
      child: BrickPressable(
        onTap: onPressed,
        haptic: haptic,
        semanticLabel: label,
        borderRadius: tokens.radius.card,
        child: ExcludeSemantics(
          child: Padding(
            padding: EdgeInsets.all(tokens.spacing.xs),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DecoratedBox(
                  decoration: ShapeDecoration(
                    color: fill,
                    shape: CircleBorder(
                      side: BorderSide(color: colors.outline),
                    ),
                  ),
                  child: SizedBox.square(
                    dimension: size,
                    child: Icon(icon, color: ink, size: size * 0.42),
                  ),
                ),
                if (showLabel) ...[
                  SizedBox(height: tokens.spacing.xs),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: tokens.typography.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
