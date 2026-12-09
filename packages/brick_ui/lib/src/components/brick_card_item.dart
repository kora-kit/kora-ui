import 'package:brick_ui/src/components/brick_card.dart';
import 'package:brick_ui/src/components/brick_icon_tile.dart';
import 'package:brick_ui/src/tokens/brick_colors.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickCardItem extends StatelessWidget {
  const new({
    required this.title,
    this.subtitle,
    this.icon,
    this.hue = BrickHue.accent,
    this.value,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.showChevron = true,
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final BrickHue hue;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final icon = this.icon;
    final subtitle = this.subtitle;
    final value = this.value;
    final trailing = this.trailing;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return BrickCard(
      onTap: onTap,
      onLongPress: onLongPress,
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: tokens.spacing.md,
        vertical: tokens.spacing.sm + tokens.spacing.xs,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: tokens.spacing.iconTile),
        child: Row(
          children: [
            if (icon != null) ...[
              BrickIconTile(icon: icon, hue: hue),
              SizedBox(width: tokens.spacing.md - tokens.spacing.xs),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: tokens.typography.heading.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: tokens.typography.footnote.copyWith(
                        color: colors.muted,
                      ),
                    ),
                ],
              ),
            ),
            if (value != null) ...[
              SizedBox(width: tokens.spacing.sm),
              Text(
                value,
                style: tokens.typography.callout.copyWith(
                  color: colors.muted,
                  fontWeight: tokens.typography.label.fontWeight,
                ),
              ),
            ],
            if (trailing != null) ...[
              SizedBox(width: tokens.spacing.sm),
              trailing,
            ] else if (showChevron && onTap != null) ...[
              SizedBox(width: tokens.spacing.xs),
              Icon(
                rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                size: tokens.spacing.lg,
                color: colors.tertiary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
