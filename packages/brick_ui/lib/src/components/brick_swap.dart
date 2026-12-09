import 'dart:async';

import 'package:brick_ui/src/feedback/brick_haptics.dart';
import 'package:brick_ui/src/feedback/brick_pressable.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickSwap extends StatelessWidget {
  const new({
    required this.value,
    required this.onIcon,
    required this.offIcon,
    required this.onChanged,
    required this.semanticLabel,
    this.size,
    super.key,
  });

  final bool value;
  final IconData onIcon;
  final IconData offIcon;
  final ValueChanged<bool>? onChanged;
  final String semanticLabel;
  final double? size;

  void _toggle() {
    final onChanged = this.onChanged;
    if (onChanged == null) return;
    unawaited(BrickHaptics.selection());
    onChanged(!value);
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    final enabled = onChanged != null;
    return Semantics(
      toggled: value,
      enabled: enabled,
      label: semanticLabel,
      onTap: enabled ? _toggle : null,
      child: ExcludeSemantics(
        child: BrickPressScale(
          enabled: enabled,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? _toggle : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: spacing.minTapTarget,
                minHeight: spacing.minTapTarget,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: _SwapFace(
                  value: value,
                  icon: value ? onIcon : offIcon,
                  size: size ?? spacing.lg,
                  enabled: enabled,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SwapFace extends StatelessWidget {
  const new({
    required this.value,
    required this.icon,
    required this.size,
    required this.enabled,
  });

  final bool value;
  final IconData icon;
  final double size;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final motion = tokens.motion;
    final colors = tokens.colors;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final quarter = (rtl ? -1 : 1) * (value ? -0.25 : 0.25);
    final spring = motion.springCurve(motion.springy);
    return AnimatedSwitcher(
      duration: reduce ? Duration.zero : motion.slow,
      reverseDuration: reduce ? Duration.zero : motion.fast,
      transitionBuilder: (child, animation) {
        final bouncy = CurvedAnimation(parent: animation, curve: spring);
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: motion.curve),
          child: RotationTransition(
            turns: Tween<double>(begin: quarter, end: 0).animate(bouncy),
            child: ScaleTransition(scale: bouncy, child: child),
          ),
        );
      },
      child: Icon(
        icon,
        key: ValueKey(value),
        size: size,
        color: enabled ? colors.onSurface : colors.tertiary,
      ),
    );
  }
}
