import 'package:brick_ui/src/feedback/brick_pressable.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

enum BrickButtonVariant { primary, secondary, quiet, danger, tonal, inverse }

class BrickButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.variant = BrickButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expand = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final BrickButtonVariant variant;
  final IconData? icon;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final (background, foreground) = switch (variant) {
      BrickButtonVariant.primary => (colors.primary, colors.onPrimary),
      BrickButtonVariant.danger => (colors.danger, colors.onDanger),
      BrickButtonVariant.tonal => (
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
      BrickButtonVariant.secondary => (
        colors.surfaceContainer,
        colors.onSurface,
      ),
      BrickButtonVariant.quiet => (null, colors.primary),
      BrickButtonVariant.inverse => (colors.onHero, colors.heroStart),
    };
    final quiet = variant == BrickButtonVariant.quiet;
    final height = quiet
        ? tokens.spacing.minTapTarget
        : tokens.spacing.controlHeight - tokens.spacing.xs;
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(tokens.spacing.minTapTarget, height),
      ),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: quiet ? tokens.spacing.md : tokens.spacing.lg,
          vertical: tokens.spacing.sm,
        ),
      ),
      textStyle: WidgetStatePropertyAll(tokens.typography.label),
      backgroundColor: WidgetStatePropertyAll(background),
      foregroundColor: WidgetStatePropertyAll(foreground),
      overlayColor: WidgetStatePropertyAll(foreground.withValues(alpha: 0.08)),
      elevation: const WidgetStatePropertyAll(0),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: tokens.radius.pill),
      ),
    );
    final onPressed = this.onPressed;
    final button = AnimatedOpacity(
      opacity: onPressed == null && !loading ? 0.45 : 1,
      duration: tokens.motion.fast,
      child: BrickPressScale(
        enabled: onPressed != null && !loading,
        child: TextButton(
          style: style,
          onPressed: loading || onPressed == null
              ? null
              : () {
                  BrickPressable.feedback(
                    variant == BrickButtonVariant.danger
                        ? BrickHapticKind.impact
                        : BrickHapticKind.tap,
                  );
                  onPressed();
                },
          child: _BrickButtonContent(
            label: label,
            icon: icon,
            loading: loading,
            color: foreground,
          ),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class _BrickButtonContent extends StatelessWidget {
  const new({
    required this.label,
    required this.icon,
    required this.loading,
    required this.color,
  });

  final String label;
  final IconData? icon;
  final bool loading;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    final iconSize = spacing.md + spacing.xs;
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox.square(
            dimension: iconSize,
            child: CircularProgressIndicator(
              strokeWidth: spacing.xxs,
              color: color,
            ),
          )
        else if (icon != null)
          Icon(icon, size: iconSize, color: color),
        if (loading || icon != null) SizedBox(width: spacing.sm),
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
  }
}
