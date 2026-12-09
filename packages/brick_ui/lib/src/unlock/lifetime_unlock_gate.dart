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
    final spacing = tokens.spacing;
    final notice = this.notice;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          headline,
          style: tokens.typography.title3.copyWith(color: colors.onSurface),
        ),
        SizedBox(height: spacing.md),
        if (benefits.isNotEmpty) _Benefits(benefits: benefits),
        if (notice != null) ...[
          SizedBox(height: spacing.md),
          _Notice(text: notice),
        ],
        SizedBox(height: spacing.lg),
        BrickButton(
          label: buyLabel,
          onPressed: onBuy,
          loading: busy,
          expand: true,
        ),
        SizedBox(height: spacing.sm),
        BrickButton(
          label: restoreLabel,
          onPressed: busy ? null : onRestore,
          variant: BrickButtonVariant.quiet,
          expand: true,
        ),
      ],
    );
  }
}

class _Benefits extends StatelessWidget {
  const new({required this.benefits});

  final List<String> benefits;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: colors.surfaceRaised,
        shape: tokens.radius.shape(
          tokens.radius.group,
          side: tokens.depth.cardEdge
              ? BorderSide(color: colors.separator, width: spacing.hairline)
              : BorderSide.none,
        ),
        shadows: tokens.depth.card,
      ),
      child: Padding(
        padding: EdgeInsets.all(spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, benefit) in benefits.indexed) ...[
              if (index > 0) SizedBox(height: spacing.sm + spacing.xxs),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.successContainer,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(
                      dimension: spacing.lg,
                      child: Icon(
                        Icons.check_rounded,
                        color: colors.success,
                        size: spacing.md,
                      ),
                    ),
                  ),
                  SizedBox(width: spacing.sm + spacing.xs),
                  Expanded(
                    child: Text(
                      benefit,
                      style: tokens.typography.callout.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: colors.danger,
            size: spacing.md + spacing.xxs,
          ),
          SizedBox(width: spacing.xs + spacing.xxs),
          Expanded(
            child: Text(
              text,
              style: tokens.typography.footnote.copyWith(color: colors.danger),
            ),
          ),
        ],
      ),
    );
  }
}
