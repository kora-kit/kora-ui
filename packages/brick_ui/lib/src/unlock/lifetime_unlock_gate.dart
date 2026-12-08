import 'package:brick_ui/src/components/brick_button.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:brick_ui/src/unlock/lifetime_unlock.dart';
import 'package:material_ui/material_ui.dart';

class LifetimeUnlockGate extends StatelessWidget {
  const new({
    required this.store,
    required this.unlocked,
    required this.locked,
    super.key,
  });

  final LifetimeUnlockStore store;
  final WidgetBuilder unlocked;
  final Widget Function(BuildContext context, LifetimeUnlockState state) locked;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<LifetimeUnlockState>(
      stream: store.watch(),
      initialData: store.current,
      builder: (context, snapshot) {
        final state = snapshot.data ?? store.current;
        return state.isUnlocked ? unlocked(context) : locked(context, state);
      },
    );
  }
}

class BrickUnlockPanel extends StatelessWidget {
  const new({
    required this.headline,
    required this.benefits,
    required this.buyLabel,
    required this.restoreLabel,
    required this.onBuy,
    required this.onRestore,
    this.busy = false,
    this.notice,
    super.key,
  });

  final String headline;
  final List<String> benefits;
  final String buyLabel;
  final String restoreLabel;
  final VoidCallback onBuy;
  final VoidCallback onRestore;
  final bool busy;
  final String? notice;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final notice = this.notice;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          headline,
          style: tokens.typography.body.copyWith(color: colors.onSurface),
        ),
        SizedBox(height: tokens.spacing.md),
        for (final benefit in benefits)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.spacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: colors.success,
                  size: tokens.spacing.lg,
                ),
                SizedBox(width: tokens.spacing.sm),
                Expanded(
                  child: Text(
                    benefit,
                    style: tokens.typography.body.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (notice != null) ...[
          Text(
            notice,
            style: tokens.typography.caption.copyWith(color: colors.danger),
          ),
          SizedBox(height: tokens.spacing.sm),
        ],
        SizedBox(height: tokens.spacing.sm),
        BrickButton(label: buyLabel, onPressed: onBuy, loading: busy),
        SizedBox(height: tokens.spacing.sm),
        BrickButton(
          label: restoreLabel,
          onPressed: busy ? null : onRestore,
          variant: BrickButtonVariant.quiet,
        ),
      ],
    );
  }
}
