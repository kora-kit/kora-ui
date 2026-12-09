import 'dart:async';

import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

class BrickRollingNumber extends StatelessWidget {
  const new({
    required this.value,
    this.style,
    this.color,
    this.semanticLabel,
    super.key,
  });

  final String value;
  final TextStyle? style;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final base = style ?? tokens.typography.title1;
    final resolved = base.copyWith(
      color: color ?? base.color ?? tokens.colors.onSurface,
      fontFeatures: tokens.typography.mono.fontFeatures,
    );
    final characters = value.characters.toList();
    final length = characters.length;
    return Semantics(
      label: semanticLabel ?? value,
      excludeSemantics: true,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var index = 0; index < length; index++)
              _RollingCharacter(
                key: ValueKey(length - 1 - index),
                character: characters[index],
                style: resolved,
              ),
          ],
        ),
      ),
    );
  }
}

class _RollingCharacter extends StatefulWidget {
  const new({required this.character, required this.style, super.key});

  final String character;
  final TextStyle style;

  @override
  State<_RollingCharacter> createState() => _RollingCharacterState();
}

class _RollingCharacterState extends State<_RollingCharacter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _roll = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  String? _previous;
  double _direction = 1;

  @override
  void didUpdateWidget(_RollingCharacter oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = oldWidget.character;
    final after = widget.character;
    if (before == after) return;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _previous = null;
      _roll.value = 1;
      return;
    }
    final from = int.tryParse(before);
    final to = int.tryParse(after);
    _direction = from != null && to != null && to < from ? -1 : 1;
    _previous = before;
    final simulation = SpringSimulation(context.brick.motion.smooth, 0, 1, 0);
    unawaited(
      _roll.animateWith(simulation).then((_) {
        if (!mounted) return;
        setState(() {
          _previous = null;
          _roll.value = 1;
        });
      }),
    );
  }

  @override
  void dispose() {
    _roll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final previous = _previous;
    final current = Text(widget.character, style: widget.style);
    if (previous == null) return current;
    return ClipRect(
      child: AnimatedBuilder(
        animation: _roll,
        builder: (context, child) {
          final progress = _roll.value;
          return Stack(
            alignment: Alignment.center,
            children: [
              FractionalTranslation(
                translation: Offset(0, (1 - progress) * _direction),
                child: current,
              ),
              FractionalTranslation(
                translation: Offset(0, -progress * _direction),
                child: Text(previous, style: widget.style),
              ),
            ],
          );
        },
      ),
    );
  }
}
