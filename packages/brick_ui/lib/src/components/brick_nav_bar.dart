import 'package:brick_ui/src/feedback/brick_pressable.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class BrickNavItem {
  const new({required this.icon, required this.label, this.selectedIcon});

  final IconData icon;
  final IconData? selectedIcon;
  final String label;
}

class BrickNavBar extends StatelessWidget {
  const new({
    required this.items,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<BrickNavItem> items;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    return SafeArea(
      top: false,
      minimum: EdgeInsets.fromLTRB(
        tokens.spacing.md,
        0,
        tokens.spacing.md,
        tokens.spacing.sm,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceRaised,
          borderRadius: tokens.radius.pill,
          border: Border.all(color: colors.outline),
          boxShadow: [
            BoxShadow(
              color: colors.scrim.withValues(alpha: 0.12),
              blurRadius: tokens.spacing.lg,
              offset: Offset(0, tokens.spacing.xs),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.xs + tokens.spacing.xxs),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _NavTab(
                    item: items[i],
                    selected: i == selected,
                    onTap: () => onSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const new({required this.item, required this.selected, required this.onTap});

  final BrickNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final ink = selected ? colors.onPrimary : colors.muted;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: BrickPressable(
        onTap: selected ? () {} : onTap,
        haptic: BrickHapticKind.selection,
        semanticLabel: item.label,
        borderRadius: tokens.radius.pill,
        child: AnimatedContainer(
          duration: tokens.motion.standard,
          curve: tokens.motion.emphasized,
          constraints: BoxConstraints(minHeight: tokens.spacing.minTapTarget),
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spacing.sm,
            vertical: tokens.spacing.xs,
          ),
          decoration: BoxDecoration(
            color: selected ? colors.primary : null,
            borderRadius: tokens.radius.pill,
          ),
          child: ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  selected ? item.selectedIcon ?? item.icon : item.icon,
                  color: ink,
                  size: tokens.spacing.lg - tokens.spacing.xxs,
                ),
                if (selected) ...[
                  SizedBox(width: tokens.spacing.xs + tokens.spacing.xxs),
                  Flexible(
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.label.copyWith(color: ink),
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
