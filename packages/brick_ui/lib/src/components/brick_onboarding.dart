import 'package:brick_ui/src/components/brick_button.dart';
import 'package:brick_ui/src/components/brick_illustration.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class BrickOnboardingPage {
  const new({required this.icon, required this.title, required this.message});

  final IconData icon;
  final String title;
  final String message;
}

class BrickOnboarding extends StatefulWidget {
  const new({
    required this.pages,
    required this.nextLabel,
    required this.doneLabel,
    required this.skipLabel,
    required this.onDone,
    super.key,
  });

  final List<BrickOnboardingPage> pages;
  final String nextLabel;
  final String doneLabel;
  final String skipLabel;
  final VoidCallback onDone;

  @override
  State<BrickOnboarding> createState() => _BrickOnboardingState();
}

class _BrickOnboardingState extends State<BrickOnboarding> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (_page >= widget.pages.length - 1) {
      widget.onDone();
      return;
    }
    final motion = context.brick.motion;
    await _controller.nextPage(
      duration: motion.slow,
      curve: motion.springCurve(motion.smooth),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final last = _page >= widget.pages.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Opacity(
            opacity: last ? 0 : 1,
            child: BrickButton(
              label: widget.skipLabel,
              variant: BrickButtonVariant.quiet,
              onPressed: last ? null : widget.onDone,
            ),
          ),
        ),
        Expanded(
          child: PageView(
            controller: _controller,
            onPageChanged: (page) => setState(() => _page = page),
            children: [for (final page in widget.pages) _Page(page: page)],
          ),
        ),
        _Dots(count: widget.pages.length, current: _page),
        SizedBox(height: tokens.spacing.lg),
        BrickButton(
          label: last ? widget.doneLabel : widget.nextLabel,
          expand: true,
          onPressed: _next,
        ),
        SizedBox(height: tokens.spacing.md),
      ],
    );
  }
}

class _Page extends StatelessWidget {
  const new({required this.page});

  final BrickOnboardingPage page;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: tokens.spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrickIllustration(icon: page.icon, vivid: true),
            SizedBox(height: tokens.spacing.xl),
            Semantics(
              header: true,
              child: Text(
                page.title,
                textAlign: TextAlign.center,
                style: tokens.typography.title1.copyWith(
                  color: tokens.colors.onSurface,
                ),
              ),
            ),
            SizedBox(height: tokens.spacing.sm + tokens.spacing.xs),
            Text(
              page.message,
              textAlign: TextAlign.center,
              style: tokens.typography.callout.copyWith(
                color: tokens.colors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const new({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: tokens.motion.standard,
              curve: tokens.motion.springCurve(tokens.motion.smooth),
              margin: EdgeInsets.symmetric(horizontal: tokens.spacing.xxs),
              width: i == current
                  ? tokens.spacing.lg - tokens.spacing.xs
                  : tokens.spacing.sm - tokens.spacing.xxs / 2,
              height: tokens.spacing.sm - tokens.spacing.xxs / 2,
              decoration: BoxDecoration(
                color: i == current
                    ? tokens.colors.primary
                    : tokens.colors.fillStrong,
                borderRadius: tokens.radius.pill,
              ),
            ),
        ],
      ),
    );
  }
}
