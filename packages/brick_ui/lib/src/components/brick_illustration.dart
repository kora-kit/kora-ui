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
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: dimension,
        child: Stack(
          alignment: Alignment.center,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.primaryContainer.withValues(alpha: 0.5),
              ),
              child: SizedBox.square(dimension: dimension),
            ),
            Transform.rotate(
              angle: -0.18,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(dimension * 0.2),
                  color: vivid ? null : colors.primaryContainer,
                  gradient: vivid
                      ? LinearGradient(
                          colors: [colors.heroStart, colors.heroEnd],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                ),
                child: SizedBox.square(dimension: dimension * 0.58),
              ),
            ),
            Icon(
              icon,
              size: dimension * 0.3,
              color: vivid ? colors.onHero : colors.onPrimaryContainer,
            ),
          ],
        ),
      ),
    );
  }
}
