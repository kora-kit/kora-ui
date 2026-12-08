import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickScaffold extends StatelessWidget {
  const new({
    required this.body,
    this.title,
    this.actions = const [],
    this.banner,
    this.primaryAction,
    this.bottomNavigation,
    this.padded = true,
    super.key,
  });

  final Widget body;
  final String? title;
  final List<Widget> actions;
  final Widget? banner;
  final Widget? primaryAction;
  final Widget? bottomNavigation;
  final bool padded;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final title = this.title;
    final banner = this.banner;
    final primaryAction = this.primaryAction;
    return Scaffold(
      backgroundColor: colors.surface,
      appBar: title == null
          ? null
          : AppBar(
              title: Text(title),
              titleTextStyle: tokens.typography.title.copyWith(
                color: colors.onSurface,
              ),
              backgroundColor: colors.surface,
              foregroundColor: colors.onSurface,
              surfaceTintColor: colors.surface,
              elevation: 0,
              scrolledUnderElevation: 0,
              actions: actions,
            ),
      bottomNavigationBar: bottomNavigation,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?banner,
            Expanded(
              child: Padding(
                padding: padded
                    ? EdgeInsets.symmetric(horizontal: tokens.spacing.md)
                    : EdgeInsets.zero,
                child: body,
              ),
            ),
            if (primaryAction != null)
              Padding(
                padding: EdgeInsets.all(tokens.spacing.md),
                child: primaryAction,
              ),
          ],
        ),
      ),
    );
  }
}
