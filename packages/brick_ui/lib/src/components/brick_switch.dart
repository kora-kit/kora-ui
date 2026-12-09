import 'dart:async';

import 'package:brick_ui/src/components/brick_list_item.dart';
import 'package:brick_ui/src/feedback/brick_haptics.dart';
import 'package:brick_ui/src/tokens/brick_colors.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickSwitch extends StatefulWidget {
  const new({
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  State<BrickSwitch> createState() => _BrickSwitchState();
}

class _BrickSwitchState extends State<BrickSwitch> {
  bool _pressed = false;
  double _drag = 0;

  bool get _enabled => widget.onChanged != null;

  void _press(bool pressed) {
    if (_pressed != pressed && mounted) setState(() => _pressed = pressed);
  }

  void _toggle() {
    final onChanged = widget.onChanged;
    _press(false);
    if (onChanged == null) return;
    unawaited(BrickHaptics.selection());
    onChanged(!widget.value);
  }

  void _endDrag(DragEndDetails details) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final towardEnd = (rtl ? -_drag : _drag) > 0;
    _drag = 0;
    towardEnd != widget.value ? _toggle() : _press(false);
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    final enabled = _enabled;
    return Semantics(
      toggled: widget.value,
      enabled: enabled,
      label: widget.semanticLabel,
      onTap: enabled ? _toggle : null,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => _press(true) : null,
          onTapCancel: () => _press(false),
          onTap: enabled ? _toggle : null,
          onHorizontalDragStart: enabled
              ? (_) {
                  _drag = 0;
                  _press(true);
                }
              : null,
          onHorizontalDragUpdate: enabled
              ? (details) => _drag += details.delta.dx
              : null,
          onHorizontalDragEnd: enabled ? _endDrag : null,
          onHorizontalDragCancel: () => _press(false),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: spacing.minTapTarget,
              minHeight: spacing.minTapTarget,
            ),
            child: Center(
              widthFactor: 1,
              child: _SwitchTrack(
                value: widget.value,
                pressed: _pressed,
                enabled: enabled,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SwitchTrack extends StatelessWidget {
  const new({
    required this.value,
    required this.pressed,
    required this.enabled,
  });

  final bool value;
  final bool pressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final motion = tokens.motion;
    final height = spacing.xl - spacing.xxs;
    final knob = height - spacing.xxs * 2;
    final spring = motion.springCurve(motion.springy);
    return AnimatedContainer(
      duration: motion.standard,
      curve: motion.curve,
      width: spacing.xxl + spacing.xs,
      height: height,
      padding: EdgeInsets.all(spacing.xxs),
      decoration: ShapeDecoration(
        color: value ? colors.toggleOn : colors.fillStrong,
        shape: tokens.radius.shape(tokens.radius.pill),
      ),
      child: AnimatedAlign(
        duration: motion.slow,
        curve: spring,
        alignment: value
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: AnimatedContainer(
          duration: motion.standard,
          curve: spring,
          width: pressed ? knob + spacing.sm - spacing.xxs : knob,
          height: knob,
          decoration: ShapeDecoration(
            color: enabled ? colors.onHue : colors.surfaceContainerHigh,
            shape: tokens.radius.shape(tokens.radius.pill),
            shadows: tokens.depth.knob,
          ),
        ),
      ),
    );
  }
}

class BrickSwitchItem extends StatelessWidget {
  const new({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
    this.hue = BrickHue.accent,
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final BrickHue hue;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return MergeSemantics(
      child: Semantics(
        toggled: value,
        enabled: onChanged != null,
        child: BrickListItem(
          title: title,
          subtitle: subtitle,
          icon: icon,
          hue: hue,
          muted: onChanged == null,
          showChevron: false,
          onTap: onChanged == null ? null : () => onChanged(!value),
          trailing: ExcludeSemantics(
            child: BrickSwitch(value: value, onChanged: onChanged),
          ),
        ),
      ),
    );
  }
}
