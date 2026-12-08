import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickTileGrid<T> extends StatelessWidget {
  const new({
    required this.items,
    required this.keyOf,
    required this.labelOf,
    required this.tileBuilder,
    this.selected = const {},
    this.selecting = false,
    this.onOpen,
    this.onToggle,
    this.aspectRatio = 1,
    this.padding,
    this.shrinkWrap = false,
    super.key,
  });

  final List<T> items;
  final Object Function(T item) keyOf;
  final String Function(T item) labelOf;
  final Widget Function(BuildContext context, T item) tileBuilder;
  final Set<Object> selected;
  final bool selecting;
  final ValueChanged<T>? onOpen;
  final ValueChanged<T>? onToggle;
  final double aspectRatio;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    return GridView.builder(
      padding: padding ?? EdgeInsets.all(spacing.md),
      shrinkWrap: shrinkWrap,
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: spacing.gridTile,
        mainAxisSpacing: spacing.sm,
        crossAxisSpacing: spacing.sm,
        childAspectRatio: aspectRatio,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final key = keyOf(item);
        return _Tile<T>(
          key: ValueKey(key),
          item: item,
          label: labelOf(item),
          isSelected: selected.contains(key),
          selecting: selecting,
          onOpen: onOpen,
          onToggle: onToggle,
          child: tileBuilder(context, item),
        );
      },
    );
  }
}

class _Tile<T> extends StatelessWidget {
  const new({
    required this.item,
    required this.label,
    required this.isSelected,
    required this.selecting,
    required this.onOpen,
    required this.onToggle,
    required this.child,
    super.key,
  });

  final T item;
  final String label;
  final bool isSelected;
  final bool selecting;
  final ValueChanged<T>? onOpen;
  final ValueChanged<T>? onToggle;
  final Widget child;

  VoidCallback? get _tap {
    final handler = selecting ? onToggle : onOpen;
    return handler == null ? null : () => handler(item);
  }

  VoidCallback? get _longPress {
    final onToggle = this.onToggle;
    return onToggle == null ? null : () => onToggle(item);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    return Semantics(
      button: true,
      selected: selecting || isSelected ? isSelected : null,
      label: label,
      child: Material(
        color: colors.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: tokens.radius.card,
          side: BorderSide(
            color: isSelected ? colors.primary : colors.outline,
            width: isSelected ? tokens.spacing.xs : tokens.spacing.xxs / 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _tap,
          onLongPress: _longPress,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ExcludeSemantics(child: child),
              if (isSelected) const _SelectedBadge(),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectedBadge extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return PositionedDirectional(
      top: tokens.spacing.xs,
      end: tokens.spacing.xs,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.colors.primary,
          shape: BoxShape.circle,
        ),
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.xxs),
          child: Icon(
            Icons.check,
            size: tokens.spacing.md + tokens.spacing.xs,
            color: tokens.colors.onPrimary,
          ),
        ),
      ),
    );
  }
}
