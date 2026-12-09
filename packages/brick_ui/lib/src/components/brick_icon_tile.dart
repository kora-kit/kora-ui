import 'package:brick_ui/src/tokens/brick_colors.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickIconTile extends StatelessWidget {
  const new({
    required this.icon,
    this.hue = BrickHue.accent,
    this.size,
    this.soft = false,
    super.key,
  });

  final IconData icon;
  final BrickHue hue;
  final double? size;
  final bool soft;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final dimension = size ?? tokens.spacing.iconTile;
    final fill = colors.hue(hue);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: dimension,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: soft ? fill.withValues(alpha: 0.16) : fill,
            borderRadius: BorderRadius.circular(dimension * 0.32),
          ),
          child: Icon(
            icon,
            size: dimension * 0.5,
            color: soft ? fill : colors.onHue,
          ),
        ),
      ),
    );
  }
}
