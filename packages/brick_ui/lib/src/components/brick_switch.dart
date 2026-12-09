import 'dart:async';

import 'package:brick_ui/src/components/brick_icon_tile.dart';
import 'package:brick_ui/src/feedback/brick_haptics.dart';
import 'package:brick_ui/src/tokens/brick_colors.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickSwitch extends StatelessWidget {
  const new({
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  void _toggle() {
    final onChanged = this.onChanged;
    if (onChanged == null) return;
    unawaited(BrickHaptics.selection());
    onChanged(!value);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final enabled = onChanged != null;
    final width = tokens.spacing.xxl + tokens.spacing.xs;
    final height = tokens.spacing.xl - tokens.spacing.xxs;
    final knob = height - tokens.spacing.xs * 2;
    return Semantics(
      toggled: value,
      enabled: enabled,
      label: semanticLabel,
      onTap: enabled ? _toggle : null,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? _toggle : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: tokens.spacing.minTapTarget,
              minHeight: tokens.spacing.minTapTarget,
            ),
            child: Center(
              widthFactor: 1,
              child: Opacity(
                opacity: enabled ? 1 : 0.45,
                child: AnimatedContainer(
                  duration: tokens.motion.standard,
                  curve: tokens.motion.emphasized,
                  width: width,
                  height: height,
                  padding: EdgeInsets.all(tokens.spacing.xs),
                  decoration: BoxDecoration(
                    color: value ? colors.primary : colors.surfaceContainerHigh,
                    borderRadius: tokens.radius.pill,
                    border: Border.all(
                      color: value ? colors.primary : colors.outline,
                    ),
                  ),
                  child: AnimatedAlign(
                    duration: tokens.motion.standard,
                    curve: tokens.motion.bounce,
                    alignment: value
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.centerStart,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: value ? colors.onPrimary : colors.surfaceRaised,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: colors.scrim.withValues(alpha: 0.18),
                            blurRadius: tokens.spacing.xs,
                            offset: Offset(0, tokens.spacing.xxs / 2),
                          ),
                        ],
                      ),
                      child: SizedBox.square(dimension: knob),
                    ),
                  ),
                ),
              ),
            ),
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
    final tokens = context.brick;
    final colors = tokens.colors;
    final subtitle = this.subtitle;
    final icon = this.icon;
    final onChanged = this.onChanged;
    final enabled = onChanged != null;
    void toggle() {
      if (onChanged == null) return;
      unawaited(BrickHaptics.selection());
      onChanged(!value);
    }

    return MergeSemantics(
      child: Semantics(
        toggled: value,
        enabled: enabled,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: tokens.radius.control,
            onTap: enabled ? toggle : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: tokens.spacing.controlHeight,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: tokens.spacing.sm,
                  vertical: tokens.spacing.xs,
                ),
                child: Row(
                  children: [
                    if (icon != null) ...[
                      BrickIconTile(
                        icon: icon,
                        hue: hue,
                        soft: true,
                        size: tokens.spacing.xl + tokens.spacing.xs,
                      ),
                      SizedBox(width: tokens.spacing.md),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            style: tokens.typography.body.copyWith(
                              color: colors.onSurface,
                              fontWeight: tokens.typography.label.fontWeight,
                            ),
                          ),
                          if (subtitle != null)
                            Text(
                              subtitle,
                              style: tokens.typography.caption.copyWith(
                                color: colors.muted,
                              ),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(width: tokens.spacing.sm),
                    ExcludeSemantics(
                      child: BrickSwitch(value: value, onChanged: onChanged),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
