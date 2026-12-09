import 'package:brick_ui/src/feedback/brick_pressable.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class BrickPill<T> {
  const new({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

class BrickPillBar<T> extends StatelessWidget {
  const new({
    required this.pills,
    required this.selected,
    required this.onChanged,
    this.onLongPress,
    this.trailing,
    this.padding,
    super.key,
  });

  final List<BrickPill<T>> pills;
  final T? selected;
  final ValueChanged<T>? onChanged;
  final ValueChanged<T>? onLongPress;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          for (final (index, pill) in pills.indexed) ...[
            if (index > 0) SizedBox(width: spacing.xs + spacing.xxs),
            _PillButton<T>(
              pill: pill,
              selected: pill.value == selected,
              onChanged: onChanged,
              onLongPress: onLongPress,
            ),
          ],
          if (trailing case final trailing?) ...[
            SizedBox(width: spacing.xs + spacing.xxs),
            trailing,
          ],
        ],
      ),
    );
  }
}

class _PillButton<T> extends StatelessWidget {
  const new({
    required this.pill,
    required this.selected,
    required this.onChanged,
    required this.onLongPress,
  });

  final BrickPill<T> pill;
  final bool selected;
  final ValueChanged<T>? onChanged;
  final ValueChanged<T>? onLongPress;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final onChanged = this.onChanged;
    final onLongPress = this.onLongPress;
    final ink = selected ? colors.surface : colors.onSurface;
    final icon = pill.icon;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: BrickPressable(
        onTap: onChanged == null ? null : () => onChanged(pill.value),
        onLongPress: onLongPress == null ? null : () => onLongPress(pill.value),
        haptic: BrickHapticKind.selection,
        semanticLabel: pill.label,
        borderRadius: tokens.radius.pill,
        child: ExcludeSemantics(
          child: AnimatedContainer(
            duration: tokens.motion.standard,
            curve: tokens.motion.emphasized,
            constraints: BoxConstraints(minHeight: tokens.spacing.minTapTarget),
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: tokens.spacing.md),
            decoration: BoxDecoration(
              color: selected ? colors.onSurface : colors.surfaceContainerHigh,
              borderRadius: tokens.radius.pill,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: tokens.spacing.md, color: ink),
                  SizedBox(width: tokens.spacing.xs + tokens.spacing.xxs),
                ],
                Text(
                  pill.label,
                  style: tokens.typography.label.copyWith(color: ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
