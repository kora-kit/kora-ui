import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

enum BrickButtonVariant { primary, secondary, quiet, danger }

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
    final (background, foreground, border) = switch (variant) {
      BrickButtonVariant.primary => (colors.primary, colors.onPrimary, null),
      BrickButtonVariant.danger => (colors.danger, colors.onDanger, null),
      BrickButtonVariant.secondary => (
        colors.surfaceRaised,
        colors.onSurface,
        colors.outline,
      ),
      BrickButtonVariant.quiet => (null, colors.primary, null),
    };
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(tokens.spacing.minTapTarget, tokens.spacing.minTapTarget),
      ),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: tokens.spacing.lg,
          vertical: tokens.spacing.sm,
        ),
      ),
      textStyle: WidgetStatePropertyAll(tokens.typography.label),
      backgroundColor: WidgetStatePropertyAll(background),
      foregroundColor: WidgetStatePropertyAll(foreground),
      elevation: const WidgetStatePropertyAll(0),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: tokens.radius.control,
          side: border == null ? BorderSide.none : BorderSide(color: border),
        ),
      ),
    );
    final button = Opacity(
      opacity: onPressed == null && !loading ? 0.5 : 1,
      child: TextButton(
        style: style,
        onPressed: loading ? null : onPressed,
        child: _BrickButtonContent(
          label: label,
          icon: icon,
          loading: loading,
          color: foreground,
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
