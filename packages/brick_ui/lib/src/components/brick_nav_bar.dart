import 'package:brick_ui/src/components/brick_glass.dart';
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
    return SafeArea(
      top: false,
      minimum: EdgeInsets.fromLTRB(
        tokens.spacing.page,
        0,
        tokens.spacing.page,
        tokens.spacing.sm,
      ),
      child: BrickGlass(
        tint: BrickGlassTint.chrome,
        thickness: BrickGlassThickness.thick,
        edge: BrickGlassEdge.all,
        borderRadius: tokens.radius.pill,
        floating: true,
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
    final ink = selected ? colors.primary : colors.muted;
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
          curve: tokens.motion.springCurve(tokens.motion.smooth),
          constraints: BoxConstraints(minHeight: tokens.spacing.minTapTarget),
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spacing.sm,
            vertical: tokens.spacing.xs,
          ),
          decoration: ShapeDecoration(
            color: selected
                ? colors.primaryTint
                : colors.primaryTint.withAlpha(0),
            shape: tokens.radius.shape(tokens.radius.pill),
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

class BrickLargeTitle extends StatelessWidget {
  const new({required this.title, this.subtitle, super.key});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final subtitle = this.subtitle;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        tokens.spacing.page,
        tokens.spacing.xxs,
        tokens.spacing.page,
        tokens.spacing.sm,
      ),
      child: Semantics(
        header: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: tokens.typography.display.copyWith(
                color: tokens.colors.onSurface,
              ),
            ),
            if (subtitle != null)
              Text(
                subtitle,
                style: tokens.typography.subheadline.copyWith(
                  color: tokens.colors.muted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
