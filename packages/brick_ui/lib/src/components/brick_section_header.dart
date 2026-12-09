import 'package:brick_ui/src/feedback/brick_pressable.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickSectionHeader extends StatelessWidget {
  const new({
    required this.title,
    this.detail,
    this.action,
    this.actionLabel,
    this.onAction,
    this.eyebrow,
    super.key,
  });

  final String title;
  final String? detail;
  final Widget? action;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? eyebrow;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final detail = this.detail;
    final actionLabel = this.actionLabel;
    final eyebrow = this.eyebrow;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        top: actionLabel == null && action == null
            ? tokens.spacing.lg
            : tokens.spacing.sm,
        bottom: tokens.spacing.xs + tokens.spacing.xxs,
        start: tokens.spacing.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (eyebrow != null)
                    Text(
                      eyebrow.toUpperCase(),
                      style: tokens.typography.eyebrow.copyWith(
                        color: tokens.colors.primary,
                      ),
                    ),
                  Text(
                    title,
                    style: eyebrow == null
                        ? tokens.typography.footnote.copyWith(
                            color: tokens.colors.muted,
                            fontWeight: tokens.typography.label.fontWeight,
                          )
                        : tokens.typography.title3.copyWith(
                            color: tokens.colors.onSurface,
                            fontWeight: tokens.typography.heading.fontWeight,
                          ),
                  ),
                  if (detail != null)
                    Text(
                      detail,
                      style: tokens.typography.footnote.copyWith(
                        color: tokens.colors.muted,
                      ),
                    ),
                ],
              ),
            ),
          ),
          ?action,
          if (actionLabel != null)
            _ActionLink(label: actionLabel, onTap: onAction),
        ],
      ),
    );
  }
}

class _ActionLink extends StatelessWidget {
  const new({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final enabled = onTap != null;
    return BrickPressable(
      onTap: onTap,
      haptic: BrickHapticKind.selection,
      pressStyle: BrickPressStyle.dim,
      borderRadius: tokens.radius.small,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: tokens.spacing.minTapTarget,
          minWidth: tokens.spacing.minTapTarget,
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: tokens.spacing.sm,
          ),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: tokens.typography.subheadline.copyWith(
                color: enabled ? tokens.colors.primary : tokens.colors.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
