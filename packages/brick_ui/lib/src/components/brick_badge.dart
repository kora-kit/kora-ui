import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

enum BrickBadgeTone { neutral, info, success, warning, danger }

class BrickBadge extends StatelessWidget {
  const new({
    required this.label,
    this.icon,
    this.tone = BrickBadgeTone.neutral,
    super.key,
  });

  final String label;
  final IconData? icon;
  final BrickBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final accent = switch (tone) {
      BrickBadgeTone.neutral => colors.outline,
      BrickBadgeTone.info => colors.primary,
      BrickBadgeTone.success => colors.success,
      BrickBadgeTone.warning => colors.warning,
      BrickBadgeTone.danger => colors.danger,
    };
    final icon = this.icon;
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceRaised,
          borderRadius: tokens.radius.pill,
          border: Border.all(color: accent, width: tokens.spacing.xxs / 2),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spacing.sm,
            vertical: tokens.spacing.xxs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: tokens.spacing.md, color: accent),
                SizedBox(width: tokens.spacing.xs),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.caption.copyWith(
                    color: colors.onSurface,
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
