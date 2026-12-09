import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/host.dart';

Widget _opener(Future<void> Function(BuildContext context) open) => Builder(
  builder: (context) =>
      BrickButton(label: 'Open', onPressed: () => open(context)),
);

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

void main() {
  group('bottom sheet', () {
    testWidgets('the close label dismisses with no answer', (tester) async {
      String? result = 'unset';
      await tester.pumpWidget(
        host(
          _opener((context) async {
            result = await BrickBottomSheet.show<String>(
              context: context,
              title: 'Filters',
              closeLabel: 'Done',
              builder: (_) => const Text('body'),
            );
          }),
        ),
      );
      await _open(tester);
      expect(find.text('Filters'), findsOneWidget);
      expect(find.bySemanticsLabel('Done'), findsOneWidget);
      await tester.tap(find.text('Done').hitTestable());
      await tester.pumpAndSettle();
      expect(find.text('body'), findsNothing);
      expect(result, isNull);
    });

    testWidgets('a sheet that is not dismissible ignores the scrim', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          _opener(
            (context) => BrickBottomSheet.show<void>(
              context: context,
              title: 'Working',
              dismissible: false,
              builder: (_) => const Text('busy'),
            ),
          ),
        ),
      );
      await _open(tester);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('busy'), findsOneWidget);
    });
  });

  group('action sheet', () {
    Future<String?> choose(WidgetTester tester, String tap) async {
      String? chosen = 'unset';
      await tester.pumpWidget(
        host(
          _opener((context) async {
            chosen = await BrickActionSheet.show<String>(
              context: context,
              title: 'Page',
              message: 'Choose what to do with this page.',
              cancelLabel: 'Cancel',
              actions: const [
                BrickSheetAction(value: 'share', label: 'Share'),
                BrickSheetAction(
                  value: 'delete',
                  label: 'Delete',
                  destructive: true,
                ),
              ],
            );
          }),
        ),
      );
      await _open(tester);
      expect(find.text('Choose what to do with this page.'), findsOneWidget);
      await tester.tap(find.text(tap));
      await tester.pumpAndSettle();
      return chosen;
    }

    testWidgets('a destructive action still answers its value', (tester) async {
      expect(await choose(tester, 'Delete'), 'delete');
    });

    testWidgets('cancel answers nothing', (tester) async {
      expect(await choose(tester, 'Cancel'), isNull);
    });

    testWidgets('actions with icons show them as tiles and a destructive '
        'action sits in its own group', (tester) async {
      await tester.pumpWidget(
        host(
          _opener(
            (context) => BrickActionSheet.show<int>(
              context: context,
              title: 'Page',
              actions: const [
                BrickSheetAction(value: 1, label: 'Turn', icon: Icons.refresh),
                BrickSheetAction(value: 2, label: 'Crop', icon: Icons.crop),
                BrickSheetAction(
                  value: 3,
                  label: 'Delete',
                  icon: Icons.delete,
                  destructive: true,
                ),
              ],
            ),
          ),
        ),
      );
      await _open(tester);
      expect(find.byType(BrickIconTile), findsNWidgets(3));
      BrickListSection groupOf(String label) => tester.widget(
        find.ancestor(
          of: find.text(label),
          matching: find.byType(BrickListSection),
        ),
      );
      expect(groupOf('Turn'), same(groupOf('Crop')));
      expect(groupOf('Delete'), isNot(same(groupOf('Turn'))));
    });

    testWidgets('every action row is at least a tap target tall', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          _opener(
            (context) => BrickActionSheet.show<int>(
              context: context,
              title: 'Pick',
              actions: const [BrickSheetAction(value: 1, label: 'One')],
            ),
          ),
        ),
      );
      await _open(tester);
      final row = find.ancestor(
        of: find.text('One'),
        matching: find.byType(InkWell),
      );
      expect(
        tester.getSize(row).height,
        greaterThanOrEqualTo(BrickTokens.light.spacing.minTapTarget),
      );
    });
  });

  group('alert', () {
    Future<void> pumpAlert(
      WidgetTester tester,
      List<BrickAlertAction<String>> actions,
      void Function(String?) onResult, {
      double textScale = 1,
      TextDirection direction = TextDirection.ltr,
    }) async {
      await tester.pumpWidget(
        host(
          _opener((context) async {
            onResult(
              await BrickAlert.show<String>(
                context,
                title: 'Discard changes?',
                message: 'Your edits to this page will be lost.',
                actions: actions,
              ),
            );
          }),
          textScale: textScale,
          direction: direction,
        ),
      );
      await _open(tester);
    }

    const pair = [
      BrickAlertAction(value: 'keep', label: 'Keep', isDefault: true),
      BrickAlertAction(value: 'discard', label: 'Discard', destructive: true),
    ];

    testWidgets('returns the chosen action', (tester) async {
      String? result;
      await pumpAlert(tester, pair, (value) => result = value);
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(result, 'discard');
      expect(find.text('Discard changes?'), findsNothing);
    });

    testWidgets('tapping outside does not dismiss it', (tester) async {
      await pumpAlert(tester, pair, (_) {});
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
    });

    testWidgets('two short actions sit side by side, three stack', (
      tester,
    ) async {
      await pumpAlert(tester, pair, (_) {});
      expect(
        tester.getCenter(find.text('Keep')).dy,
        tester.getCenter(find.text('Discard')).dy,
      );
      await tester.tap(find.text('Keep'));
      await tester.pumpAndSettle();
      await pumpAlert(tester, const [
        ...pair,
        BrickAlertAction(value: 'later', label: 'Later'),
      ], (_) {});
      final keep = tester.getCenter(find.text('Keep')).dy;
      final discard = tester.getCenter(find.text('Discard')).dy;
      final later = tester.getCenter(find.text('Later')).dy;
      expect(keep, lessThan(discard));
      expect(discard, lessThan(later));
    });

    testWidgets('fits at text scale 2.0 right to left with tap targets', (
      tester,
    ) async {
      await pumpAlert(
        tester,
        pair,
        (_) {},
        textScale: 2,
        direction: TextDirection.rtl,
      );
      expect(tester.takeException(), isNull);
      final button = find.ancestor(
        of: find.text('Keep'),
        matching: find.byType(InkWell),
      );
      expect(
        tester.getSize(button).height,
        greaterThanOrEqualTo(BrickTokens.light.spacing.minTapTarget),
      );
    });
  });

  group('toast', () {
    testWidgets('announces, shows and leaves after its duration', (
      tester,
    ) async {
      final announced = <Object?>[];
      tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(SystemChannels.accessibility, (
            message,
          ) async {
            announced.add(message);
            return null;
          });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockDecodedMessageHandler<Object?>(
              SystemChannels.accessibility,
              null,
            ),
      );
      await tester.pumpWidget(
        host(
          _opener((context) async {
            BrickToast.show(
              context,
              message: 'Copied',
              icon: Icons.check_rounded,
              tone: BrickTone.success,
              duration: const Duration(seconds: 2),
            );
          }),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Copied'), findsOneWidget);
      expect(announced.toString(), contains('Copied'));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Copied'), findsNothing);
    });

    testWidgets('a new toast replaces the one on screen', (tester) async {
      var count = 0;
      await tester.pumpWidget(
        host(
          _opener((context) async {
            count++;
            BrickToast.show(context, message: 'Saved $count');
          }),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Open'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Saved 1'), findsNothing);
      expect(find.text('Saved 2'), findsOneWidget);
      BrickToast.dismiss();
      await tester.pumpAndSettle();
      expect(find.text('Saved 2'), findsNothing);
    });

    testWidgets('tapping a bottom toast dismisses it early', (tester) async {
      await tester.pumpWidget(
        host(
          _opener((context) async {
            BrickToast.show(
              context,
              message: 'Moved to trash',
              position: BrickToastPosition.bottom,
            );
          }),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      expect(
        tester.getCenter(find.text('Moved to trash')).dy,
        greaterThan(screen.height / 2),
      );
      await tester.tap(find.text('Moved to trash'));
      await tester.pumpAndSettle();
      expect(find.text('Moved to trash'), findsNothing);
    });
  });

  testWidgets('an open-ended progress with a spinner shows no bar', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const BrickProgress(label: 'Preparing', spinner: true)),
    );
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.text('Preparing'), findsOneWidget);
    await tester.pumpWidget(
      host(const BrickProgress(label: 'Preparing', value: 0.3, spinner: true)),
    );
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('a warning banner carries an icon even when none is given', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const BrickStatusBanner(
          message: 'Storage almost full',
          tone: BrickTone.warning,
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(BrickStatusBanner),
        matching: find.byType(Icon),
      ),
      findsOneWidget,
    );
  });

  for (final dark in [false, true]) {
    testWidgets('empty state and unlock panel fit at text scale 2.0 right to '
        'left (dark: $dark)', (tester) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(
          ListView(
            children: [
              const SizedBox(
                height: 700,
                child: BrickEmptyState(
                  title: 'No documents on this device yet',
                  message: 'Scan a page or import a file to get started.',
                  icon: Icons.description_outlined,
                ),
              ),
              BrickUnlockPanel(
                headline: 'Unlock everything',
                benefits: const ['Unlimited pages', 'Text recognition'],
                buyLabel: 'Buy',
                restoreLabel: 'Restore purchase',
                notice: 'The store could not be reached.',
                onBuy: () {},
                onRestore: () {},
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
      expect(find.text('Restore purchase'), findsOneWidget);
    });
  }
}
