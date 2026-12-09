import 'dart:async';

import 'package:brick_ui/src/feedback/brick_haptics.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

enum BrickHapticKind { none, selection, tap, impact }

class BrickPressScale extends StatefulWidget {
  const new({required this.child, this.enabled = true, super.key});

  final Widget child;
  final bool enabled;

  @override
  State<BrickPressScale> createState() => _BrickPressScaleState();
}

class _BrickPressScaleState extends State<BrickPressScale> {
  bool _pressed = false;

  void _set(bool pressed) {
    if (_pressed != pressed && mounted) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.brick.motion;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Listener(
      onPointerDown: widget.enabled ? (_) => _set(true) : null,
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _pressed && !reduce ? motion.pressScale : 1,
        duration: _pressed ? motion.fast : motion.slow,
        curve: _pressed ? motion.curve : motion.bounce,
        child: widget.child,
      ),
    );
  }
}

class BrickPressable extends StatelessWidget {
  const new({
    required this.child,
    required this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.haptic = BrickHapticKind.tap,
    this.borderRadius,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;
  final BrickHapticKind haptic;
  final BorderRadius? borderRadius;

  static void feedback(BrickHapticKind kind) {
    final pending = switch (kind) {
      BrickHapticKind.none => null,
      BrickHapticKind.selection => BrickHaptics.selection(),
      BrickHapticKind.tap => BrickHaptics.tap(),
      BrickHapticKind.impact => BrickHaptics.impact(),
    };
    if (pending != null) unawaited(pending);
  }

  @override
  Widget build(BuildContext context) {
    final onTap = this.onTap;
    final onLongPress = this.onLongPress;
    final radius = borderRadius ?? context.brick.radius.card;
    return Semantics(
      button: onTap != null,
      enabled: onTap != null,
      label: semanticLabel,
      child: BrickPressScale(
        enabled: onTap != null || onLongPress != null,
        child: Material(
          type: MaterialType.transparency,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap == null
                ? null
                : () {
                    feedback(haptic);
                    onTap();
                  },
            onLongPress: onLongPress == null
                ? null
                : () {
                    feedback(BrickHapticKind.impact);
                    onLongPress();
                  },
            child: child,
          ),
        ),
      ),
    );
  }
}
