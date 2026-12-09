import 'package:brick_ui/src/feedback/brick_pressable.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

part 'brick_button_content.dart';

enum BrickButtonVariant {
  primary,
  secondary,
  quiet,
  danger,
  tonal,
  inverse,
  gray,
  outline,
}

enum BrickButtonSize { large, medium, small }

class BrickButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.variant = BrickButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.size = BrickButtonSize.large,
    this.badge,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final BrickButtonVariant variant;
  final IconData? icon;
  final bool loading;
  final bool expand;
  final BrickButtonSize size;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final onPressed = this.onPressed;
    final enabled = onPressed != null && !loading;
    final plain = variant == BrickButtonVariant.quiet;
    final (fill, ink) = switch (variant) {
      _ when onPressed == null && !loading => (
        plain ? null : colors.fill,
        colors.tertiary,
      ),
      BrickButtonVariant.primary => (colors.primary, colors.onPrimary),
      BrickButtonVariant.danger => (colors.danger, colors.onDanger),
      BrickButtonVariant.secondary || BrickButtonVariant.tonal => (
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
      BrickButtonVariant.gray => (colors.fill, colors.onSurface),
      BrickButtonVariant.quiet ||
      BrickButtonVariant.outline => (null, colors.primary),
      BrickButtonVariant.inverse => (colors.onHero, colors.heroStart),
    };
    final (height, radius, text, inset) = _metrics(tokens, size, plain);
    final badge = this.badge;
    final filled = switch (variant) {
      BrickButtonVariant.primary ||
      BrickButtonVariant.danger ||
      BrickButtonVariant.inverse => enabled || loading,
      _ => false,
    };
    void press() {
      BrickPressable.feedback(
        variant == BrickButtonVariant.danger
            ? BrickHapticKind.impact
            : BrickHapticKind.tap,
      );
      onPressed?.call();
    }

    final button = Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: badge == null ? label : '$label, $badge',
      onTap: enabled ? press : null,
      excludeSemantics: true,
      child: BrickPressScale(
        enabled: enabled,
        opacity: tokens.motion.pressOpacity,
        scale: plain ? 1 : null,
        child: BrickPressable(
          onTap: enabled ? press : null,
          haptic: BrickHapticKind.none,
          pressStyle: BrickPressStyle.none,
          borderRadius: radius,
          child: _ButtonSurface(
            fill: fill,
            border: variant == BrickButtonVariant.outline
                ? BorderSide(
                    color: enabled ? colors.primary : colors.outline,
                    width: tokens.spacing.hairline * 3,
                  )
                : BorderSide.none,
            height: height,
            radius: radius,
            inset: inset,
            expand: expand,
            child: _BrickButtonContent(
              label: label,
              icon: icon,
              loading: loading,
              color: ink,
              style: text,
              badge: badge == null
                  ? null
                  : _ButtonBadge(
                      label: badge,
                      ink: ink,
                      filled: filled,
                      enabled: enabled,
                    ),
            ),
          ),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

(double, BorderRadius, TextStyle, double) _metrics(
  BrickTokens tokens,
  BrickButtonSize size,
  bool plain,
) {
  final spacing = tokens.spacing;
  return switch (size) {
    BrickButtonSize.large => (
      plain ? spacing.minTapTarget : spacing.controlHeight,
      tokens.radius.pill,
      plain
          ? tokens.typography.label
          : tokens.typography.callout.copyWith(
              fontWeight: tokens.typography.label.fontWeight,
            ),
      plain ? spacing.sm + spacing.xs : spacing.lg,
    ),
    BrickButtonSize.medium => (
      spacing.controlHeightSmall,
      tokens.radius.pill,
      tokens.typography.label,
      spacing.md,
    ),
    BrickButtonSize.small => (
      spacing.controlHeightSmall - spacing.sm,
      tokens.radius.pill,
      tokens.typography.footnote.copyWith(
        fontWeight: tokens.typography.label.fontWeight,
      ),
      spacing.sm + spacing.xs,
    ),
  };
}

class _ButtonSurface extends StatelessWidget {
  const new({
    required this.fill,
    required this.border,
    required this.height,
    required this.radius,
    required this.inset,
    required this.expand,
    required this.child,
  });

  final Color? fill;
  final BorderSide border;
  final double height;
  final BorderRadius radius;
  final double inset;
  final bool expand;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final spacing = tokens.spacing;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: spacing.minTapTarget,
        minHeight: spacing.minTapTarget,
      ),
      child: Center(
        widthFactor: expand ? null : 1,
        heightFactor: 1,
        child: AnimatedContainer(
          duration: tokens.motion.fast,
          curve: tokens.motion.curve,
          width: expand ? double.infinity : null,
          constraints: BoxConstraints(minHeight: height),
          padding: EdgeInsets.symmetric(
            horizontal: inset,
            vertical: spacing.xs,
          ),
          decoration: ShapeDecoration(
            color: fill ?? Colors.transparent,
            shape: tokens.radius.shape(radius, side: border),
          ),
          child: child,
        ),
      ),
    );
  }
}
