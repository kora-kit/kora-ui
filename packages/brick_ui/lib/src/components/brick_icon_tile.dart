import 'package:brick_ui/src/tokens/brick_colors.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickIconTile extends StatelessWidget {
  const new({
    required this.icon,
    this.hue = BrickHue.accent,
    this.size,
    this.soft = false,
    this.borderRadius,
    super.key,
  });

  final IconData icon;
  final BrickHue hue;
  final double? size;
  final bool soft;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final dimension = size ?? tokens.spacing.iconTile;
    final fill = colors.hue(hue);
    final radius =
        borderRadius ??
        (dimension > tokens.spacing.rowIcon
            ? tokens.radius.control
            : tokens.radius.small);
    final tint = soft ? colors.primaryTint.a : 0.0;
    final decoration = ShapeDecoration(
      shape: tokens.radius.shape(radius),
      color: soft ? fill.withValues(alpha: tint) : null,
      gradient: soft
          ? null
          : LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color.lerp(fill, colors.onHue, 0.14) ?? fill, fill],
            ),
    );
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: dimension,
        child: DecoratedBox(
          decoration: decoration,
          child: Icon(
            icon,
            size: dimension * 0.58,
            color: soft ? fill : colors.onHue,
          ),
        ),
      ),
    );
  }
}
