import 'dart:math' as math;

import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/host.dart';

double _contrast(Color a, Color b) {
  final high = math.max(a.computeLuminance(), b.computeLuminance());
  final low = math.min(a.computeLuminance(), b.computeLuminance());
  return (high + 0.05) / (low + 0.05);
}

void main() {
  group('accent palettes', () {
    for (final accent in BrickAccent.values) {
      for (final (name, colors) in [
        ('light', BrickColors.lightFor(accent)),
        ('dark', BrickColors.darkFor(accent)),
      ]) {
        test('${accent.name} $name text is readable on every surface', () {
          final pairs = [
            (colors.onPrimary, colors.primary),
            (colors.primary, colors.surface),
            (colors.primary, colors.surfaceRaised),
            (colors.onPrimaryContainer, colors.primaryContainer),
            (colors.onHero, colors.heroStart),
            (colors.onHero, colors.heroEnd),
            (colors.muted, colors.surfaceContainer),
            (colors.onSurface, colors.surfaceContainerHigh),
          ];
          for (final (foreground, background) in pairs) {
            expect(
              _contrast(foreground, background),
              greaterThanOrEqualTo(4.5),
            );
          }
        });
      }
    }

    test('every icon tile hue keeps its icon visible', () {
      final colors = BrickColors.lightFor(BrickAccent.cobalt);
      for (final hue in BrickHue.values) {
        expect(
          _contrast(colors.onHue, colors.hue(hue)),
          greaterThanOrEqualTo(3),
        );
      }
    });

    testWidgets('an app accent reaches the tokens screens read', (
      tester,
    ) async {
      late BrickTokens seen;
      await tester.pumpWidget(
        MaterialApp(
          theme: BrickTheme.light(accent: BrickAccent.lagoon),
          home: Builder(
            builder: (context) {
              seen = context.brick;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(
        seen.colors.primary,
        BrickColors.lightFor(BrickAccent.lagoon).primary,
      );
      expect(seen.colors.primary, isNot(BrickColors.light.primary));
    });
  });

  testWidgets('a card item reports taps and shows its value', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      host(
        BrickCardItem(
          title: 'Screenshots',
          subtitle: '936 items',
          value: '1.4 GB',
          icon: Icons.screenshot_outlined,
          onTap: () => taps++,
        ),
      ),
    );
    await tester.tap(find.text('Screenshots'));
    expect(taps, 1);
    expect(find.text('1.4 GB'), findsOneWidget);
  });

  testWidgets('the nav bar reports the tab chosen and announces the current', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final chosen = <int>[];
    await tester.pumpWidget(
      host(
        Align(
          alignment: Alignment.bottomCenter,
          child: BrickNavBar(
            items: const [
              BrickNavItem(icon: Icons.home_outlined, label: 'Home'),
              BrickNavItem(icon: Icons.bar_chart, label: 'Stats'),
            ],
            selected: 0,
            onSelected: chosen.add,
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Stats'));
    expect(chosen, [1]);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Home')),
      matchesSemantics(
        label: 'Home',
        isSelected: true,
        isInMutuallyExclusiveGroup: true,
        isButton: true,
        isEnabled: true,
        hasEnabledState: true,
        hasSelectedState: true,
        hasTapAction: true,
        isFocusable: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('a round button fires from its label and ignores when off', (
    tester,
  ) async {
    var taps = 0;
    Widget button({required bool on}) => host(
      Center(
        child: BrickRoundButton(
          icon: Icons.delete_outline,
          label: 'Remove',
          onPressed: on ? () => taps++ : null,
        ),
      ),
    );
    await tester.pumpWidget(button(on: false));
    await tester.tap(find.text('Remove'), warnIfMissed: false);
    expect(taps, 0);
    await tester.pumpWidget(button(on: true));
    await tester.tap(find.text('Remove'));
    expect(taps, 1);
    final size = tester.getSize(find.byType(BrickRoundButton));
    expect(size.width, greaterThanOrEqualTo(48));
  });

  testWidgets('onboarding walks every page and then finishes once', (
    tester,
  ) async {
    var done = 0;
    await tester.pumpWidget(
      host(
        BrickOnboarding(
          pages: const [
            BrickOnboardingPage(
              icon: Icons.lock_outline,
              title: 'Private',
              message: 'Stays here.',
            ),
            BrickOnboardingPage(
              icon: Icons.swipe,
              title: 'Swipe',
              message: 'Left or right.',
            ),
          ],
          nextLabel: 'Next',
          doneLabel: 'Start',
          skipLabel: 'Skip',
          onDone: () => done++,
        ),
      ),
    );
    expect(find.text('Private'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Swipe'), findsOneWidget);
    expect(done, 0);
    await tester.tap(find.text('Start'));
    expect(done, 1);
  });

  testWidgets('skipping onboarding finishes it at once', (tester) async {
    var done = 0;
    await tester.pumpWidget(
      host(
        BrickOnboarding(
          pages: const [
            BrickOnboardingPage(icon: Icons.lock, title: 'A', message: 'a'),
            BrickOnboardingPage(icon: Icons.lock, title: 'B', message: 'b'),
          ],
          nextLabel: 'Next',
          doneLabel: 'Start',
          skipLabel: 'Skip',
          onDone: () => done++,
        ),
      ),
    );
    await tester.tap(find.text('Skip'));
    expect(done, 1);
  });

  testWidgets('a chip reports taps and announces its selection', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(
      host(
        Center(
          child: BrickChip(
            label: 'Videos',
            selected: true,
            onTap: () => taps++,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Videos'));
    expect(taps, 1);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a stat ring announces its value and label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        const Center(
          child: BrickStatRing(fraction: 0.62, value: '62%', label: 'Reviewed'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Reviewed')),
      matchesSemantics(label: 'Reviewed', value: '62%'),
    );
    handle.dispose();
  });

  for (final dark in [false, true]) {
    testWidgets('hero, celebration and large title fit at text scale 2.0 '
        'right to left (dark: $dark)', (tester) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(
          ListView(
            children: [
              BrickHero(
                label: 'Space you can free',
                figure: '12.4 GB',
                detail: 'Across 1,204 photos',
                side: const BrickStatRing(
                  fraction: 0.4,
                  value: '40%',
                  label: 'Reviewed',
                  onHero: true,
                ),
                action: BrickButton(
                  label: 'Start',
                  variant: BrickButtonVariant.inverse,
                  onPressed: () {},
                ),
              ),
              const SizedBox(
                height: 600,
                child: BrickCelebration(
                  title: 'All done',
                  icon: Icons.check,
                  figure: '2.1 GB',
                  message: 'Freed from this month.',
                ),
              ),
              BrickFab(
                icon: Icons.add,
                label: 'Scan',
                extended: true,
                onPressed: () {},
              ),
            ],
          ),
          textScale: 2,
          direction: TextDirection.rtl,
          dark: dark,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a top-level large title stands in for the app bar', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: BrickTheme.light(),
        home: const BrickScaffold(
          title: 'Library',
          subtitle: '12 photos',
          largeTitle: true,
          body: SizedBox(),
        ),
      ),
    );
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('12 photos'), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
  });
}
