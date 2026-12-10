part of 'kora_bottom_sheet.dart';

@immutable
class KoraSheetAction<T> {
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
  final KoraHue? hue;
  final bool destructive;
}

class KoraActionSheet<T> extends StatelessWidget {
  const new({
    required this.actions,
    this.title,
    this.message,
    this.cancelLabel,
    super.key,
  });

  final List<KoraSheetAction<T>> actions;
  final String? title;
  final String? message;
  final String? cancelLabel;

  static const List<KoraHue> _hues = [
    KoraHue.cobalt,
    KoraHue.lagoon,
    KoraHue.violet,
    KoraHue.amber,
    KoraHue.green,
    KoraHue.rose,
    KoraHue.indigo,
    KoraHue.ember,
  ];

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required List<KoraSheetAction<T>> actions,
    String? message,
    String? cancelLabel,
  }) {
    final tokens = context.kora;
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
      builder: (_) => KoraActionSheet<T>(
        title: title,
        message: message,
        actions: actions,
        cancelLabel: cancelLabel,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    final message = this.message;
    final plain = [
      for (final action in actions)
        if (!action.destructive) action,
    ];
    final destructive = [
      for (final action in actions)
        if (action.destructive) action,
    ];
    return KoraBottomSheet(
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
            KoraListSection(
              children: [
                for (final (index, action) in plain.indexed)
                  _ActionItem<T>(
                    action: action,
                    hue: action.hue ?? _hues[index % _hues.length],
                  ),
              ],
            ),
          if (destructive.isNotEmpty)
            KoraListSection(
              children: [
                for (final action in destructive)
                  _ActionItem<T>(action: action, hue: KoraHue.ember),
              ],
            ),
        ],
      ),
    );
  }
}

class _ActionItem<T> extends StatelessWidget {
  const new({required this.action, required this.hue});

  final KoraSheetAction<T> action;
  final KoraHue hue;

  @override
  Widget build(BuildContext context) => KoraListItem(
    title: action.label,
    icon: action.icon,
    hue: hue,
    destructive: action.destructive,
    showChevron: false,
    onTap: () => Navigator.of(context).pop(action.value),
  );
}
