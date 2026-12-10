part of 'kora_avatar.dart';

class _PresenceDot extends StatelessWidget {
  const new({
    required this.presence,
    required this.dimension,
    required this.ring,
  });

  final KoraPresence presence;
  final double dimension;
  final Color ring;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    final colors = tokens.colors;
    final dot = dimension / 4 + tokens.spacing.xxs;
    final color = switch (presence) {
      KoraPresence.online => colors.success,
      KoraPresence.away => colors.warning,
      KoraPresence.busy => colors.danger,
      KoraPresence.offline => colors.muted,
    };
    return DecoratedBox(
      decoration: BoxDecoration(color: ring, shape: BoxShape.circle),
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.xxs),
        child: SizedBox.square(
          dimension: dot,
          child: CustomPaint(
            painter: _PresencePainter(
              presence: presence,
              color: color,
              cut: ring,
              stroke: dot / 4,
            ),
          ),
        ),
      ),
    );
  }
}

class _PresencePainter extends CustomPainter {
  const new({
    required this.presence,
    required this.color,
    required this.cut,
    required this.stroke,
  });

  final KoraPresence presence;
  final Color color;
  final Color cut;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final fill = Paint()..color = color;
    final hollow = presence == KoraPresence.offline;
    canvas.drawCircle(
      center,
      hollow ? radius - stroke / 2 : radius,
      hollow
          ? (Paint()
              ..color = color
              ..style = PaintingStyle.stroke
              ..strokeWidth = stroke)
          : fill,
    );
    final mark = Paint()..color = cut;
    switch (presence) {
      case KoraPresence.busy:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: center, width: radius, height: stroke),
            Radius.circular(stroke),
          ),
          mark,
        );
      case KoraPresence.away:
        canvas.drawCircle(
          center.translate(-radius / 2, -radius / 2),
          radius * 0.7,
          mark,
        );
      case KoraPresence.online || KoraPresence.offline:
        break;
    }
  }

  @override
  bool shouldRepaint(_PresencePainter oldDelegate) =>
      oldDelegate.presence != presence ||
      oldDelegate.color != color ||
      oldDelegate.cut != cut ||
      oldDelegate.stroke != stroke;
}
