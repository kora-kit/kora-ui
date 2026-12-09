part of 'brick_bottom_sheet.dart';

@immutable
class BrickSheetAction<T> {
  const new({
    required this.value,
    required this.label,
    this.icon,
    this.hue,
    this.destructive = false,
  });

  final T value;
  final String label;
  final IconData? icon;
  final BrickHue? hue;
  final bool destructive;
}

class BrickActionSheet<T> extends StatelessWidget {
  const new({
    required this.actions,
    this.title,
    this.message,
    this.cancelLabel,
    super.key,
  });

  final List<BrickSheetAction<T>> actions;
  final String? title;
  final String? message;
  final String? cancelLabel;

  static const List<BrickHue> _hues = [
    BrickHue.cobalt,
    BrickHue.lagoon,
    BrickHue.violet,
    BrickHue.amber,
    BrickHue.green,
    BrickHue.rose,
    BrickHue.indigo,
    BrickHue.ember,
  ];

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required List<BrickSheetAction<T>> actions,
    String? message,
    String? cancelLabel,
  }) {
    final tokens = context.brick;
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: false,
      elevation: 0,
      backgroundColor: tokens.colors.surface,
      barrierColor: tokens.colors.scrim,
      shape: RoundedRectangleBorder(borderRadius: tokens.radius.sheet),
      clipBehavior: Clip.antiAlias,
      sheetAnimationStyle: _sheetMotion(tokens),
      builder: (_) => BrickActionSheet<T>(
        title: title,
        message: message,
        actions: actions,
        cancelLabel: cancelLabel,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final message = this.message;
    final plain = [
      for (final action in actions)
        if (!action.destructive) action,
    ];
    final destructive = [
      for (final action in actions)
        if (action.destructive) action,
    ];
    return BrickBottomSheet(
      title: title ?? '',
      closeLabel: cancelLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (message != null)
            Padding(
              padding: EdgeInsets.only(bottom: tokens.spacing.sm),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: tokens.typography.footnote.copyWith(
                  color: tokens.colors.muted,
                ),
              ),
            ),
          if (plain.isNotEmpty)
            BrickListSection(
              children: [
                for (final (index, action) in plain.indexed)
                  _ActionItem<T>(
                    action: action,
                    hue: action.hue ?? _hues[index % _hues.length],
                  ),
              ],
            ),
          if (destructive.isNotEmpty)
            BrickListSection(
              children: [
                for (final action in destructive)
                  _ActionItem<T>(action: action, hue: BrickHue.ember),
              ],
            ),
        ],
      ),
    );
  }
}

class _ActionItem<T> extends StatelessWidget {
  const new({required this.action, required this.hue});

  final BrickSheetAction<T> action;
  final BrickHue hue;

  @override
  Widget build(BuildContext context) => BrickListItem(
    title: action.label,
    icon: action.icon,
    hue: hue,
    destructive: action.destructive,
    showChevron: false,
    onTap: () => Navigator.of(context).pop(action.value),
  );
}
