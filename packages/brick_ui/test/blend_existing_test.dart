import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/host.dart';

const _tabs = [
  BrickTabItem(icon: Icons.home_outlined, label: 'Home'),
  BrickTabItem(icon: Icons.photo_outlined, label: 'Photos'),
  BrickTabItem(icon: Icons.folder_outlined, label: 'Files'),
  BrickTabItem(icon: Icons.settings_outlined, label: 'Settings'),
];

void main() {
  testWidgets('a button badge is shown and announced with the label', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var pressed = 0;
    await tester.pumpWidget(
      host(
        Center(
          child: BrickButton(
            label: 'Export PDF',
            badge: '300 DPI',
            onPressed: () => pressed++,
          ),
        ),
      ),
    );
    expect(find.text('300 DPI'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Export PDF, 300 DPI'));
    expect(pressed, 1);
    handle.dispose();
  });

  testWidgets('the centre dock action is labelled, tappable and tabs still '
      'select', (tester) async {
    final handle = tester.ensureSemantics();
    final chosen = <int>[];
    var added = 0;
    await tester.pumpWidget(
      host(
        Align(
          alignment: Alignment.bottomCenter,
          child: BrickTabBar(
            items: _tabs,
            selectedIndex: 0,
            onSelected: chosen.add,
            dark: true,
            centerAction: BrickTabAction(
              icon: Icons.add,
              label: 'New scan',
              onPressed: () => added++,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('New scan'));
    expect(added, 1);
    expect(
      tester.getSemantics(find.bySemanticsLabel('New scan')),
      isSemantics(isButton: true, hasTapAction: true),
    );
    final action = tester.getRect(find.bySemanticsLabel('New scan'));
    expect(action.width, greaterThanOrEqualTo(48));
    expect(
      tester.getCenter(find.text('Photos')).dx,
      lessThan(action.center.dx),
    );
    expect(
      tester.getCenter(find.text('Files')).dx,
      greaterThan(action.center.dx),
    );
    await tester.tap(find.bySemanticsLabel('Files'));
    expect(chosen, [2]);
    handle.dispose();
  });

  testWidgets('the slider shows its value readout and eyebrow title', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        Padding(
          padding: const EdgeInsets.all(16),
          child: BrickSlider(
            value: 0.88,
            onChanged: (_) {},
            semanticLabel: 'Quality',
            label: 'Quality',
            valueLabel: '88%',
          ),
        ),
        textScale: 2,
        direction: TextDirection.rtl,
      ),
    );
    expect(find.text('88%'), findsOneWidget);
    expect(find.text('QUALITY'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a framed empty state keeps its action working', (tester) async {
    var tapped = 0;
    await tester.pumpWidget(
      host(
        BrickEmptyState(
          title: 'No documents',
          message: 'Scan a page to begin',
          framed: true,
          action: BrickButton(label: 'Scan', onPressed: () => tapped++),
        ),
        textScale: 2,
      ),
    );
    await tester.tap(find.text('Scan'));
    expect(tapped, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a segmented meter lists every labelled segment', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        const Padding(
          padding: EdgeInsets.all(16),
          child: BrickStorageMeter(
            label: 'Storage',
            valueLabel: '7 of 10 GB',
            segments: [
              BrickMeterSegment(
                fraction: 0.4,
                hue: BrickHue.cobalt,
                label: 'Photos',
              ),
              BrickMeterSegment(
                fraction: 0.3,
                hue: BrickHue.amber,
                label: 'Videos',
              ),
              BrickMeterSegment(fraction: 0.9, hue: BrickHue.slate),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Photos'), findsOneWidget);
    expect(find.text('Videos'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Storage')),
      isSemantics(value: '7 of 10 GB, Photos, Videos'),
    );
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  testWidgets('segment bars are drawn with widths in proportion', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const Padding(
          padding: EdgeInsets.all(16),
          child: BrickStorageMeter(
            label: 'Storage',
            valueLabel: '8 of 10 GB',
            segments: [
              BrickMeterSegment(fraction: 0.6, hue: BrickHue.cobalt),
              BrickMeterSegment(fraction: 0.2, hue: BrickHue.amber),
            ],
          ),
        ),
      ),
    );
    final colors = tester.element(find.byType(BrickStorageMeter)).brick.colors;
    Size barOf(BrickHue hue) => tester.getSize(
      find.byWidgetPredicate(
        (widget) => widget is ColoredBox && widget.color == colors.hue(hue),
      ),
    );
    final wide = barOf(BrickHue.cobalt);
    final narrow = barOf(BrickHue.amber);
    expect(wide.height, greaterThan(0));
    expect(narrow.height, wide.height);
    expect(wide.width, greaterThan(narrow.width * 2));
  });

  testWidgets('a section eyebrow is shown in upper case above the title', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const BrickSectionHeader(title: 'Recent', eyebrow: 'Library')),
    );
    expect(find.text('LIBRARY'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('LIBRARY')).dy,
      lessThan(tester.getTopLeft(find.text('Recent')).dy),
    );
  });

  testWidgets('a live top toast announces its message and settles when '
      'animations are off', (tester) async {
    final announced = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      (message) async {
        announced.add(message);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(
            SystemChannels.accessibility,
            null,
          ),
    );
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: host(
          Builder(
            builder: (context) => BrickButton(
              label: 'Open',
              onPressed: () => BrickToast.show(
                context,
                message: 'Uploading',
                live: true,
                duration: const Duration(seconds: 2),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pump();
    expect(find.text('Uploading'), findsOneWidget);
    expect(announced.toString(), contains('Uploading'));
    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(
      tester.getCenter(find.text('Uploading')).dy,
      lessThan(screen.height / 2),
    );
    BrickToast.dismiss();
    await tester.pumpAndSettle();
    expect(find.text('Uploading'), findsNothing);
  });
}
