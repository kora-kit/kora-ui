import 'package:kora_ui/src/tokens/kora_colors.dart';
import 'package:kora_ui/src/tokens/kora_tokens.dart';
import 'package:material_ui/material_ui.dart';

enum KoraTone { neutral, success, warning, danger }

extension KoraToneStyle on KoraTone {
  (Color ink, Color fill) colorsIn(KoraColors colors) => switch (this) {
    KoraTone.neutral => (colors.muted, colors.surfaceContainer),
    KoraTone.success => (colors.success, colors.successContainer),
    KoraTone.warning => (colors.warning, colors.warningContainer),
    KoraTone.danger => (colors.danger, colors.dangerContainer),
  };

  IconData? get defaultIcon => switch (this) {
    KoraTone.neutral => null,
    KoraTone.success => Icons.check_circle_rounded,
    KoraTone.warning => Icons.warning_amber_rounded,
    KoraTone.danger => Icons.error_outline_rounded,
  };
}

class KoraStatusBanner extends StatelessWidget {
  const new({
    required this.message,
    this.tone = KoraTone.neutral,
    this.icon,
    this.action,
    super.key,
  });

  final String message;
  final KoraTone tone;
  final IconData? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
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
