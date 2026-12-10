import 'dart:async';

import 'package:kora_ui/src/feedback/kora_haptics.dart';
import 'package:kora_ui/src/tokens/kora_tokens.dart';
import 'package:material_ui/material_ui.dart';

enum KoraRatingSize { small, medium }

enum KoraRatingTone { warning, primary }

class KoraRating extends StatelessWidget {
  const new({
    required this.value,
    required this.semanticLabel,
    this.onChanged,
    this.max = 5,
    this.size = KoraRatingSize.medium,
    this.tone = KoraRatingTone.warning,
    this.readOnly = false,
    this.semanticValue,
    super.key,
  });

  final int value;
  final String semanticLabel;
  final ValueChanged<int>? onChanged;
  final int max;
  final KoraRatingSize size;
  final KoraRatingTone tone;
  final bool readOnly;
  final String Function(int value)? semanticValue;

  int get _count => max < 1 ? 1 : max;

  int get _current => value.clamp(0, _count);

  bool get _interactive => !readOnly && onChanged != null;

  void _set(int next) {
    final onChanged = this.onChanged;
    final clamped = next.clamp(0, _count);
    if (onChanged == null || clamped == _current) return;
    unawaited(KoraHaptics.selection());
    onChanged(clamped);
  }

  @override
  Widget build(BuildContext context) {
    final current = _current;
    final interactive = _interactive;
    final format = semanticValue;
    final canRaise = interactive && current < _count;
    final canLower = interactive && current > 0;
    return Semantics(
      slider: interactive,
      readOnly: !interactive,
      label: semanticLabel,
      value: format?.call(current),
      increasedValue: canRaise ? format?.call(current + 1) : null,
      decreasedValue: canLower ? format?.call(current - 1) : null,
      onIncrease: canRaise ? () => _set(current + 1) : null,
      onDecrease: canLower ? () => _set(current - 1) : null,
      child: ExcludeSemantics(
        child: _Stars(
          count: _count,
          value: current,
          size: size,
          tone: tone,
          onPick: interactive ? _set : null,
        ),
      ),
    );
  }
}

class _Stars extends StatelessWidget {
  const new({
    required this.count,
    required this.value,
    required this.size,
    required this.tone,
    required this.onPick,
  });

  final int count;
  final int value;
  final KoraRatingSize size;
  final KoraRatingTone tone;
  final ValueChanged<int>? onPick;

  @override
  Widget build(BuildContext context) {
    final spacing = context.kora.spacing;
    final icon = size == KoraRatingSize.small
        ? spacing.md + spacing.xxs
        : spacing.xl - spacing.xxs;
    final pick = onPick;
    final cell = pick == null
        ? icon + spacing.xxs * 2
        : (icon + spacing.sm > spacing.minTapTarget
              ? icon + spacing.sm
              : spacing.minTapTarget);
    final height = pick == null ? icon : spacing.minTapTarget;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    int at(Offset local) {
      final width = cell * count;
      final x = rtl ? width - local.dx : local.dx;
      return (x / cell).ceil().clamp(1, count);
    }

    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= count; i++)
          SizedBox(
            width: cell,
            height: height,
            child: Center(
              child: _Star(filled: i <= value, size: icon, tone: tone),
            ),
          ),
      ],
    );
    if (pick == null) return row;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: (details) => pick(at(details.localPosition)),
      onHorizontalDragStart: (details) => pick(at(details.localPosition)),
      onHorizontalDragUpdate: (details) => pick(at(details.localPosition)),
      child: row,
    );
  }
}

class _Star extends StatelessWidget {
  const new({required this.filled, required this.size, required this.tone});

  final bool filled;
  final double size;
  final KoraRatingTone tone;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    final colors = tokens.colors;
    final motion = tokens.motion;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final hue = tone == KoraRatingTone.primary
        ? colors.primary
        : colors.warning;
    return AnimatedSwitcher(
      duration: reduce ? Duration.zero : motion.slow,
      switchInCurve: motion.springCurve(motion.springy),
      switchOutCurve: motion.exit,
      transitionBuilder: (child, animation) =>
          ScaleTransition(scale: animation, child: child),
      child: Icon(
        filled ? Icons.star_rounded : Icons.star_outline_rounded,
        key: ValueKey(filled),
        size: size,
        color: filled ? hue : colors.tertiary,
      ),
    );
  }
}
