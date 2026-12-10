import 'package:flutter_test/flutter_test.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'support/host.dart';

Finder _hairlines() => find.descendant(
  of: find.byType(KoraListSection),
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is ColoredBox &&
        widget.color == KoraTokens.light.colors.separator,
  ),
);

void main() {
  group('list section', () {
    testWidgets('shows header and footer and separates rows but the last', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const KoraListSection(
            header: 'Storage',
            footer: 'Counted on this device.',
            children: [
              KoraListItem(title: 'Photos', icon: Icons.photo),
              KoraListItem(title: 'Videos'),
              KoraListItem(title: 'Files'),
            ],
          ),
        ),
      );
      expect(find.text('Storage'), findsOneWidget);
      expect(find.text('Counted on this device.'), findsOneWidget);
      expect(_hairlines(), findsNWidgets(2));
    });

    testWidgets('a row separator starts after its leading icon', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const KoraListSection(
            children: [
              KoraListItem(title: 'Photos', icon: Icons.photo),
              KoraListItem(title: 'Videos'),
            ],
          ),
        ),
      );
      final line = tester.getTopLeft(_hairlines());
      final text = tester.getTopLeft(find.text('Photos'));
      final icon = tester.getTopRight(find.byIcon(Icons.photo));
      expect(line.dx, greaterThan(icon.dx));
      expect(line.dx, lessThanOrEqualTo(text.dx));
    });

    testWidgets('a header is announced as a header', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const KoraListSection(
            header: 'General',
            children: [KoraListItem(title: 'About')],
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('General')),
        isSemantics(label: 'General', isHeader: true),
      );
      handle.dispose();
    });

    testWidgets('it fits at text scale 2.0 right to left in dark', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          ListView(
            children: [
              KoraListSection(
                header: 'A rather long section header that wraps',
                footer: 'A footer note explaining what these settings change.',
                children: [
                  KoraListItem(
                    title: 'Remove originals after converting',
                    subtitle: 'Kept in the system trash for thirty days',
                    icon: Icons.delete_outline,
                    value: 'Always',
                    onTap: () {},
                  ),
                  const KoraListItem(title: 'Version', value: '1.0.0'),
                ],
              ),
            ],
          ),
          textScale: 2,
          direction: TextDirection.rtl,
          dark: true,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('list item', () {
    testWidgets('a tappable row shows a chevron and its value', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        host(KoraListItem(title: 'Theme', value: 'Dark', onTap: () => taps++)),
      );
      expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
      await tester.tap(find.text('Dark'));
      expect(taps, 1);
    });

    testWidgets('a trailing widget or a passive row drops the chevron', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          Column(
            children: [
              KoraListItem(
                title: 'Sync',
                trailing: const Icon(Icons.check),
                onTap: () {},
              ),
              const KoraListItem(title: 'Info'),
              const KoraListItem(title: 'Forced', showChevron: true),
            ],
          ),
        ),
      );
      expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    });

    testWidgets('the chevron points the reading direction', (tester) async {
      await tester.pumpWidget(
        host(
          KoraListItem(title: 'Next', onTap: () {}),
          direction: TextDirection.rtl,
        ),
      );
      expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);
    });

    testWidgets('a destructive row draws its title in the danger colour', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(KoraListItem(title: 'Erase', destructive: true, onTap: () {})),
      );
      final text = tester.widget<Text>(find.text('Erase'));
      expect(text.style?.color, KoraTokens.light.colors.danger);
    });

    testWidgets('a row is a labelled button at least the tap target tall', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          KoraListSection(
            children: [KoraListItem(title: 'Privacy', onTap: () {})],
          ),
        ),
      );
      final node = tester.getSemantics(find.text('Privacy'));
      expect(node, isSemantics(label: 'Privacy', isButton: true));
      final height = tester.getSize(find.byType(KoraListItem)).height;
      expect(
        height,
        greaterThanOrEqualTo(KoraTokens.light.spacing.minTapTarget),
      );
      handle.dispose();
    });
  });

  group('section header', () {
    testWidgets('its action link fires and is a large enough target', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        host(
          KoraSectionHeader(
            title: 'Recent',
            actionLabel: 'See all',
            onAction: () => taps++,
          ),
        ),
      );
      await tester.tap(find.text('See all'));
      expect(taps, 1);
      final size = tester.getSize(
        find.ancestor(
          of: find.text('See all'),
          matching: find.byType(KoraPressable),
        ),
      );
      final target = KoraTokens.light.spacing.minTapTarget;
      expect(size.height, greaterThanOrEqualTo(target));
      expect(size.width, greaterThanOrEqualTo(target));
    });
  });

  group('pressable', () {
    testWidgets('pressing shrinks the child and release springs it back', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          Center(
            child: KoraPressable(
              onTap: () {},
              semanticLabel: 'Open',
              child: const SizedBox.square(dimension: 80),
            ),
          ),
        ),
      );
      double scale() => tester
          .widget<AnimatedScale>(
            find.descendant(
              of: find.byType(KoraPressable),
              matching: find.byType(AnimatedScale),
            ),
          )
          .scale;
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(KoraPressable)),
      );
      await tester.pump();
      expect(scale(), lessThan(1));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(scale(), 1);
    });

    testWidgets('dragging away from a press releases it', (tester) async {
      await tester.pumpWidget(
        host(
          Center(
            child: KoraPressable(
              onTap: () {},
              child: const SizedBox.square(dimension: 80),
            ),
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(KoraPressable)),
      );
      await tester.pump();
      await gesture.moveBy(const Offset(0, 60));
      await tester.pump();
      final scale = tester.widget<AnimatedScale>(
        find.descendant(
          of: find.byType(KoraPressable),
          matching: find.byType(AnimatedScale),
        ),
      );
      expect(scale.scale, 1);
      await gesture.up();
    });
  });

  testWidgets('cards and tiles render in both themes at text scale 2.0', (
    tester,
  ) async {
    for (final dark in [false, true]) {
      await tester.pumpWidget(
        host(
          ListView(
            children: [
              KoraCard(
                onTap: () {},
                semanticLabel: 'Summary',
                child: const Text('Summary card'),
              ),
              const KoraCard(tone: KoraCardTone.hero, child: Text('Hero')),
              const KoraIconTile(icon: Icons.photo),
              const KoraIconTile(icon: Icons.photo, soft: true),
              const KoraIllustration(icon: Icons.inbox, vivid: true),
            ],
          ),
          textScale: 2,
          dark: dark,
        ),
      );
      expect(tester.takeException(), isNull);
    }
  });
}
