import 'package:kora_ui/src/tokens/kora_tokens.dart';
import 'package:material_ui/material_ui.dart';

enum KoraBadgeTone { neutral, info, success, warning, danger }

class KoraBadge extends StatelessWidget {
  const new({
    required this.label,
    this.icon,
    this.tone = KoraBadgeTone.neutral,
    this.mono = false,
    super.key,
  });

  final String label;
  final IconData? icon;
  final KoraBadgeTone tone;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    final colors = tokens.colors;
    final (accent, fill) = switch (tone) {
      KoraBadgeTone.neutral => (colors.muted, colors.surfaceContainer),
      KoraBadgeTone.info => (
        colors.onPrimaryContainer,
        colors.primaryContainer,
      ),
      KoraBadgeTone.success => (colors.success, colors.successContainer),
      KoraBadgeTone.warning => (colors.warning, colors.warningContainer),
      KoraBadgeTone.danger => (colors.danger, colors.dangerContainer),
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
                            color: tone == KoraBadgeTone.neutral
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
