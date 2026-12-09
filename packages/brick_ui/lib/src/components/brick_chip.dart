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
    final colors = tokens.colors;
    final ink = selected ? colors.onPrimaryContainer : colors.onSurface;
    final icon = selected ? Icons.check_rounded : this.icon;
    return Semantics(
      selected: selected,
      child: BrickPressable(
        onTap: onTap,
        haptic: BrickHapticKind.selection,
        semanticLabel: label,
        borderRadius: tokens.radius.pill,
        child: AnimatedContainer(
          duration: tokens.motion.standard,
          curve: tokens.motion.emphasized,
          constraints: BoxConstraints(minHeight: tokens.spacing.minTapTarget),
          padding: EdgeInsets.symmetric(horizontal: tokens.spacing.md),
          decoration: BoxDecoration(
            color: selected ? colors.primaryContainer : colors.surfaceRaised,
            borderRadius: tokens.radius.pill,
            border: Border.all(
              color: selected ? colors.primaryContainer : colors.outline,
            ),
          ),
          child: ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: tokens.spacing.md + tokens.spacing.xxs,
                    color: ink,
                  ),
                  SizedBox(width: tokens.spacing.xs + tokens.spacing.xxs),
                ],
                Flexible(
                  child: Text(
                    label,
                    style: tokens.typography.label.copyWith(color: ink),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
