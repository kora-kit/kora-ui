import 'package:brick_ui/src/feedback/brick_pressable.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickStepper extends StatelessWidget {
  const new({
    required this.value,
    required this.onChanged,
    required this.decreaseLabel,
    required this.increaseLabel,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    super.key,
  });

  final int value;
  final ValueChanged<int>? onChanged;
  final String decreaseLabel;
  final String increaseLabel;
  final int min;
  final int max;
  final int step;

  void _move(int direction) {
    final onChanged = this.onChanged;
    if (onChanged == null) return;
    final next = (value + direction * step).clamp(min, max);
    if (next != value) onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final inset = (spacing.minTapTarget - spacing.controlHeightSmall) / 2;
    final enabled = onChanged != null && step > 0;
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: inset),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: colors.fill,
                shape: tokens.radius.shape(tokens.radius.small),
              ),
            ),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _StepperHalf(
              icon: Icons.remove_rounded,
              label: decreaseLabel,
              onPressed: enabled && value > min ? () => _move(-1) : null,
            ),
            Container(
              width: spacing.hairline * 2,
              height: spacing.md + spacing.xxs,
              color: colors.separator,
            ),
            _StepperHalf(
              icon: Icons.add_rounded,
              label: increaseLabel,
              onPressed: enabled && value < max ? () => _move(1) : null,
            ),
          ],
        ),
      ],
    );
  }
}

class _StepperHalf extends StatelessWidget {
  const new({required this.icon, required this.label, required this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final onPressed = this.onPressed;
    void press() {
      if (onPressed == null) return;
      BrickPressable.feedback(BrickHapticKind.selection);
      onPressed();
    }

    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      onTap: onPressed == null ? null : press,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed == null ? null : press,
        child: BrickPressScale(
          enabled: onPressed != null,
          scale: 1,
          opacity: tokens.motion.pressOpacity,
          child: SizedBox(
            width: spacing.minTapTarget,
            height: spacing.minTapTarget,
            child: Icon(
              icon,
              size: spacing.md + spacing.xs,
              color: onPressed == null ? colors.tertiary : colors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
