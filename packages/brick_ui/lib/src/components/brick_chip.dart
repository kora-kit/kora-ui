import 'package:brick_ui/src/feedback/brick_pressable.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickChip extends StatelessWidget {
  const new({
    required this.label,
    this.icon,
    this.selected = false,
    this.onTap,
    super.key,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return Semantics(
      selected: selected,
      child: BrickPressable(
        onTap: onTap,
        haptic: BrickHapticKind.selection,
        semanticLabel: label,
        borderRadius: tokens.radius.pill,
        child: ExcludeSemantics(
          child: BrickCapsule(
            label: label,
            icon: selected ? Icons.check_rounded : icon,
            selected: selected,
            enabled: onTap != null,
          ),
        ),
      ),
    );
  }
}

class BrickCapsule extends StatelessWidget {
  const new({
    required this.label,
    this.icon,
    this.selected = false,
    this.enabled = true,
    super.key,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final ink = switch ((enabled, selected)) {
      (false, _) => colors.tertiary,
      (true, true) => colors.primary,
      (true, false) => colors.onSurface,
    };
    final icon = this.icon;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: spacing.minTapTarget),
      child: Center(
        heightFactor: 1,
        widthFactor: 1,
        child: AnimatedContainer(
          duration: tokens.motion.standard,
          curve: tokens.motion.curve,
          constraints: BoxConstraints(minHeight: spacing.controlHeightSmall),
          padding: EdgeInsets.symmetric(
            horizontal: spacing.sm + spacing.xs,
            vertical: spacing.xs,
          ),
          decoration: ShapeDecoration(
            color: selected ? colors.primaryTint : colors.fill,
            shape: tokens.radius.shape(tokens.radius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: spacing.md, color: ink),
                SizedBox(width: spacing.xs + spacing.xxs),
              ],
              Flexible(
                child: Text(
                  label,
                  style: tokens.typography.subheadline.copyWith(
                    color: ink,
                    fontWeight: selected
                        ? tokens.typography.label.fontWeight
                        : tokens.typography.caption.fontWeight,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
