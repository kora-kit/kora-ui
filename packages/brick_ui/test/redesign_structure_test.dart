import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/host.dart';

const _tabs = [
  BrickTabItem(icon: Icons.photo_outlined, label: 'Photos'),
  BrickTabItem(icon: Icons.folder_outlined, label: 'Files'),
  BrickTabItem(icon: Icons.settings_outlined, label: 'Settings'),
];

Widget _app(Widget home, {bool dark = false}) => MaterialApp(
  theme: dark ? BrickTheme.dark() : BrickTheme.light(),
  home: home,
);

Widget _rows() => ListView(
  children: [
    for (var i = 0; i < 40; i++) SizedBox(height: 60, child: Text('Row $i')),
  ],
);

Finder _inBar(String text) =>
    find.descendant(of: find.byType(BrickTopBar), matching: find.text(text));

void main() {
  testWidgets('the tab bar reports taps and announces the selected tab', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final chosen = <int>[];
    await tester.pumpWidget(
      host(
        Align(
          alignment: Alignment.bottomCenter,
          child: BrickTabBar(
            items: _tabs,
            selectedIndex: 1,
            onSelected: chosen.add,
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Settings'));
    expect(chosen, [2]);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Files')),
      isSemantics(isSelected: true, isButton: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Photos')),
      isSemantics(isSelected: false, isButton: true),
    );
    for (final tab in _tabs) {
      final size = tester.getSize(find.bySemanticsLabel(tab.label));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
    handle.dispose();
  });

  testWidgets('the tab highlight follows the selected tab', (tester) async {
    Widget bar(int selected) => host(
      Align(
        alignment: Alignment.bottomCenter,
        child: BrickTabBar(
          items: _tabs,
          selectedIndex: selected,
          onSelected: (_) {},
        ),
      ),
    );
    Rect highlight() => tester.getRect(
      find.descendant(
        of: find.byType(AnimatedPositionedDirectional),
        matching: find.byType(DecoratedBox),
      ),
    );
    await tester.pumpWidget(bar(0));
    expect(highlight().contains(tester.getCenter(find.text('Photos'))), isTrue);
    await tester.pumpWidget(bar(2));
    await tester.pumpAndSettle();
    final settled = highlight();
    expect(settled.contains(tester.getCenter(find.text('Settings'))), isTrue);
    expect(settled.contains(tester.getCenter(find.text('Photos'))), isFalse);
  });

  for (final dark in [false, true]) {
    testWidgets('the tab bar fits at text scale 2.0 right to left '
        '(dark: $dark)', (tester) async {
      await tester.pumpWidget(
        host(
          Align(
            alignment: Alignment.bottomCenter,
            child: BrickTabBar(
              items: _tabs,
              selectedIndex: 0,
              onSelected: (_) {},
            ),
          ),
          textScale: 2,
          direction: TextDirection.rtl,
          dark: dark,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final photos = tester.getCenter(find.text('Photos'));
      final settings = tester.getCenter(find.text('Settings'));
      expect(photos.dx, greaterThan(settings.dx));
    });
  }

  testWidgets('a pushed screen shows a back control that pops it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => BrickScaffold(
            title: 'Home',
            body: BrickButton(
              label: 'Open',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      const BrickScaffold(title: 'Detail', body: SizedBox()),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.byTooltip('Back'), findsNothing);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Detail'), findsOneWidget);
    final back = find.descendant(
      of: find.byTooltip('Back'),
      matching: find.byType(BrickPressable),
    );
    expect(tester.getSize(back).shortestSide, greaterThanOrEqualTo(48));
    expect(
      tester.getSemantics(back),
      isSemantics(tooltip: 'Back', isButton: true, hasTapAction: true),
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Detail'), findsNothing);
    expect(find.text('Home'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('scrolling a large-title body moves the title into the bar', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(BrickScaffold(title: 'Library', largeTitle: true, body: _rows())),
    );
    expect(_inBar('Library'), findsNothing);
    await tester.drag(find.text('Row 3'), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(_inBar('Library'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(_inBar('Library'), findsNothing);
  });

  testWidgets('sliver content starts below the bar and scrolls under it', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        BrickScaffold.slivers(
          title: 'Files',
          largeTitle: true,
          slivers: [
            SliverList.builder(
              itemCount: 40,
              itemBuilder: (_, i) => SizedBox(height: 60, child: Text('F$i')),
            ),
          ],
        ),
      ),
    );
    final barBottom = tester.getRect(find.byType(BrickTopBar)).bottom;
    expect(tester.getTopLeft(find.text('Files')).dy, greaterThan(barBottom));
    expect(tester.getTopLeft(find.text('F0')).dy, greaterThan(barBottom));
    expect(_inBar('Files'), findsNothing);
    await tester.drag(find.text('F2'), const Offset(0, -250));
    await tester.pumpAndSettle();
    expect(_inBar('Files'), findsOneWidget);
    final row = tester.getRect(find.text('F2'));
    expect(row.top, lessThan(barBottom));
    expect(row.bottom, greaterThan(0));
  });

  testWidgets('a primary action stays on screen above a long body', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        BrickScaffold(
          title: 'Review',
          primaryAction: BrickButton(label: 'Done', onPressed: () {}),
          body: _rows(),
        ),
      ),
    );
    final screen = tester.getRect(find.byType(Scaffold));
    final done = tester.getRect(find.text('Done'));
    expect(screen.contains(done.center), isTrue);
    await tester.drag(find.text('Row 3'), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('Done')), done);
  });

  testWidgets('a tab bar at the foot of a screen leaves the body visible', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        BrickScaffold(
          title: 'Photos',
          bottomNavigation: BrickTabBar(
            items: _tabs,
            selectedIndex: 0,
            onSelected: (_) {},
          ),
          body: const Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [Text('Last line')],
          ),
        ),
        dark: true,
      ),
    );
    final last = tester.getRect(find.text('Last line'));
    final tabs = tester.getRect(find.byType(BrickTabBar));
    expect(last.bottom, lessThanOrEqualTo(tabs.top));
  });

  testWidgets('plain text inside a dark zone uses the dark ink', (
    tester,
  ) async {
    late Color? ink;
    await tester.pumpWidget(
      host(
        BrickDarkZone(
          child: Builder(
            builder: (context) {
              ink = DefaultTextStyle.of(context).style.color;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(ink, BrickColors.dark.onSurface);
  });
}
