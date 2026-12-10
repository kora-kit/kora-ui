import 'package:kora_ui/src/feedback/kora_pressable.dart';
import 'package:kora_ui/src/tokens/kora_tokens.dart';
import 'package:material_ui/material_ui.dart';

enum KoraRoundTone { neutral, accent, danger, success }

class KoraRoundButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.tone = KoraRoundTone.neutral,
    this.large = false,
    this.showLabel = true,
    this.haptic = KoraHapticKind.impact,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final KoraRoundTone tone;
  final bool large;
  final bool showLabel;
  final KoraHapticKind haptic;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    final colors = tokens.colors;
    final onPressed = this.onPressed;
    final (fill, ink) = switch (tone) {
      _ when onPressed == null => (colors.fill, colors.tertiary),
      KoraRoundTone.neutral => (colors.chrome, colors.onSurface),
      KoraRoundTone.accent => (colors.primary, colors.onPrimary),
      KoraRoundTone.danger => (colors.dangerContainer, colors.danger),
      KoraRoundTone.success => (colors.successContainer, colors.success),
    };
    final size = large
        ? tokens.spacing.xxxl + tokens.spacing.sm
        : tokens.spacing.controlHeight + tokens.spacing.xs;
    return KoraPressable(
      onTap: onPressed,
      haptic: haptic,
      semanticLabel: label,
      borderRadius: tokens.radius.card,
      child: ExcludeSemantics(
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: tokens.motion.standard,
                curve: tokens.motion.curve,
                width: size,
                height: size,
                decoration: ShapeDecoration(
                  color: fill,
                  shape: const CircleBorder(),
                ),
                child: Icon(icon, color: ink, size: size * 0.42),
              ),
              if (showLabel) ...[
                SizedBox(height: tokens.spacing.xs + tokens.spacing.xxs),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: tokens.typography.caption.copyWith(
                    color: onPressed == null ? colors.tertiary : colors.muted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
