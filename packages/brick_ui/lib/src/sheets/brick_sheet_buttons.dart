part of 'brick_bottom_sheet.dart';

class _ActionRow<T> extends StatelessWidget {
  const new({required this.action});

  final BrickSheetAction<T> action;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final spacing = tokens.spacing;
    final color = action.destructive
        ? tokens.colors.danger
        : tokens.colors.primary;
    final icon = action.icon;
    return _SheetButton(
      onTap: () => Navigator.of(context).pop(action.value),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, color: color, size: spacing.lg - spacing.xxs),
            SizedBox(width: spacing.sm),
          ],
          Flexible(
            child: Text(
              action.label,
              textAlign: TextAlign.center,
              style: tokens.typography.body.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _CancelCapsule extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: tokens.colors.surfaceRaised,
        shape: tokens.radius.shape(tokens.radius.large),
        shadows: tokens.depth.floating,
      ),
      child: ClipRSuperellipse(
        borderRadius: tokens.radius.large,
        child: _SheetButton(
          onTap: () => Navigator.of(context).pop(),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: tokens.typography.heading.copyWith(
              color: tokens.colors.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetButton extends StatelessWidget {
  const new({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final spacing = tokens.spacing;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        highlightColor: tokens.colors.fill,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: spacing.rowHeight + spacing.xs,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: spacing.md,
              vertical: spacing.sm + spacing.xxs,
            ),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _Hairline extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return ColoredBox(
      color: tokens.colors.separator,
      child: SizedBox(height: tokens.spacing.hairline),
    );
  }
}
