import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/host.dart';

void main() {
  group('confirm sheet', () {
    Future<bool?> confirm(
      WidgetTester tester,
      Future<void> Function() act,
    ) async {
      bool? result;
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => BrickButton(
              label: 'Open',
              onPressed: () async {
                result = await BrickConfirmSheet.show(
                  context: context,
                  title: 'Delete 3 pages?',
                  message: 'They are removed from this device.',
                  confirmLabel: 'Delete',
                  cancelLabel: 'Keep',
                );
              },
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Delete 3 pages?'), findsOneWidget);
      await act();
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets('only the confirm action answers yes', (tester) async {
      expect(
        await confirm(tester, () => tester.tap(find.text('Delete'))),
        true,
      );
    });

    testWidgets('cancelling answers no', (tester) async {
      expect(await confirm(tester, () => tester.tap(find.text('Keep'))), false);
    });

    testWidgets('dismissing the sheet answers no', (tester) async {
      expect(
        await confirm(tester, () => tester.tapAt(const Offset(10, 10))),
        false,
      );
    });
  });

  group('tile grid', () {
    Widget grid({
      required Set<Object> selected,
      required bool selecting,
      required List<String> log,
    }) => host(
      BrickTileGrid<int>(
        items: const [1, 2, 3, 4],
        keyOf: (item) => item,
        labelOf: (item) => 'Page $item',
        tileBuilder: (_, item) => Center(child: Text('$item')),
        selected: selected,
        selecting: selecting,
        onOpen: (item) => log.add('open $item'),
        onToggle: (item) => log.add('toggle $item'),
      ),
    );

    testWidgets('a tap opens outside selection and toggles inside it', (
      tester,
    ) async {
      final log = <String>[];
      await tester.pumpWidget(grid(selected: {}, selecting: false, log: log));
      await tester.tap(find.text('2'));
      await tester.pumpWidget(grid(selected: {2}, selecting: true, log: log));
      await tester.tap(find.text('3'));
      expect(log, ['open 2', 'toggle 3']);
    });

    testWidgets('a long press starts selection from any tile', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(grid(selected: {}, selecting: false, log: log));
      await tester.longPress(find.text('4'));
      expect(log, ['toggle 4']);
    });

    testWidgets('a long-press drag selects every tile it passes over', (
      tester,
    ) async {
      final selected = <int>{};
      Widget dragGrid() => host(
        StatefulBuilder(
          builder: (context, setState) => BrickTileGrid<int>(
            items: const [1, 2, 3, 4, 5, 6],
            keyOf: (item) => item,
            labelOf: (item) => 'Page $item',
            tileBuilder: (_, item) => Center(child: Text('$item')),
            selected: selected,
            selecting: selected.isNotEmpty,
            onToggle: (_) {},
            onDragSelect: (item, {required select}) => setState(
              () => select ? selected.add(item) : selected.remove(item),
            ),
          ),
        ),
      );
      await tester.pumpWidget(dragGrid());
      Future<void> drag(String from, List<String> over) async {
        final gesture = await tester.startGesture(
          tester.getCenter(find.text(from)),
        );
        await tester.pump(kLongPressTimeout + kPressTimeout);
        for (final label in over) {
          await gesture.moveTo(tester.getCenter(find.text(label)));
          await tester.pump();
        }
        await gesture.up();
        await tester.pump();
      }

      await drag('1', ['2', '3']);
      expect(selected, {1, 2, 3});
      await drag('2', ['3']);
      expect(selected, {1});
    });

    testWidgets('selected tiles are marked by more than colour and announced', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(grid(selected: {1, 3}, selecting: true, log: []));
      expect(find.byIcon(Icons.check), findsNWidgets(2));
      expect(
        tester.getSemantics(find.text('1')),
        isSemantics(label: 'Page 1', isSelected: true, isButton: true),
      );
      expect(
        tester.getSemantics(find.text('2')),
        isSemantics(label: 'Page 2', isSelected: false, isButton: true),
      );
      semantics.dispose();
    });

    testWidgets('tiles are at least the minimum tap target', (tester) async {
      await tester.pumpWidget(grid(selected: {}, selecting: false, log: []));
      final size = tester.getSize(
        find.ancestor(of: find.text('1'), matching: find.byType(InkWell)),
      );
      final target = BrickTokens.light.spacing.minTapTarget;
      expect(size.width, greaterThanOrEqualTo(target));
      expect(size.height, greaterThanOrEqualTo(target));
    });
  });
}
