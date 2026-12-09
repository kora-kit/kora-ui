import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/host.dart';

void _perform(WidgetTester tester, Finder finder, String label) {
  final node = tester.getSemantics(finder);
  node.owner!.performAction(
    node.id,
    SemanticsAction.customAction,
    CustomSemanticsAction.getIdentifier(CustomSemanticsAction(label: label)),
  );
}

int _countNodes(SemanticsNode anyNode) {
  var count = 0;
  bool visit(SemanticsNode node) {
    count++;
    node.visitChildren(visit);
    return true;
  }

  visit(anyNode.owner!.rootSemanticsNode!);
  return count;
}

Widget _swipeRow(List<String> log, {bool fullSwipe = false}) =>
    BrickListSection(
      children: [
        BrickSwipeActions(
          fullSwipe: fullSwipe,
          actions: [
            BrickSwipeAction(
              label: 'Pin',
              icon: Icons.push_pin,
              onPressed: () => log.add('pin'),
            ),
            BrickSwipeAction(
              label: 'Delete',
              icon: Icons.delete,
              tone: BrickSwipeTone.danger,
              onPressed: () => log.add('delete'),
            ),
          ],
          child: BrickListItem(title: 'Inbox', onTap: () => log.add('open')),
        ),
      ],
    );

void main() {
  group('passcode', () {
    testWidgets('typing a full code reports every digit and completes once', (
      tester,
    ) async {
      final changes = <String>[];
      final completed = <String>[];
      await tester.pumpWidget(
        host(
          BrickPasscode(
            semanticLabel: 'Code',
            onChanged: changes.add,
            onCompleted: completed.add,
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), '12');
      await tester.enterText(find.byType(TextField), '1234');
      await tester.pump();
      expect(changes, ['12', '1234']);
      expect(completed, ['1234']);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('letters are dropped and the length is capped', (tester) async {
      final completed = <String>[];
      await tester.pumpWidget(
        host(
          BrickPasscode(
            semanticLabel: 'Code',
            length: 6,
            onCompleted: completed.add,
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'a1b2c3d4e5f6g7');
      await tester.pump();
      expect(completed, ['123456']);
    });

    testWidgets('an obscured code hides its digits', (tester) async {
      await tester.pumpWidget(
        host(const BrickPasscode(semanticLabel: 'Code', obscure: true)),
      );
      await tester.enterText(find.byType(TextField), '98');
      await tester.pump();
      expect(find.text('9'), findsNothing);
      expect(find.text('8'), findsNothing);
    });

    testWidgets('an error shows its text and settles back in place', (
      tester,
    ) async {
      Widget code({required bool error}) => host(
        BrickPasscode(
          semanticLabel: 'Code',
          error: error,
          errorText: 'Wrong code',
        ),
      );
      await tester.pumpWidget(code(error: false));
      final rest = tester.getTopLeft(find.byType(TextField));
      expect(find.text('Wrong code'), findsNothing);
      await tester.pumpWidget(code(error: true));
      await tester.pumpAndSettle();
      expect(find.text('Wrong code'), findsOneWidget);
      expect(tester.getTopLeft(find.byType(TextField)), rest);
    });

    testWidgets('is labelled for a screen reader and fits at double text', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const BrickPasscode(semanticLabel: 'Unlock code', length: 6),
          textScale: 2,
          direction: TextDirection.rtl,
        ),
      );
      await tester.enterText(find.byType(TextField), '123456');
      await tester.pump();
      expect(find.bySemanticsLabel(RegExp('Unlock code')), findsOneWidget);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });
  });

  group('skeleton', () {
    testWidgets('adds nothing for a screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      Future<int> nodesWith({required bool skeletons}) async {
        await tester.pumpWidget(
          host(
            Column(
              children: [
                if (skeletons) ...const [
                  BrickSkeleton.line(),
                  BrickSkeleton.circle(),
                  BrickSkeletonRow(),
                ],
                const Text('Loaded'),
              ],
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        return _countNodes(tester.getSemantics(find.text('Loaded')));
      }

      final without = await nodesWith(skeletons: false);
      final withSkeletons = await nodesWith(skeletons: true);
      expect(withSkeletons, without);
      handle.dispose();
    });

    testWidgets('stands still when animations are off', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: host(const BrickSkeletonRow()),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('expandable', () {
    testWidgets('tapping the title reveals the body and reports the state', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final changes = <bool>[];
      await tester.pumpWidget(
        host(
          BrickListSection(
            children: [
              BrickExpandable(
                title: 'Details',
                onChanged: changes.add,
                child: const Text('Hidden body'),
              ),
            ],
          ),
        ),
      );
      expect(find.text('Hidden body'), findsNothing);
      expect(
        tester.getSemantics(find.text('Details')),
        isSemantics(hasExpandedState: true, isExpanded: false),
      );
      await tester.tap(find.text('Details'));
      await tester.pumpAndSettle();
      expect(find.text('Hidden body'), findsOneWidget);
      expect(changes, [true]);
      expect(
        tester.getSemantics(find.text('Details')),
        isSemantics(hasExpandedState: true, isExpanded: true),
      );
      await tester.tap(find.text('Details'));
      await tester.pumpAndSettle();
      expect(find.text('Hidden body'), findsNothing);
      expect(changes, [true, false]);
      handle.dispose();
    });

    testWidgets('starts open when asked and fits at double text in RTL', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const BrickExpandable(
            title: 'Storage details',
            subtitle: 'Counted on this device',
            icon: Icons.storage,
            initiallyExpanded: true,
            child: Text('Body'),
          ),
          textScale: 2,
          direction: TextDirection.rtl,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Body'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('swipe actions', () {
    testWidgets('a drag toward the start reveals actions that can be tapped', (
      tester,
    ) async {
      final log = <String>[];
      await tester.pumpWidget(host(_swipeRow(log)));
      expect(find.text('Delete'), findsNothing);
      await tester.drag(find.text('Inbox'), const Offset(-200, 0));
      await tester.pumpAndSettle();
      expect(find.text('Pin'), findsOneWidget);
      await tester.tap(find.text('Pin'));
      await tester.pumpAndSettle();
      expect(log, ['pin']);
      expect(find.text('Pin'), findsNothing);
    });

    testWidgets('tapping the open row closes it without opening it', (
      tester,
    ) async {
      final log = <String>[];
      await tester.pumpWidget(host(_swipeRow(log)));
      await tester.drag(find.text('Inbox'), const Offset(-200, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BrickListItem));
      await tester.pumpAndSettle();
      expect(find.text('Delete'), findsNothing);
      expect(log, isEmpty);
      await tester.tap(find.text('Inbox'));
      expect(log, ['open']);
    });

    testWidgets('in RTL the row opens with a drag the other way', (
      tester,
    ) async {
      final log = <String>[];
      await tester.pumpWidget(
        host(_swipeRow(log), direction: TextDirection.rtl),
      );
      await tester.drag(find.text('Inbox'), const Offset(-200, 0));
      await tester.pumpAndSettle();
      expect(find.text('Delete'), findsNothing);
      await tester.drag(find.text('Inbox'), const Offset(200, 0));
      await tester.pumpAndSettle();
      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('a full swipe runs the last action', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(host(_swipeRow(log, fullSwipe: true)));
      await tester.drag(find.text('Inbox'), const Offset(-700, 0));
      await tester.pumpAndSettle();
      expect(log, ['delete']);
    });

    testWidgets('every action is offered to a screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      final log = <String>[];
      await tester.pumpWidget(host(_swipeRow(log)));
      _perform(tester, find.text('Inbox'), 'Delete');
      _perform(tester, find.text('Inbox'), 'Pin');
      expect(log, ['delete', 'pin']);
      handle.dispose();
    });
  });
}
