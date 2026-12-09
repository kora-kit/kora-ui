import 'package:brick_ui/src/components/brick_status_banner.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickStatusChip extends StatelessWidget {
  const new({
    required this.label,
    this.tone = BrickTone.neutral,
    this.icon,
    this.live = false,
    super.key,
  });

  final String label;
  final BrickTone tone;
  final IconData? icon;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final (ink, fill) = switch (tone) {
      BrickTone.neutral => (colors.onSurface, colors.surfaceContainerHigh),
      _ => tone.colorsIn(colors),
    };
    final icon = this.icon;
    return Semantics(
      liveRegion: live,
      label: label,
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: tokens.motion.standard,
          curve: tokens.motion.springCurve(tokens.motion.smooth),
          padding: EdgeInsets.symmetric(
            horizontal: spacing.sm + spacing.xs,
            vertical: spacing.xs + spacing.xxs,
          ),
          decoration: ShapeDecoration(
            color: fill,
            shape: const StadiumBorder(),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null)
                Icon(icon, size: spacing.md, color: ink)
              else
                DecoratedBox(
                  decoration: BoxDecoration(color: ink, shape: BoxShape.circle),
                  child: SizedBox.square(dimension: spacing.sm - spacing.xxs),
                ),
              SizedBox(width: spacing.xs + spacing.xxs),
              Flexible(
                child: Text(
                  label.toUpperCase(),
                  style: tokens.typography.caption2.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w700,
                    letterSpacing: tokens.typography.mono.letterSpacing,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
