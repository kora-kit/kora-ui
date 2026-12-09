part of 'brick_alert.dart';

class _AlertActions<T> extends StatelessWidget {
  const new({required this.actions});

  final List<BrickAlertAction<T>> actions;

  bool _fitsSideBySide(BuildContext context, double width) {
    if (actions.length != 2) return false;
    final tokens = context.brick;
    final room = width / 2 - tokens.spacing.sm * 2;
    for (final action in actions) {
      final painter = TextPainter(
        text: TextSpan(text: action.label, style: tokens.typography.heading),
        textScaler: MediaQuery.textScalerOf(context),
        textDirection: Directionality.of(context),
        maxLines: 1,
      )..layout();
      final fits = painter.width <= room;
      painter.dispose();
      if (!fits) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (_fitsSideBySide(context, constraints.maxWidth)) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _AlertButton<T>(action: actions.first)),
                const _Hairline(vertical: true),
                Expanded(child: _AlertButton<T>(action: actions.last)),
              ],
            ),
          );
        }
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, action) in actions.indexed) ...[
                if (index > 0) const _Hairline(),
                _AlertButton<T>(action: action),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _AlertButton<T> extends StatelessWidget {
  const new({required this.action});

  final BrickAlertAction<T> action;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final spacing = tokens.spacing;
    final colors = tokens.colors;
    final style = action.isDefault
        ? tokens.typography.heading
        : tokens.typography.body;
    return InkWell(
      onTap: () => Navigator.of(context).pop(action.value),
      highlightColor: colors.fill,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: spacing.minTapTarget),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: spacing.sm,
            vertical: spacing.sm + spacing.xxs,
          ),
          child: Center(
            child: Text(
              action.label,
              textAlign: TextAlign.center,
              style: style.copyWith(
                color: action.destructive ? colors.danger : colors.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Hairline extends StatelessWidget {
  const new({this.vertical = false});

  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final line = tokens.spacing.hairline;
    return ColoredBox(
      color: tokens.colors.separator,
      child: SizedBox(
        width: vertical ? line : null,
        height: vertical ? null : line,
      ),
    );
  }
}
