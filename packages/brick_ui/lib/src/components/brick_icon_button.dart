import 'dart:ui';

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
        : tokens.spacing.minTapTarget - tokens.spacing.xs;
    final radius = square ? tokens.radius.control : tokens.radius.pill;
    final badge = this.badge;
    final image = this.image;
    final enabled = onPressed != null;
    return BrickPressable(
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
              ClipRSuperellipse(
                borderRadius: radius,
                child: BackdropFilter(
                  enabled: !square && image == null,
                  filter: ImageFilter.blur(
                    sigmaX: tokens.materials.thinBlur,
                    sigmaY: tokens.materials.thinBlur,
                  ),
                  child: Container(
                    width: size,
                    height: size,
                    decoration: ShapeDecoration(
                      color: square ? colors.fill : colors.chrome,
                      shape: tokens.radius.shape(radius),
                      image: image == null
                          ? null
                          : DecorationImage(image: image, fit: BoxFit.cover),
                    ),
                    child: image == null
                        ? Icon(
                            icon,
                            color: enabled ? colors.onSurface : colors.tertiary,
                            size: tokens.spacing.md + tokens.spacing.xs,
                          )
                        : null,
                  ),
                ),
              ),
              if (badge != null)
                PositionedDirectional(
                  top: 0,
                  end: 0,
                  child: _IconBadge(text: badge),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    return Container(
      constraints: BoxConstraints(
        minWidth: tokens.spacing.md + tokens.spacing.xs,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.xs + tokens.spacing.xxs,
        vertical: tokens.spacing.xxs,
      ),
      decoration: ShapeDecoration(
        color: colors.primary,
        shape: tokens.radius.shape(
          tokens.radius.pill,
          side: BorderSide(
            color: colors.surface,
            width: tokens.spacing.xxs,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
        ),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: tokens.typography.caption2.copyWith(
          color: colors.onPrimary,
          fontWeight: tokens.typography.label.fontWeight,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
