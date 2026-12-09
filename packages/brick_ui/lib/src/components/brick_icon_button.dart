import 'package:brick_ui/src/feedback/brick_pressable.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

enum BrickIconButtonShape { circle, square }

class BrickIconButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.shape = BrickIconButtonShape.circle,
    this.badge,
    this.image,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final BrickIconButtonShape shape;
  final String? badge;
  final ImageProvider? image;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final square = shape == BrickIconButtonShape.square;
    final size = square
        ? tokens.spacing.controlHeight
        : tokens.spacing.minTapTarget;
    final radius = square ? tokens.radius.small : tokens.radius.pill;
    final badge = this.badge;
    final image = this.image;
    return Opacity(
      opacity: onPressed == null ? 0.45 : 1,
      child: BrickPressable(
        onTap: onPressed,
        semanticLabel: badge == null ? label : '$label, $badge',
        borderRadius: radius,
        child: ExcludeSemantics(
          child: SizedBox.square(
            dimension: size + tokens.spacing.sm,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Container(
                  width: size,
                  height: size,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHigh,
                    borderRadius: radius,
                    border: Border.all(color: colors.outline),
                    image: image == null
                        ? null
                        : DecorationImage(image: image, fit: BoxFit.cover),
                  ),
                  child: image == null
                      ? Icon(
                          icon,
                          color: colors.onSurface,
                          size: tokens.spacing.lg,
                        )
                      : null,
                ),
                if (badge != null)
                  PositionedDirectional(
                    top: 0,
                    end: 0,
                    child: Container(
                      constraints: BoxConstraints(minWidth: tokens.spacing.lg),
                      padding: EdgeInsets.symmetric(
                        horizontal: tokens.spacing.xs,
                        vertical: tokens.spacing.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: tokens.radius.pill,
                      ),
                      child: Text(
                        badge,
                        textAlign: TextAlign.center,
                        style: tokens.typography.mono.copyWith(
                          color: colors.onPrimary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
