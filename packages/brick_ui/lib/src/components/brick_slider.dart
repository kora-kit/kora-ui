import 'dart:async';

import 'package:brick_ui/src/feedback/brick_haptics.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickSlider extends StatelessWidget {
  const new({
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.leadingIcon,
    this.trailingIcon,
    this.semanticValue,
    this.valueLabel,
    this.label,
    super.key,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final String semanticLabel;
  final ValueChanged<double>? onChangeEnd;
  final double min;
  final double max;
  final int? divisions;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final String Function(double value)? semanticValue;
  final String? valueLabel;
  final String? label;

  void _change(double next) {
    final onChanged = this.onChanged;
    if (onChanged == null) return;
    if (divisions != null && next != value) {
      unawaited(BrickHaptics.selection());
    }
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final enabled = onChanged != null;
    final leadingIcon = this.leadingIcon;
    final trailingIcon = this.trailingIcon;
    final iconColor = enabled ? colors.muted : colors.tertiary;
    final iconSize = spacing.md + spacing.xxs;
    final knob = (spacing.xl - spacing.xs) / 2;
    final low = min < max ? min : max;
    final high = min < max ? max : min;
    final valueLabel = this.valueLabel;
    final semanticValue =
        this.semanticValue ?? (valueLabel == null ? null : (_) => valueLabel);
    final label = this.label;
    final row = Row(
      children: [
        if (leadingIcon != null)
          ExcludeSemantics(
            child: Icon(leadingIcon, size: iconSize, color: iconColor),
          ),
        Expanded(
          child: MergeSemantics(
            child: Semantics(
              label: semanticLabel,
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: spacing.xs,
                  activeTrackColor: colors.primary,
                  inactiveTrackColor: colors.fillStrong,
                  disabledActiveTrackColor: colors.tertiary,
                  disabledInactiveTrackColor: colors.fill,
                  thumbColor: colors.onHue,
                  disabledThumbColor: colors.surfaceContainerHigh,
                  activeTickMarkColor: Colors.transparent,
                  inactiveTickMarkColor: Colors.transparent,
                  overlayShape: SliderComponentShape.noOverlay,
                  trackShape: const RoundedRectSliderTrackShape(),
                  thumbShape: RoundSliderThumbShape(
                    enabledThumbRadius: knob,
                    disabledThumbRadius: knob,
                    elevation: spacing.xxs,
                    pressedElevation: spacing.xs,
                  ),
                  showValueIndicator: ShowValueIndicator.never,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: spacing.minTapTarget),
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: spacing.sm),
                      child: Slider(
                        value: value.clamp(low, high),
                        min: low,
                        max: high,
                        divisions: divisions,
                        onChanged: enabled ? _change : null,
                        onChangeEnd: onChangeEnd,
                        padding: EdgeInsets.zero,
                        semanticFormatterCallback: semanticValue,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (trailingIcon != null)
          ExcludeSemantics(
            child: Icon(trailingIcon, size: iconSize, color: iconColor),
          ),
        if (valueLabel != null) _Readout(text: valueLabel, enabled: enabled),
      ],
    );
    return label == null ? row : _Titled(title: label, child: row);
  }
}

class _Titled extends StatelessWidget {
  const new({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Text(
            title.toUpperCase(),
            style: tokens.typography.eyebrow.copyWith(
              color: tokens.colors.muted,
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _Readout extends StatelessWidget {
  const new({required this.text, required this.enabled});

  final String text;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    return Padding(
      padding: EdgeInsetsDirectional.only(start: tokens.spacing.sm),
      child: ExcludeSemantics(
        child: Text(
          text,
          textAlign: TextAlign.end,
          maxLines: 1,
          style: tokens.typography.mono.copyWith(
            color: enabled ? colors.onSurface : colors.muted,
          ),
        ),
      ),
    );
  }
}
