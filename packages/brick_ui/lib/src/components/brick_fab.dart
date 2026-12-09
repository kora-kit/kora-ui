import 'package:brick_ui/src/feedback/brick_pressable.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickFab extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.extended = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool extended;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final size = tokens.spacing.xxxl + tokens.spacing.sm;
    final radius = BorderRadius.circular(size * 0.36);
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.spacing.sm),
      child: BrickPressable(
        onTap: onPressed,
        haptic: BrickHapticKind.impact,
        semanticLabel: label,
        borderRadius: radius,
        child: Ink(
          height: size,
          padding: extended
              ? EdgeInsets.symmetric(horizontal: tokens.spacing.lg)
              : null,
          width: extended ? null : size,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              colors: [colors.heroStart, colors.heroEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.heroStart.withValues(alpha: 0.35),
                blurRadius: tokens.spacing.lg,
                offset: Offset(0, tokens.spacing.sm),
              ),
            ],
          ),
          child: ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: colors.onHero, size: size * 0.4),
                if (extended) ...[
                  SizedBox(width: tokens.spacing.sm),
                  Text(
                    label,
                    style: tokens.typography.heading.copyWith(
                      color: colors.onHero,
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
