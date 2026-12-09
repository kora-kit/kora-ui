import 'package:brick_ui/src/components/brick_illustration.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickEmptyState extends StatelessWidget {
  const new({
    required this.title,
    this.message,
    this.icon,
    this.action,
    super.key,
  });

  final String title;
  final String? message;
  final IconData? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final message = this.message;
    final action = this.action;
    final icon = this.icon;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(tokens.spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              BrickIllustration(
                icon: icon,
                size: MediaQuery.textScalerOf(context).scale(1) >= 1.6
                    ? tokens.spacing.xxxl
                    : tokens.spacing.xxxl * 1.5,
              ),
              SizedBox(height: tokens.spacing.lg),
            ],
            Text(
              title,
              textAlign: TextAlign.center,
              style: tokens.typography.title.copyWith(color: colors.onSurface),
            ),
            if (message != null) ...[
              SizedBox(height: tokens.spacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: tokens.typography.body.copyWith(color: colors.muted),
              ),
            ],
            if (action != null) ...[
              SizedBox(height: tokens.spacing.lg),
              action,
            ],
          ],
        ),
      ),
    );
  }
}
