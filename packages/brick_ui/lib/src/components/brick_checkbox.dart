import 'dart:async';

import 'package:brick_ui/src/components/brick_list_item.dart';
import 'package:brick_ui/src/components/brick_list_section.dart';
import 'package:brick_ui/src/feedback/brick_haptics.dart';
import 'package:brick_ui/src/feedback/brick_pressable.dart';
import 'package:brick_ui/src/tokens/brick_colors.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

enum BrickCheckboxShape { rounded, circle }

enum BrickCheckPlacement { leading, trailing }

class BrickCheckbox extends StatelessWidget {
  const new({
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.shape = BrickCheckboxShape.rounded,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;
  final BrickCheckboxShape shape;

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
      checked: value,
      enabled: enabled,
      label: semanticLabel,
      onTap: enabled ? _toggle : null,
      child: ExcludeSemantics(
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
              child: _CheckMark(value: value, enabled: enabled, shape: shape),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckMark extends StatelessWidget {
  const new({required this.value, required this.enabled, required this.shape});

  final bool value;
  final bool enabled;
  final BrickCheckboxShape shape;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final motion = tokens.motion;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final size = spacing.lg - spacing.xxs;
    final fill = enabled ? colors.primary : colors.tertiary;
    final radius = shape == BrickCheckboxShape.circle
        ? tokens.radius.pill
        : tokens.radius.tiny;
    return AnimatedContainer(
      duration: reduce ? Duration.zero : motion.standard,
      curve: motion.curve,
      width: size,
      height: size,
      decoration: ShapeDecoration(
        color: value ? fill : Colors.transparent,
        shape: tokens.radius.shape(
          radius,
          side: BorderSide(
            color: value ? fill : (enabled ? colors.tertiary : colors.outline),
            width: spacing.hairline * 3,
          ),
        ),
      ),
      child: AnimatedScale(
        scale: value ? 1 : 0,
        duration: reduce ? Duration.zero : motion.slow,
        curve: value ? motion.springCurve(motion.springy) : motion.exit,
        child: Icon(
          Icons.check_rounded,
          size: spacing.md,
          color: colors.onPrimary,
        ),
      ),
    );
  }
}

class BrickCheckItem extends StatelessWidget {
  const new({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
    this.hue = BrickHue.accent,
    this.placement = BrickCheckPlacement.trailing,
    this.shape = BrickCheckboxShape.rounded,
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final BrickHue hue;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final BrickCheckPlacement placement;
  final BrickCheckboxShape shape;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final enabled = onChanged != null;
    final toggle = enabled ? () => onChanged(!value) : null;
    final box = ExcludeSemantics(
      child: BrickCheckbox(value: value, onChanged: onChanged, shape: shape),
    );
    final leading = placement == BrickCheckPlacement.leading;
    final item = BrickListItem(
      title: title,
      subtitle: subtitle,
      icon: icon,
      hue: hue,
      muted: !enabled,
      showChevron: false,
      onTap: leading ? null : toggle,
      trailing: leading ? null : box,
    );
    return MergeSemantics(
      child: Semantics(
        checked: value,
        enabled: enabled,
        child: leading
            ? _LeadingRow(box: box, onTap: toggle, item: item)
            : item,
      ),
    );
  }
}

class _LeadingRow extends StatelessWidget {
  const new({required this.box, required this.onTap, required this.item});

  final Widget box;
  final VoidCallback? onTap;
  final BrickListItem item;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final scope = BrickListSectionScope.maybeOf(context);
    final radius = scope == null ? tokens.radius.group : BorderRadius.zero;
    final row = BrickPressable(
      onTap: onTap,
      haptic: BrickHapticKind.selection,
      pressStyle: BrickPressStyle.highlight,
      borderRadius: radius,
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: tokens.spacing.xs),
        child: Row(
          children: [
            box,
            Expanded(
              child: BrickListSectionScope(
                separated: scope?.separated ?? false,
                child: item,
              ),
            ),
          ],
        ),
      ),
    );
    if (scope != null) return row;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: tokens.colors.surfaceRaised,
        shape: tokens.radius.shape(radius),
      ),
      child: row,
    );
  }
}
