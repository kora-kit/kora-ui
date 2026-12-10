import 'package:kora_ui/src/components/kora_icon_tile.dart';
import 'package:kora_ui/src/components/kora_list_section.dart';
import 'package:kora_ui/src/feedback/kora_pressable.dart';
import 'package:kora_ui/src/tokens/kora_colors.dart';
import 'package:kora_ui/src/tokens/kora_tokens.dart';
import 'package:material_ui/material_ui.dart';

class KoraListItem extends StatelessWidget {
  const new({
    required this.title,
    this.subtitle,
    this.icon,
    this.hue = KoraHue.slate,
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
  final KoraHue hue;
  final Widget? trailing;
  final Widget? below;
  final VoidCallback? onTap;
  final String? value;
  final bool? showChevron;
  final bool destructive;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    final scope = KoraListSectionScope.maybeOf(context);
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
            child: KoraPressable(
              onTap: onTap,
              haptic: KoraHapticKind.selection,
              pressStyle: KoraPressStyle.highlight,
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

  final KoraListItem item;
  final bool chevron;
  final bool separated;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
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
                  KoraIconTile(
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

  final KoraListItem item;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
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
    final tokens = context.kora;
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
    final tokens = context.kora;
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
