import 'package:brick_ui/src/feedback/brick_pressable.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class BrickSegment<T> {
  const new({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

class BrickSegmentedChoice<T> extends StatelessWidget {
  const new({
    required this.segments,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<BrickSegment<T>> segments;
  final T selected;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.colors.surfaceContainer,
        borderRadius: tokens.radius.pill,
      ),
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.xs),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final segment in segments)
                Expanded(
                  child: _Segment<T>(
                    segment: segment,
                    isSelected: segment.value == selected,
                    onChanged: onChanged,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Segment<T> extends StatelessWidget {
  const new({
    required this.segment,
    required this.isSelected,
    required this.onChanged,
  });

  final BrickSegment<T> segment;
  final bool isSelected;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final foreground = isSelected ? colors.onPrimary : colors.muted;
    final onChanged = this.onChanged;
    final icon = isSelected ? Icons.check : segment.icon;
    return Semantics(
      button: true,
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      enabled: onChanged != null,
      label: segment.label,
      excludeSemantics: true,
      onTap: onChanged == null || isSelected
          ? null
          : () => onChanged(segment.value),
      child: Material(
        color: isSelected ? colors.primary : Colors.transparent,
        borderRadius: tokens.radius.pill,
        child: InkWell(
          borderRadius: tokens.radius.pill,
          onTap: onChanged == null || isSelected
              ? null
              : () {
                  BrickPressable.feedback(BrickHapticKind.selection);
                  onChanged(segment.value);
                },
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: tokens.spacing.minTapTarget),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.spacing.sm,
                vertical: tokens.spacing.xs,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: tokens.spacing.md, color: foreground),
                    SizedBox(width: tokens.spacing.xs),
                  ],
                  Flexible(
                    child: Text(
                      segment.label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.label.copyWith(
                        color: foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
