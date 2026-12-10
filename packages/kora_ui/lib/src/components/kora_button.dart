import 'package:kora_ui/src/feedback/kora_pressable.dart';
import 'package:kora_ui/src/tokens/kora_tokens.dart';
import 'package:material_ui/material_ui.dart';

part 'kora_button_content.dart';

enum KoraButtonVariant {
  primary,
  secondary,
  quiet,
  danger,
  tonal,
  inverse,
  gray,
  outline,
}

enum KoraButtonSize { large, medium, small }

class KoraButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.variant = KoraButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.size = KoraButtonSize.large,
    this.badge,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final KoraButtonVariant variant;
  final IconData? icon;
  final bool loading;
  final bool expand;
  final KoraButtonSize size;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    final colors = tokens.colors;
    final onPressed = this.onPressed;
    final enabled = onPressed != null && !loading;
    final plain = variant == KoraButtonVariant.quiet;
    final (fill, ink) = switch (variant) {
      _ when onPressed == null && !loading => (
        plain ? null : colors.fill,
        colors.tertiary,
      ),
      KoraButtonVariant.primary => (colors.primary, colors.onPrimary),
      KoraButtonVariant.danger => (colors.danger, colors.onDanger),
      KoraButtonVariant.secondary || KoraButtonVariant.tonal => (
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
      KoraButtonVariant.gray => (colors.fill, colors.onSurface),
      KoraButtonVariant.quiet ||
      KoraButtonVariant.outline => (null, colors.primary),
      KoraButtonVariant.inverse => (colors.onHero, colors.heroStart),
    };
    final (height, radius, text, inset) = _metrics(tokens, size, plain);
    final badge = this.badge;
    final filled = switch (variant) {
      KoraButtonVariant.primary ||
      KoraButtonVariant.danger ||
      KoraButtonVariant.inverse => enabled || loading,
      _ => false,
    };
    void press() {
      KoraPressable.feedback(
        variant == KoraButtonVariant.danger
            ? KoraHapticKind.impact
            : KoraHapticKind.tap,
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
      child: KoraPressScale(
        enabled: enabled,
        opacity: tokens.motion.pressOpacity,
        scale: plain ? 1 : null,
        child: KoraPressable(
          onTap: enabled ? press : null,
          haptic: KoraHapticKind.none,
          pressStyle: KoraPressStyle.none,
          borderRadius: radius,
          child: _ButtonSurface(
            fill: fill,
            border: variant == KoraButtonVariant.outline
                ? BorderSide(
                    color: enabled ? colors.primary : colors.outline,
                    width: tokens.spacing.hairline * 3,
                  )
                : BorderSide.none,
            height: height,
            radius: radius,
            inset: inset,
            expand: expand,
            child: _KoraButtonContent(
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
  KoraTokens tokens,
  KoraButtonSize size,
  bool plain,
) {
  final spacing = tokens.spacing;
  return switch (size) {
    KoraButtonSize.large => (
      plain ? spacing.minTapTarget : spacing.controlHeight,
      tokens.radius.pill,
      plain
          ? tokens.typography.label
          : tokens.typography.callout.copyWith(
              fontWeight: tokens.typography.label.fontWeight,
            ),
      plain ? spacing.sm + spacing.xs : spacing.lg,
    ),
    KoraButtonSize.medium => (
      spacing.controlHeightSmall,
      tokens.radius.pill,
      tokens.typography.label,
      spacing.md,
    ),
    KoraButtonSize.small => (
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
    final tokens = context.kora;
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
