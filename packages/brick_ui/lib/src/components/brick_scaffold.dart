import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickScaffold extends StatelessWidget {
  const new({
    required this.body,
    this.title,
    this.subtitle,
    this.largeTitle = false,
    this.actions = const [],
    this.banner,
    this.primaryAction,
    this.floatingAction,
    this.bottomNavigation,
    this.padded = true,
    this.immersive = false,
    super.key,
  });

  final Widget body;
  final String? title;
  final String? subtitle;
  final bool largeTitle;
  final List<Widget> actions;
  final Widget? banner;
  final Widget? primaryAction;
  final Widget? floatingAction;
  final Widget? bottomNavigation;
  final bool padded;
  final bool immersive;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final title = this.title;
    final banner = this.banner;
    final primaryAction = this.primaryAction;
    final canPop = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
    final large = largeTitle && title != null;
    final showBar = title != null && (!large || actions.isNotEmpty || canPop);
    final background = immersive ? colors.surfaceContainer : colors.surface;
    return Scaffold(
      backgroundColor: background,
      appBar: !showBar
          ? null
          : AppBar(
              title: large ? null : Text(title),
              titleTextStyle: tokens.typography.heading.copyWith(
                color: colors.onSurface,
              ),
              centerTitle: false,
              backgroundColor: background,
              foregroundColor: colors.onSurface,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
              actions: [
                ...actions,
                SizedBox(width: tokens.spacing.xs),
              ],
            ),
      floatingActionButton: floatingAction,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: bottomNavigation,
      body: SafeArea(
        bottom: bottomNavigation == null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (large) _LargeTitle(title: title, subtitle: subtitle),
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

class _LargeTitle extends StatelessWidget {
  const new({required this.title, required this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final subtitle = this.subtitle;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        tokens.spacing.md + tokens.spacing.xs,
        tokens.spacing.sm,
        tokens.spacing.md,
        tokens.spacing.sm,
      ),
      child: Semantics(
        header: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: tokens.typography.display.copyWith(
                color: tokens.colors.onSurface,
              ),
            ),
            if (subtitle != null)
              Text(
                subtitle,
                style: tokens.typography.label.copyWith(
                  color: tokens.colors.muted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
