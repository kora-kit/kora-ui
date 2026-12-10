import 'dart:async';

import 'package:kora_ui/src/components/kora_list_item.dart';
import 'package:kora_ui/src/components/kora_list_section.dart';
import 'package:kora_ui/src/feedback/kora_haptics.dart';
import 'package:kora_ui/src/feedback/kora_pressable.dart';
import 'package:kora_ui/src/tokens/kora_colors.dart';
import 'package:kora_ui/src/tokens/kora_tokens.dart';
import 'package:material_ui/material_ui.dart';

enum KoraCheckboxShape { rounded, circle }

enum KoraCheckPlacement { leading, trailing }

class KoraCheckbox extends StatelessWidget {
  const new({
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.shape = KoraCheckboxShape.rounded,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;
  final KoraCheckboxShape shape;

  void _toggle() {
    final onChanged = this.onChanged;
    if (onChanged == null) return;
    unawaited(KoraHaptics.selection());
    onChanged(!value);
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.kora.spacing;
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
  final KoraCheckboxShape shape;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final motion = tokens.motion;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final size = spacing.lg - spacing.xxs;
    final fill = enabled ? colors.primary : colors.tertiary;
    final radius = shape == KoraCheckboxShape.circle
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

class KoraCheckItem extends StatelessWidget {
  const new({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
    this.hue = KoraHue.accent,
    this.placement = KoraCheckPlacement.trailing,
    this.shape = KoraCheckboxShape.rounded,
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final KoraHue hue;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final KoraCheckPlacement placement;
  final KoraCheckboxShape shape;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final enabled = onChanged != null;
    final toggle = enabled ? () => onChanged(!value) : null;
    final box = ExcludeSemantics(
      child: KoraCheckbox(value: value, onChanged: onChanged, shape: shape),
    );
    final leading = placement == KoraCheckPlacement.leading;
    final item = KoraListItem(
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
  final KoraListItem item;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    final scope = KoraListSectionScope.maybeOf(context);
    final radius = scope == null ? tokens.radius.group : BorderRadius.zero;
    final row = KoraPressable(
      onTap: onTap,
      haptic: KoraHapticKind.selection,
      pressStyle: KoraPressStyle.highlight,
      borderRadius: radius,
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: tokens.spacing.xs),
        child: Row(
          children: [
            box,
            Expanded(
              child: KoraListSectionScope(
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
