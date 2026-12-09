import 'dart:async';

import 'package:brick_ui/src/feedback/brick_haptics.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

enum BrickHapticKind { none, selection, tap, impact }

enum BrickPressStyle { scale, dim, highlight, none }

class BrickPressScale extends StatefulWidget {
  const new({
    required this.child,
    this.enabled = true,
    this.scale,
    this.opacity,
    super.key,
  });

  final Widget child;
  final bool enabled;
  final double? scale;
  final double? opacity;

  @override
  State<BrickPressScale> createState() => _BrickPressScaleState();
}

class _BrickPressScaleState extends State<BrickPressScale> {
  bool _pressed = false;
  Offset? _origin;

  void _set(bool pressed) {
    if (_pressed != pressed && mounted) setState(() => _pressed = pressed);
  }

  void _down(PointerDownEvent event) {
    _origin = event.position;
    _set(true);
  }

  void _move(PointerMoveEvent event) {
    final origin = _origin;
    if (origin == null) return;
    if ((event.position - origin).distance > kTouchSlop) {
      _origin = null;
      _set(false);
    }
  }

  void _up() {
    _origin = null;
    _set(false);
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.brick.motion;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final pressed = _pressed && widget.enabled;
    final scale = widget.scale ?? motion.pressScale;
    final opacity = widget.opacity ?? 1;
    return Listener(
      onPointerDown: widget.enabled ? _down : null,
      onPointerMove: _move,
      onPointerUp: (_) => _up(),
      onPointerCancel: (_) => _up(),
      child: AnimatedOpacity(
        opacity: pressed ? opacity : 1,
        duration: pressed ? Duration.zero : motion.standard,
        curve: motion.curve,
        child: AnimatedScale(
          scale: pressed && !reduce ? scale : 1,
          duration: pressed ? motion.fast : motion.slow,
          curve: pressed ? motion.curve : motion.springCurve(motion.springy),
          child: widget.child,
        ),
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
    this.pressStyle = BrickPressStyle.scale,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;
  final BrickHapticKind haptic;
  final BorderRadius? borderRadius;
  final BrickPressStyle pressStyle;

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
    final tokens = context.brick;
    final onTap = this.onTap;
    final onLongPress = this.onLongPress;
    final radius = borderRadius ?? tokens.radius.card;
    final active = onTap != null || onLongPress != null;
    final scaled = pressStyle == BrickPressStyle.scale;
    final dimmed = pressStyle == BrickPressStyle.dim;
    return Semantics(
      button: onTap != null,
      enabled: onTap != null,
      label: semanticLabel,
      child: BrickPressScale(
        enabled: active && (scaled || dimmed),
        scale: scaled ? null : 1,
        opacity: dimmed ? tokens.motion.pressOpacity : null,
        child: Material(
          type: MaterialType.transparency,
          shape: tokens.radius.shape(radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: tokens.radius.shape(radius),
            splashFactory: NoSplash.splashFactory,
            overlayColor: _BrickPressOverlay(
              pressed: pressStyle == BrickPressStyle.highlight
                  ? tokens.colors.fill
                  : null,
              focused: tokens.colors.primaryTint,
            ),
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

class _BrickPressOverlay extends WidgetStateProperty<Color?> {
  new({required this.pressed, required this.focused});

  final Color? pressed;
  final Color focused;

  @override
  Color? resolve(Set<WidgetState> states) {
    if (states.contains(WidgetState.pressed)) {
      return pressed ?? Colors.transparent;
    }
    if (states.contains(WidgetState.focused)) return focused;
    if (states.contains(WidgetState.hovered)) return pressed;
    return Colors.transparent;
  }
}
