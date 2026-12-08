import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

enum BrickTone { neutral, success, warning, danger }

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
    final accent = switch (tone) {
      BrickTone.neutral => colors.muted,
      BrickTone.success => colors.success,
      BrickTone.warning => colors.warning,
      BrickTone.danger => colors.danger,
    };
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceRaised,
          border: Border(bottom: BorderSide(color: colors.outline)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spacing.md,
            vertical: tokens.spacing.sm,
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: accent, size: tokens.spacing.lg),
                SizedBox(width: tokens.spacing.sm),
              ],
              Expanded(
                child: Text(
                  message,
                  style: tokens.typography.label.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ),
              ?action,
            ],
          ),
        ),
      ),
    );
  }
}
