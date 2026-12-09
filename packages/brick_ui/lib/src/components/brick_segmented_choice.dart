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
    final spacing = tokens.spacing;
    final index = segments.indexWhere((segment) => segment.value == selected);
    final inset = (spacing.minTapTarget - spacing.controlHeightSmall) / 2;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: spacing.minTapTarget),
      child: IntrinsicHeight(
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: inset),
                child: _SegmentTrack(count: segments.length, selected: index),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (position, segment) in segments.indexed)
                  Expanded(
                    child: _Segment<T>(
                      segment: segment,
                      isSelected: position == index,
                      onChanged: onChanged,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentTrack extends StatelessWidget {
  const new({required this.count, required this.selected});

  final int count;
  final int selected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final motion = tokens.motion;
    final pad = spacing.xxs;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: colors.fill,
        shape: tokens.radius.shape(tokens.radius.small),
      ),
      child: Padding(
        padding: EdgeInsets.all(pad),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = count == 0 ? 0.0 : constraints.maxWidth / count;
            return Stack(
              children: [
                for (var gap = 1; gap < count; gap++)
                  PositionedDirectional(
                    start: width * gap - spacing.hairline / 2,
                    top: spacing.sm,
                    bottom: spacing.sm,
                    width: spacing.hairline * 2,
                    child: AnimatedOpacity(
                      opacity: gap == selected || gap == selected + 1 ? 0 : 1,
                      duration: motion.fast,
                      child: ColoredBox(color: colors.separator),
                    ),
                  ),
                if (selected >= 0)
                  AnimatedPositionedDirectional(
                    duration: motion.slow,
                    curve: motion.springCurve(motion.smooth),
                    start: width * selected,
                    width: width,
                    top: 0,
                    bottom: 0,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: colors.isDark
                            ? colors.surfaceContainerHigh
                            : colors.surfaceRaised,
                        shape: tokens.radius.shape(tokens.radius.tiny),
                        shadows: tokens.depth.thumb,
                      ),
                    ),
                  ),
              ],
            );
          },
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
    final onChanged = this.onChanged;
    final enabled = onChanged != null;
    final foreground = enabled ? colors.onSurface : colors.tertiary;
    final icon = segment.icon;
    final active = enabled && !isSelected;
    void choose() {
      if (onChanged == null || isSelected) return;
      BrickPressable.feedback(BrickHapticKind.selection);
      onChanged(segment.value);
    }

    return Semantics(
      button: true,
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      enabled: enabled,
      label: segment.label,
      excludeSemantics: true,
      onTap: active ? choose : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: active ? choose : null,
        child: BrickPressScale(
          enabled: active,
          scale: 1,
          opacity: tokens.motion.pressOpacity,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: tokens.spacing.sm + tokens.spacing.xxs,
              vertical: tokens.spacing.sm + tokens.spacing.xxs,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: tokens.spacing.md, color: foreground),
                  SizedBox(width: tokens.spacing.xs),
                ],
                Flexible(
                  child: AnimatedDefaultTextStyle(
                    duration: tokens.motion.fast,
                    style: tokens.typography.footnote.copyWith(
                      color: foreground,
                      fontWeight: isSelected
                          ? tokens.typography.label.fontWeight
                          : tokens.typography.caption.fontWeight,
                    ),
                    child: Text(
                      segment.label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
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
