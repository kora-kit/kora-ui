import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickIllustration extends StatelessWidget {
  const new({required this.icon, this.size, this.vivid = false, super.key});

  final IconData icon;
  final double? size;
  final bool vivid;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final dimension = size ?? tokens.spacing.xxxl * 2;
    final tile = dimension * 0.58;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: dimension,
        child: Stack(
          alignment: Alignment.center,
          children: [
            DecoratedBox(
              decoration: ShapeDecoration(
                shape: const CircleBorder(),
                gradient: RadialGradient(
                  colors: [
                    colors.primaryTint,
                    colors.primaryTint.withValues(alpha: 0),
                  ],
                ),
              ),
              child: SizedBox.square(dimension: dimension),
            ),
            Transform.rotate(
              angle: -0.14,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: tokens.radius.shape(
                    BorderRadius.all(Radius.circular(tile * 0.3)),
                  ),
                  color: vivid ? null : colors.primaryContainer,
                  shadows: vivid ? tokens.depth.raised : tokens.depth.card,
                  gradient: vivid
                      ? LinearGradient(
                          colors: [colors.heroStart, colors.heroEnd],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                ),
                child: SizedBox.square(dimension: tile),
              ),
            ),
            Icon(
              icon,
              size: dimension * 0.28,
              color: vivid ? colors.onHero : colors.onPrimaryContainer,
            ),
          ],
        ),
      ),
    );
  }
}
