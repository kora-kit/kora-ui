import 'package:brick_ui/src/components/brick_illustration.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickCelebration extends StatelessWidget {
  const new({
    required this.title,
    required this.icon,
    this.figure,
    this.message,
    this.actions = const [],
    super.key,
  });

  final String title;
  final IconData icon;
  final String? figure;
  final String? message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final figure = this.figure;
    final message = this.message;
    final motion = tokens.motion;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.spacing.xl,
          vertical: tokens.spacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: reduce ? 1 : 0.4, end: 1),
                duration: motion.celebrate,
                curve: motion.springCurve(motion.springy),
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: BrickIllustration(icon: icon, vivid: true),
              ),
            ),
            SizedBox(height: tokens.spacing.lg),
            if (figure != null) ...[
              Text(
                figure,
                textAlign: TextAlign.center,
                style: tokens.typography.hero.copyWith(color: colors.primary),
              ),
              SizedBox(height: tokens.spacing.xs),
            ],
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: tokens.typography.title1.copyWith(
                  color: colors.onSurface,
                ),
              ),
            ),
            if (message != null) ...[
              SizedBox(height: tokens.spacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: tokens.typography.callout.copyWith(color: colors.muted),
              ),
            ],
            if (actions.isNotEmpty) SizedBox(height: tokens.spacing.md),
            for (final action in actions) ...[
              SizedBox(height: tokens.spacing.sm),
              action,
            ],
          ],
        ),
      ),
    );
  }
}
