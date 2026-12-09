import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

typedef BrickDragSelect<T> = void Function(T item, {required bool select});

class BrickTileGrid<T> extends StatefulWidget {
  const new({
    required this.items,
    required this.keyOf,
    required this.labelOf,
    required this.tileBuilder,
    this.selected = const {},
    this.selecting = false,
    this.onOpen,
    this.onToggle,
    this.onDragSelect,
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
  final BrickDragSelect<T>? onDragSelect;
  final double aspectRatio;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrap;

  @override
  State<BrickTileGrid<T>> createState() => _BrickTileGridState<T>();
}

class _BrickTileGridState<T> extends State<BrickTileGrid<T>> {
  final GlobalKey _gridKey = GlobalKey();
  final Set<int> _visited = {};
  bool _select = true;

  int? _indexAt(Offset global) {
    final box = _gridKey.currentContext?.findRenderObject();
    if (box is! RenderBox) return null;
    final result = BoxHitTestResult();
    box.hitTest(result, position: box.globalToLocal(global));
    for (final entry in result.path) {
      final target = entry.target;
      if (target is RenderMetaData && target.metaData is _TileIndex) {
        return (target.metaData as _TileIndex).index;
      }
    }
    return null;
  }

  void _enter(int? index) {
    final onDragSelect = widget.onDragSelect;
    if (index == null || onDragSelect == null || !_visited.add(index)) return;
    onDragSelect(widget.items[index], select: _select);
  }

  void _start(LongPressStartDetails details) {
    final index = _indexAt(details.globalPosition);
    if (index == null) return;
    _visited.clear();
    _select = !widget.selected.contains(widget.keyOf(widget.items[index]));
    _enter(index);
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    final dragging = widget.onDragSelect != null;
    final grid = GridView.builder(
      key: _gridKey,
      padding: widget.padding ?? EdgeInsets.all(spacing.md),
      shrinkWrap: widget.shrinkWrap,
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: spacing.gridTile,
        mainAxisSpacing: spacing.sm,
        crossAxisSpacing: spacing.sm,
        childAspectRatio: widget.aspectRatio,
      ),
      itemCount: widget.items.length,
      itemBuilder: (context, index) {
        final item = widget.items[index];
        final key = widget.keyOf(item);
        return MetaData(
          metaData: _TileIndex(index),
          behavior: HitTestBehavior.opaque,
          child: _Tile<T>(
            key: ValueKey(key),
            item: item,
            label: widget.labelOf(item),
            isSelected: widget.selected.contains(key),
            selecting: widget.selecting,
            onOpen: widget.onOpen,
            onToggle: widget.onToggle,
            longPressToggles: !dragging,
            child: widget.tileBuilder(context, item),
          ),
        );
      },
    );
    if (!dragging) return grid;
    return GestureDetector(
      onLongPressStart: _start,
      onLongPressMoveUpdate: (details) =>
          _enter(_indexAt(details.globalPosition)),
      onLongPressEnd: (_) => _visited.clear(),
      child: grid,
    );
  }
}

@immutable
class _TileIndex {
  const new(this.index);

  final int index;
}

class _Tile<T> extends StatelessWidget {
  const new({
    required this.item,
    required this.label,
    required this.isSelected,
    required this.selecting,
    required this.onOpen,
    required this.onToggle,
    required this.longPressToggles,
    required this.child,
    super.key,
  });

  final T item;
  final String label;
  final bool isSelected;
  final bool selecting;
  final ValueChanged<T>? onOpen;
  final ValueChanged<T>? onToggle;
  final bool longPressToggles;
  final Widget child;

  VoidCallback? get _tap {
    final handler = selecting ? onToggle : onOpen;
    return handler == null ? null : () => handler(item);
  }

  VoidCallback? get _longPress {
    final onToggle = this.onToggle;
    return onToggle == null || !longPressToggles ? null : () => onToggle(item);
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
        shape: tokens.radius.shape(
          tokens.radius.control,
          side: BorderSide(
            color: isSelected ? colors.primary : colors.separator,
            width: isSelected
                ? tokens.spacing.xs - tokens.spacing.xxs / 2
                : tokens.spacing.hairline,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          splashFactory: NoSplash.splashFactory,
          highlightColor: colors.fill,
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
          border: Border.all(
            color: tokens.colors.onPrimary,
            width: tokens.spacing.xxs - tokens.spacing.xxs / 4,
          ),
          boxShadow: tokens.depth.card,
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
