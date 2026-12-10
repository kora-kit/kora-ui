import 'package:kora_ui/src/feedback/kora_pressable.dart';
import 'package:kora_ui/src/tokens/kora_tokens.dart';
import 'package:material_ui/material_ui.dart';

class KoraChip extends StatelessWidget {
  const new({
    required this.label,
    this.icon,
    this.selected = false,
    this.onTap,
    super.key,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    return Semantics(
      selected: selected,
      child: KoraPressable(
        onTap: onTap,
        haptic: KoraHapticKind.selection,
        semanticLabel: label,
        borderRadius: tokens.radius.pill,
        child: ExcludeSemantics(
          child: KoraCapsule(
            label: label,
            icon: selected ? Icons.check_rounded : icon,
            selected: selected,
            enabled: onTap != null,
          ),
        ),
      ),
    );
  }
}

class KoraCapsule extends StatelessWidget {
  const new({
    required this.label,
    this.icon,
    this.selected = false,
    this.enabled = true,
    super.key,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final ink = switch ((enabled, selected)) {
      (false, _) => colors.tertiary,
      (true, true) => colors.primary,
      (true, false) => colors.onSurface,
    };
    final icon = this.icon;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: spacing.minTapTarget),
      child: Center(
        heightFactor: 1,
        widthFactor: 1,
        child: AnimatedContainer(
          duration: tokens.motion.standard,
          curve: tokens.motion.curve,
          constraints: BoxConstraints(minHeight: spacing.controlHeightSmall),
          padding: EdgeInsets.symmetric(
            horizontal: spacing.sm + spacing.xs,
            vertical: spacing.xs,
          ),
          decoration: ShapeDecoration(
            color: selected ? colors.primaryTint : colors.fill,
            shape: tokens.radius.shape(tokens.radius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: spacing.md, color: ink),
                SizedBox(width: spacing.xs + spacing.xxs),
              ],
              Flexible(
                child: Text(
                  label,
                  style: tokens.typography.subheadline.copyWith(
                    color: ink,
                    fontWeight: selected
                        ? tokens.typography.label.fontWeight
                        : tokens.typography.caption.fontWeight,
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
