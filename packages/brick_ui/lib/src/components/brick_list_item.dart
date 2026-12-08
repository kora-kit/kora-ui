import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickListItem extends StatelessWidget {
  const new({
    required this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    this.onTap,
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final subtitle = this.subtitle;
    return ListTile(
      minTileHeight: tokens.spacing.minTapTarget,
      contentPadding: EdgeInsets.symmetric(horizontal: tokens.spacing.sm),
      shape: RoundedRectangleBorder(borderRadius: tokens.radius.control),
      leading: icon == null ? null : Icon(icon, color: colors.muted),
      title: Text(
        title,
        style: tokens.typography.body.copyWith(color: colors.onSurface),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle,
              style: tokens.typography.caption.copyWith(color: colors.muted),
            ),
      trailing: trailing,
      onTap: onTap,
    );
  }
}
