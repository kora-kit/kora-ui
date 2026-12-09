part of 'brick_tab_bar.dart';

class _TabGroup extends StatelessWidget {
  const new({
    required this.items,
    required this.from,
    required this.to,
    required this.selectedIndex,
    required this.onSelected,
    required this.minHeight,
  });

  final List<BrickTabItem> items;
  final int from;
  final int to;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = from; i < to; i++)
          Expanded(
            child: _Tab(
              item: items[i],
              selected: i == selectedIndex,
              minHeight: minHeight,
              onTap: () => onSelected(i),
            ),
          ),
      ],
    );
  }
}

class _Tab extends StatelessWidget {
  const new({
    required this.item,
    required this.selected,
    required this.minHeight,
    required this.onTap,
  });

  final BrickTabItem item;
  final bool selected;
  final double minHeight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final ink = selected ? colors.primary : colors.muted;
    final style = tokens.typography.caption2.copyWith(
      color: ink,
      fontWeight: selected ? FontWeight.w700 : null,
    );
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: BrickPressable(
        onTap: onTap,
        haptic: BrickHapticKind.selection,
        semanticLabel: item.label,
        borderRadius: tokens.radius.pill,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: tokens.spacing.xs,
              vertical: tokens.spacing.xs,
            ),
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    selected ? item.selectedIcon ?? item.icon : item.icon,
                    color: ink,
                    size: tokens.spacing.lg,
                  ),
                  SizedBox(height: tokens.spacing.xxs),
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style,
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

class _CenterButton extends StatelessWidget {
  const new({required this.action, required this.size});

  final BrickTabAction action;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final onPressed = action.onPressed;
    final enabled = onPressed != null;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: action.label,
      onTap: onPressed,
      excludeSemantics: true,
      child: BrickPressScale(
        enabled: enabled,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: enabled ? colors.primary : colors.fillStrong,
            shape: const CircleBorder(),
            shadows: tokens.depth.floating,
          ),
          child: BrickPressable(
            onTap: onPressed,
            haptic: BrickHapticKind.impact,
            pressStyle: BrickPressStyle.none,
            borderRadius: tokens.radius.pill,
            child: SizedBox.square(
              dimension: size,
              child: Icon(
                action.icon,
                size: tokens.spacing.xl - tokens.spacing.xs,
                color: enabled ? colors.onPrimary : colors.tertiary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
