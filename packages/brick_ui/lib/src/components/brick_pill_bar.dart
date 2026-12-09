import 'package:brick_ui/src/components/brick_chip.dart';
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
            if (index > 0) SizedBox(width: spacing.sm),
            _PillButton<T>(
              pill: pill,
              selected: pill.value == selected,
              onChanged: onChanged,
              onLongPress: onLongPress,
            ),
          ],
          if (trailing case final trailing?) ...[
            SizedBox(width: spacing.sm),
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
    final onChanged = this.onChanged;
    final onLongPress = this.onLongPress;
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
          child: BrickCapsule(
            label: pill.label,
            icon: pill.icon,
            selected: selected,
            enabled: onChanged != null || onLongPress != null,
          ),
        ),
      ),
    );
  }
}
