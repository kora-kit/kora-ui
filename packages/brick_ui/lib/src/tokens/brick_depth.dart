import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

@immutable
class BrickDepth {
  const new({
    this.card = const [
      BoxShadow(color: Color(0x0A0B0B14), blurRadius: 2, offset: Offset(0, 1)),
      BoxShadow(color: Color(0x0F0B0B14), blurRadius: 16, offset: Offset(0, 4)),
    ],
    this.raised = const [
      BoxShadow(color: Color(0x0F0B0B14), blurRadius: 4, offset: Offset(0, 2)),
      BoxShadow(
        color: Color(0x170B0B14),
        blurRadius: 24,
        offset: Offset(0, 10),
      ),
    ],
    this.floating = const [
      BoxShadow(color: Color(0x140B0B14), blurRadius: 6, offset: Offset(0, 2)),
      BoxShadow(
        color: Color(0x290B0B14),
        blurRadius: 40,
        offset: Offset(0, 16),
      ),
    ],
    this.knob = const [
      BoxShadow(color: Color(0x2E0B0B14), blurRadius: 8, offset: Offset(0, 3)),
    ],
    this.thumb = const [
      BoxShadow(color: Color(0x1F0B0B14), blurRadius: 8, offset: Offset(0, 2)),
      BoxShadow(color: Color(0x0A0B0B14), blurRadius: 1),
    ],
    this.cardEdge = false,
  });

  static const dark = BrickDepth(
    card: [],
    raised: [
      BoxShadow(
        color: Color(0x66000000),
        blurRadius: 24,
        offset: Offset(0, 10),
      ),
    ],
    floating: [
      BoxShadow(
        color: Color(0x80000000),
        blurRadius: 40,
        offset: Offset(0, 16),
      ),
    ],
    knob: [
      BoxShadow(color: Color(0x40000000), blurRadius: 8, offset: Offset(0, 3)),
    ],
    thumb: [
      BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 2)),
    ],
    cardEdge: true,
  );

  final List<BoxShadow> card;
  final List<BoxShadow> raised;
  final List<BoxShadow> floating;
  final List<BoxShadow> knob;
  final List<BoxShadow> thumb;
  final bool cardEdge;
}
