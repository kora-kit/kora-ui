import 'package:brick_ui/src/tokens/brick_colors.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

enum BrickTone { neutral, success, warning, danger }

extension BrickToneStyle on BrickTone {
  (Color ink, Color fill) colorsIn(BrickColors colors) => switch (this) {
    BrickTone.neutral => (colors.muted, colors.surfaceContainer),
    BrickTone.success => (colors.success, colors.successContainer),
    BrickTone.warning => (colors.warning, colors.warningContainer),
    BrickTone.danger => (colors.danger, colors.dangerContainer),
  };

  IconData? get defaultIcon => switch (this) {
    BrickTone.neutral => null,
    BrickTone.success => Icons.check_circle_rounded,
    BrickTone.warning => Icons.warning_amber_rounded,
    BrickTone.danger => Icons.error_outline_rounded,
  };
}

class BrickStatusBanner extends StatelessWidget {
  const new({
    required this.message,
    this.tone = BrickTone.neutral,
    this.icon,
    this.action,
    super.key,
  });

  final String message;
  final BrickTone tone;
  final IconData? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final (accent, fill) = tone.colorsIn(colors);
    final icon = this.icon ?? tone.defaultIcon;
    final action = this.action;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.md,
          vertical: spacing.xs,
        ),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: fill,
            shape: tokens.radius.shape(tokens.radius.group),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: spacing.md - spacing.xxs,
              vertical: spacing.sm + spacing.xs,
            ),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, color: accent, size: spacing.lg - spacing.xxs),
                  SizedBox(width: spacing.sm + spacing.xxs),
                ],
                Expanded(
                  child: Text(
                    message,
                    style: tokens.typography.subheadline.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (action != null) ...[SizedBox(width: spacing.sm), action],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
