import 'package:brick_ui/src/components/brick_icon_tile.dart';
import 'package:brick_ui/src/components/brick_list_section.dart';
import 'package:brick_ui/src/feedback/brick_pressable.dart';
import 'package:brick_ui/src/tokens/brick_colors.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickListItem extends StatelessWidget {
  const new({
    required this.title,
    this.subtitle,
    this.icon,
    this.hue = BrickHue.slate,
    this.trailing,
    this.below,
    this.onTap,
    this.value,
    this.showChevron,
    this.destructive = false,
    this.muted = false,
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final BrickHue hue;
  final Widget? trailing;
  final Widget? below;
  final VoidCallback? onTap;
  final String? value;
  final bool? showChevron;
  final bool destructive;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final scope = BrickListSectionScope.maybeOf(context);
    final onTap = this.onTap;
    final chevron =
        showChevron ?? (onTap != null && trailing == null && !destructive);
    final row = _Row(
      item: this,
      chevron: chevron,
      separated: scope?.separated ?? false,
    );
    final body = onTap == null
        ? MergeSemantics(child: row)
        : MergeSemantics(
            child: BrickPressable(
              onTap: onTap,
              haptic: BrickHapticKind.selection,
              pressStyle: BrickPressStyle.highlight,
              borderRadius: scope == null
                  ? tokens.radius.group
                  : BorderRadius.zero,
              child: row,
            ),
          );
    if (scope != null) return body;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: tokens.colors.surfaceRaised,
        shape: tokens.radius.shape(tokens.radius.group),
      ),
      child: body,
    );
  }
}

class _Row extends StatelessWidget {
  const new({
    required this.item,
    required this.chevron,
    required this.separated,
  });

  final BrickListItem item;
  final bool chevron;
  final bool separated;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final spacing = tokens.spacing;
    final roomy = MediaQuery.textScalerOf(context).scale(1) < 1.6;
    final icon = roomy ? item.icon : null;
    final value = item.value;
    final trailing = item.trailing;
    final inset = icon == null ? spacing.md : spacing.md * 2 + spacing.rowIcon;
    return Stack(
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: spacing.rowHeight),
          child: Padding(
            padding: EdgeInsetsDirectional.symmetric(horizontal: spacing.md),
            child: Row(
              children: [
                if (icon != null) ...[
                  BrickIconTile(
                    icon: icon,
                    hue: item.hue,
                    size: spacing.rowIcon,
                    borderRadius: tokens.radius.small,
                  ),
                  SizedBox(width: spacing.md),
                ],
                Expanded(child: _Texts(item: item)),
                if (value != null) ...[
                  SizedBox(width: spacing.sm),
                  Flexible(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: _Value(text: value),
                    ),
                  ),
                ],
                if (trailing != null) ...[
                  SizedBox(width: spacing.sm),
                  trailing,
                ],
                if (chevron) ...[SizedBox(width: spacing.xs), const _Chevron()],
              ],
            ),
          ),
        ),
        if (separated)
          PositionedDirectional(
            start: inset,
            end: 0,
            bottom: 0,
            child: SizedBox(
              height: spacing.hairline,
              child: ColoredBox(color: tokens.colors.separator),
            ),
          ),
      ],
    );
  }
}

class _Texts extends StatelessWidget {
  const new({required this.item});

  final BrickListItem item;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final subtitle = item.subtitle;
    final below = item.below;
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(
        vertical: tokens.spacing.sm + tokens.spacing.xxs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            item.title,
            style: tokens.typography.body.copyWith(
              color: item.destructive
                  ? colors.danger
                  : item.muted
                  ? colors.muted
                  : colors.onSurface,
            ),
          ),
          if (subtitle != null)
            Padding(
              padding: EdgeInsetsDirectional.only(top: tokens.spacing.xxs),
              child: Text(
                subtitle,
                style: tokens.typography.footnote.copyWith(color: colors.muted),
              ),
            ),
          if (below != null) ...[SizedBox(height: tokens.spacing.xs), below],
        ],
      ),
    );
  }
}

class _Value extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return Text(
      text,
      textAlign: TextAlign.end,
      style: tokens.typography.body.copyWith(color: tokens.colors.muted),
    );
  }
}

class _Chevron extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return ExcludeSemantics(
      child: Icon(
        rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
        size: tokens.spacing.lg,
        color: tokens.colors.tertiary,
      ),
    );
  }
}
