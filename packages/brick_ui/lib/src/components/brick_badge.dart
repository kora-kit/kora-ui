import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

enum BrickBadgeTone { neutral, info, success, warning, danger }

class BrickBadge extends StatelessWidget {
  const new({
    required this.label,
    this.icon,
    this.tone = BrickBadgeTone.neutral,
    this.mono = false,
    super.key,
  });

  final String label;
  final IconData? icon;
  final BrickBadgeTone tone;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final (accent, fill) = switch (tone) {
      BrickBadgeTone.neutral => (colors.muted, colors.surfaceContainer),
      BrickBadgeTone.info => (
        colors.onPrimaryContainer,
        colors.primaryContainer,
      ),
      BrickBadgeTone.success => (colors.success, colors.successContainer),
      BrickBadgeTone.warning => (colors.warning, colors.warningContainer),
      BrickBadgeTone.danger => (colors.danger, colors.dangerContainer),
    };
    final icon = this.icon;
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: fill,
          shape: tokens.radius.shape(tokens.radius.pill),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spacing.sm,
            vertical: tokens.spacing.xxs + tokens.spacing.xxs / 2,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: tokens.spacing.md - tokens.spacing.xxs,
                  color: accent,
                ),
                SizedBox(width: tokens.spacing.xs),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      (mono
                              ? tokens.typography.mono
                              : tokens.typography.caption)
                          .copyWith(
                            color: tone == BrickBadgeTone.neutral
                                ? colors.onSurface
                                : accent,
                            fontWeight: tokens.typography.label.fontWeight,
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
