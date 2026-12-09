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
    final (ink, fill) = switch (tone) {
      BrickTone.neutral => (colors.onSurface, colors.surfaceContainerHigh),
      BrickTone.success => (colors.success, colors.successContainer),
      BrickTone.warning => (colors.warning, colors.warningContainer),
      BrickTone.danger => (colors.danger, colors.dangerContainer),
    };
    final icon = this.icon;
    final dot = tokens.spacing.sm;
    return Semantics(
      liveRegion: live,
      label: label,
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: tokens.motion.standard,
          curve: tokens.motion.emphasized,
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spacing.sm + tokens.spacing.xs,
            vertical: tokens.spacing.xs + tokens.spacing.xxs,
          ),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: tokens.radius.pill,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null)
                Icon(icon, size: tokens.spacing.md, color: ink)
              else
                DecoratedBox(
                  decoration: BoxDecoration(color: ink, shape: BoxShape.circle),
                  child: SizedBox.square(dimension: dot),
                ),
              SizedBox(width: tokens.spacing.xs + tokens.spacing.xxs),
              Flexible(
                child: Text(
                  label.toUpperCase(),
                  style: tokens.typography.mono.copyWith(color: ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
