import 'package:brick_ui/src/components/brick_glass.dart';
import 'package:brick_ui/src/components/brick_nav_bar.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

class BrickScaffold extends StatefulWidget {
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
  }) : slivers = null;

  const new slivers({
    required List<Widget> this.slivers,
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
  }) : body = const SizedBox.shrink();

  final Widget body;
  final List<Widget>? slivers;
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
  State<BrickScaffold> createState() => _BrickScaffoldState();
}

class _BrickScaffoldState extends State<BrickScaffold> {
  bool _scrolled = false;
  bool _collapsed = false;

  bool _onScroll(ScrollNotification notification) {
    final metrics = notification.metrics;
    if (notification.depth != 0 || metrics.axis != Axis.vertical) return false;
    if (notification is! ScrollUpdateNotification) return false;
    final offset = metrics.pixels - metrics.minScrollExtent;
    final display = context.brick.typography.display;
    final threshold = MediaQuery.textScalerOf(context)
        .scale((display.fontSize ?? 0) * (display.height ?? 1));
    final scrolled = offset > 0;
    final collapsed = widget.slivers == null ? scrolled : offset > threshold;
    if (scrolled != _scrolled || collapsed != _collapsed) {
      setState(() {
        _scrolled = scrolled;
        _collapsed = collapsed;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.title;
    final large = widget.largeTitle;
    final canPop = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
    final barAtRest = !large || widget.actions.isNotEmpty || canPop;
    final slivers = widget.slivers;
    final bar = title == null || (slivers == null && !barAtRest && !_collapsed)
        ? null
        : BrickTopBar(
            title: title,
            showTitle: !large || _collapsed,
            titleIsHeader: !large,
            scrolled: _scrolled,
            actions: widget.actions,
          );
    final primaryAction = widget.primaryAction;
    return Scaffold(
      backgroundColor: _background(context, widget),
      extendBody: slivers != null && primaryAction == null,
      floatingActionButton: widget.floatingAction,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: widget.bottomNavigation,
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: slivers == null
                  ? _BoxLayout(
                      scaffold: widget,
                      bar: bar,
                      collapsed: _collapsed,
                    )
                  : _SliverLayout(scaffold: widget, bar: bar, slivers: slivers),
            ),
            if (primaryAction != null)
              _PrimaryAction(scaffold: widget, child: primaryAction),
          ],
        ),
      ),
    );
  }
}

Color _background(BuildContext context, BrickScaffold scaffold) {
  final colors = context.brick.colors;
  return scaffold.immersive ? colors.surfaceContainer : colors.surface;
}

EdgeInsets _margin(BuildContext context, BrickScaffold scaffold) =>
    scaffold.padded
    ? EdgeInsets.symmetric(horizontal: context.brick.spacing.page)
    : EdgeInsets.zero;

class _BoxLayout extends StatelessWidget {
  const new({
    required this.scaffold,
    required this.bar,
    required this.collapsed,
  });

  final BrickScaffold scaffold;
  final Widget? bar;
  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        bar ?? SizedBox(height: MediaQuery.paddingOf(context).top),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: SafeArea(
              top: false,
              bottom:
                  scaffold.bottomNavigation == null &&
                  scaffold.primaryAction == null,
              child: CustomMultiChildLayout(
                delegate: _HeaderAboveBody(),
                children: [
                  LayoutId(
                    id: _Slot.header,
                    child: UnconstrainedBox(
                      constrainedAxis: Axis.horizontal,
                      alignment: AlignmentDirectional.topStart,
                      clipBehavior: Clip.hardEdge,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (scaffold.largeTitle && scaffold.title != null)
                            ClipRect(
                              child: AnimatedAlign(
                                alignment: AlignmentDirectional.bottomStart,
                                heightFactor: collapsed ? 0 : 1,
                                duration: tokens.motion.standard,
                                curve: tokens.motion.emphasized,
                                child: BrickLargeTitle(
                                  title: scaffold.title ?? '',
                                  subtitle: scaffold.subtitle,
                                ),
                              ),
                            ),
                          ?scaffold.banner,
                        ],
                      ),
                    ),
                  ),
                  LayoutId(
                    id: _Slot.body,
                    child: Padding(
                      padding: _margin(context, scaffold),
                      child: scaffold.body,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

enum _Slot { header, body }

class _HeaderAboveBody extends MultiChildLayoutDelegate {
  @override
  void performLayout(Size size) {
    final header = layoutChild(
      _Slot.header,
      BoxConstraints(
        minWidth: size.width,
        maxWidth: size.width,
        maxHeight: size.height / 2,
      ),
    );
    positionChild(_Slot.header, Offset.zero);
    layoutChild(
      _Slot.body,
      BoxConstraints.tight(Size(size.width, size.height - header.height)),
    );
    positionChild(_Slot.body, Offset(0, header.height));
  }

  @override
  bool shouldRelayout(_HeaderAboveBody oldDelegate) => false;
}

class _SliverLayout extends StatelessWidget {
  const new({required this.scaffold, required this.bar, required this.slivers});

  final BrickScaffold scaffold;
  final Widget? bar;
  final List<Widget> slivers;

  @override
  Widget build(BuildContext context) {
    final bar = this.bar;
    final banner = scaffold.banner;
    final insets = MediaQuery.paddingOf(context);
    final barExtent = bar == null ? 0.0 : BrickTopBar.extentOf(context);
    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: SizedBox(height: insets.top + barExtent)),
            if (scaffold.largeTitle && scaffold.title != null)
              SliverToBoxAdapter(
                child: BrickLargeTitle(
                  title: scaffold.title ?? '',
                  subtitle: scaffold.subtitle,
                ),
              ),
            if (banner != null) SliverToBoxAdapter(child: banner),
            SliverSafeArea(
              top: false,
              bottom: false,
              sliver: SliverPadding(
                padding: _margin(context, scaffold),
                sliver: SliverMainAxisGroup(slivers: slivers),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(height: insets.bottom + context.brick.spacing.md),
            ),
          ],
        ),
        if (bar != null)
          PositionedDirectional(top: 0, start: 0, end: 0, child: bar),
      ],
    );
  }
}

class _PrimaryAction extends StatelessWidget {
  const new({required this.scaffold, required this.child});

  final BrickScaffold scaffold;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    return SafeArea(
      top: false,
      bottom: scaffold.bottomNavigation == null,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          spacing.page,
          spacing.sm,
          spacing.page,
          spacing.md,
        ),
        child: child,
      ),
    );
  }
}
