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
    final size = tokens.spacing.xxxl;
    final radius = tokens.radius.pill;
    final enabled = onPressed != null;
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.spacing.sm),
      child: BrickPressScale(
        enabled: enabled,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: tokens.radius.shape(radius),
            gradient: enabled
                ? LinearGradient(
                    colors: [colors.heroStart, colors.heroEnd],
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                  )
                : null,
            color: enabled ? null : colors.fillStrong,
            shadows: enabled ? tokens.depth.floating : const [],
          ),
          child: BrickPressable(
            onTap: onPressed,
            haptic: BrickHapticKind.impact,
            pressStyle: BrickPressStyle.none,
            semanticLabel: label,
            borderRadius: radius,
            child: ExcludeSemantics(
              child: Container(
                constraints: BoxConstraints(minHeight: size, minWidth: size),
                padding: extended
                    ? EdgeInsetsDirectional.only(
                        start: tokens.spacing.md + tokens.spacing.xs,
                        end: tokens.spacing.lg,
                      )
                    : null,
                child: _FabContent(
                  icon: icon,
                  label: label,
                  extended: extended,
                  color: enabled ? colors.onHero : colors.tertiary,
                  iconSize: size * 0.42,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FabContent extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.extended,
    required this.color,
    required this.iconSize,
  });

  final IconData icon;
  final String label;
  final bool extended;
  final Color color;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: iconSize),
        if (extended) ...[
          SizedBox(width: tokens.spacing.sm),
          Flexible(
            child: Text(
              label,
              style: tokens.typography.heading.copyWith(color: color),
            ),
          ),
        ],
      ],
    );
  }
}
