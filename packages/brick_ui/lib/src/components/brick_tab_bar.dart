import 'dart:math' as math;

import 'package:brick_ui/src/components/brick_glass.dart';
import 'package:brick_ui/src/feedback/brick_pressable.dart';
import 'package:brick_ui/src/theme/brick_dark_zone.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

part 'brick_tab_bar_parts.dart';

@immutable
class BrickTabItem {
  const new({required this.icon, required this.label, this.selectedIcon});

  final IconData icon;
  final IconData? selectedIcon;
  final String label;
}

@immutable
class BrickTabAction {
  const new({required this.icon, required this.label, required this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
}

class BrickTabBar extends StatelessWidget {
  const new({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.centerAction,
    this.dark = false,
    super.key,
  });

  final List<BrickTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final BrickTabAction? centerAction;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final dock = _Dock(
      items: items,
      selectedIndex: selectedIndex,
      onSelected: onSelected,
      centerAction: centerAction,
    );
    return dark ? BrickDarkZone(child: dock) : dock;
  }
}

class _Dock extends StatelessWidget {
  const new({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    required this.centerAction,
  });

  final List<BrickTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final BrickTabAction? centerAction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final spacing = tokens.spacing;
    final inset = spacing.xs + spacing.xxs;
    final action = centerAction;
    final actionSize = spacing.tabBarHeight;
    final slots = items.length + (action == null ? 0 : 1);
    return SafeArea(
      top: false,
      minimum: EdgeInsets.fromLTRB(spacing.page, 0, spacing.page, spacing.sm),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: math.max(1, slots) * spacing.gridTile,
          ),
          child: Stack(
            alignment: AlignmentDirectional.topCenter,
            children: [
              Padding(
                padding: EdgeInsets.only(top: action == null ? 0 : spacing.md),
                child: BrickGlass(
                  tint: BrickGlassTint.chrome,
                  thickness: BrickGlassThickness.thick,
                  edge: BrickGlassEdge.all,
                  borderRadius: tokens.radius.pill,
                  floating: true,
                  child: Padding(
                    padding: EdgeInsets.all(inset),
                    child: _TabRow(
                      items: items,
                      selectedIndex: selectedIndex,
                      onSelected: onSelected,
                      gap: action == null ? 0 : actionSize + spacing.sm,
                      minHeight: math.max(
                        spacing.tabBarHeight - inset * 2,
                        spacing.minTapTarget,
                      ),
                    ),
                  ),
                ),
              ),
              if (action != null)
                _CenterButton(action: action, size: actionSize),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabRow extends StatelessWidget {
  const new({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    required this.gap,
    required this.minHeight,
  });

  final List<BrickTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final double gap;
  final double minHeight;

  int get _leading => gap > 0 ? (items.length + 1) ~/ 2 : items.length;

  (double, double) _slot(int index, double width) {
    final leading = _leading;
    if (gap <= 0) {
      final each = width / math.max(1, items.length);
      return (each * index, each);
    }
    final half = math.max(0, width - gap) / 2;
    if (index < leading) {
      final each = half / math.max(1, leading);
      return (each * index, each);
    }
    final each = half / math.max(1, items.length - leading);
    return (half + gap + each * (index - leading), each);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final leading = _leading;
    return LayoutBuilder(
      builder: (context, constraints) {
        final (start, width) = _slot(
          selectedIndex.clamp(0, math.max(0, items.length - 1)),
          constraints.maxWidth,
        );
        return Stack(
          children: [
            if (selectedIndex >= 0 && selectedIndex < items.length)
              AnimatedPositionedDirectional(
                duration: reduce ? Duration.zero : tokens.motion.slow,
                curve: tokens.motion.springCurve(tokens.motion.springy),
                start: start,
                width: width,
                top: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: tokens.colors.primaryTint,
                    shape: tokens.radius.shape(tokens.radius.pill),
                  ),
                ),
              ),
            if (gap <= 0)
              _TabGroup(
                items: items,
                from: 0,
                to: items.length,
                selectedIndex: selectedIndex,
                onSelected: onSelected,
                minHeight: minHeight,
              )
            else
              Row(
                children: [
                  Expanded(
                    child: _TabGroup(
                      items: items,
                      from: 0,
                      to: leading,
                      selectedIndex: selectedIndex,
                      onSelected: onSelected,
                      minHeight: minHeight,
                    ),
                  ),
                  SizedBox(width: gap),
                  Expanded(
                    child: _TabGroup(
                      items: items,
                      from: leading,
                      to: items.length,
                      selectedIndex: selectedIndex,
                      onSelected: onSelected,
                      minHeight: minHeight,
                    ),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
}
