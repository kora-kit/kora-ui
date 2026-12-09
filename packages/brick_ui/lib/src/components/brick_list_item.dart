import 'package:brick_ui/src/components/brick_icon_tile.dart';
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
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final BrickHue hue;
  final Widget? trailing;
  final Widget? below;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final subtitle = this.subtitle;
    final icon = this.icon;
    final below = this.below;
    return ListTile(
      minTileHeight: tokens.spacing.controlHeight,
      contentPadding: EdgeInsets.symmetric(horizontal: tokens.spacing.sm),
      shape: RoundedRectangleBorder(borderRadius: tokens.radius.control),
      leading: icon == null
          ? null
          : BrickIconTile(
              icon: icon,
              hue: hue,
              soft: true,
              size: tokens.spacing.xl + tokens.spacing.xs,
            ),
      title: Text(
        title,
        style: tokens.typography.body.copyWith(
          color: colors.onSurface,
          fontWeight: tokens.typography.label.fontWeight,
        ),
      ),
      subtitle: subtitle == null && below == null
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: tokens.typography.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
                if (below != null) ...[
                  SizedBox(height: tokens.spacing.xs),
                  below,
                ],
              ],
            ),
      trailing: trailing,
      onTap: onTap,
    );
  }
}
