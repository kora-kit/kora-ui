import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/host.dart';

enum _Choice { keep, remove, skip }

const List<BrickDeckAction<_Choice>> _actions = [
  BrickDeckAction(
    value: _Choice.remove,
    label: 'Remove',
    icon: Icons.delete_outline,
    direction: BrickSwipeDirection.start,
  ),
  BrickDeckAction(
    value: _Choice.skip,
    label: 'Later',
    icon: Icons.redo,
    direction: BrickSwipeDirection.up,
  ),
  BrickDeckAction(
    value: _Choice.keep,
    label: 'Keep',
    icon: Icons.favorite_border,
    direction: BrickSwipeDirection.end,
  ),
];

Widget _deck(
  List<_Choice> chosen, {
  bool enabled = true,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  bool dark = false,
}) => host(
  BrickSwipeDeck<_Choice>(
    cardKey: 'item-1',
    cardLabel: 'Item one',
    card: const Center(child: Text('Card')),
    actions: _actions,
    onAction: chosen.add,
    enabled: enabled,
  ),
  direction: direction,
  textScale: textScale,
  dark: dark,
);

Future<void> _swipe(WidgetTester tester, Offset by) async {
  await tester.drag(find.text('Card'), by);
  await tester.pumpAndSettle();
}

void main() {
  group('swipe deck', () {
    testWidgets('a long drag commits the action for its direction', (
      tester,
    ) async {
      final chosen = <_Choice>[];
      await tester.pumpWidget(_deck(chosen));
      await _swipe(tester, const Offset(500, 0));
      await _swipe(tester, const Offset(-500, 0));
      await _swipe(tester, const Offset(0, -500));
      expect(chosen, [_Choice.keep, _Choice.remove, _Choice.skip]);
    });

    testWidgets('right to left the same physical drag means the other end', (
      tester,
    ) async {
      final chosen = <_Choice>[];
      await tester.pumpWidget(_deck(chosen, direction: TextDirection.rtl));
      await _swipe(tester, const Offset(500, 0));
      expect(chosen, [_Choice.remove]);
    });

    testWidgets('a short drag commits nothing and the card returns', (
      tester,
    ) async {
      final chosen = <_Choice>[];
      await tester.pumpWidget(_deck(chosen));
      final before = tester.getCenter(find.text('Card'));
      await _swipe(tester, const Offset(40, 0));
      expect(chosen, isEmpty);
      expect(tester.getCenter(find.text('Card')), before);
    });

    testWidgets('every action has a button with the same effect', (
      tester,
    ) async {
      final chosen = <_Choice>[];
      await tester.pumpWidget(_deck(chosen));
      for (final action in _actions) {
        await tester.tap(find.text(action.label));
      }
      expect(chosen, _actions.map((a) => a.value));
    });

    testWidgets('every action is offered to a screen reader on the card', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final chosen = <_Choice>[];
      await tester.pumpWidget(_deck(chosen));
      final node = tester.getSemantics(find.bySemanticsLabel('Item one'));
      final owner = node.owner!;
      for (final action in _actions.reversed) {
        owner.performAction(
          node.id,
          SemanticsAction.customAction,
          CustomSemanticsAction.getIdentifier(
            CustomSemanticsAction(label: action.label),
          ),
        );
      }
      expect(chosen, _actions.reversed.map((a) => a.value));
      handle.dispose();
    });

    testWidgets('a disabled deck ignores drags and buttons', (tester) async {
      final chosen = <_Choice>[];
      await tester.pumpWidget(_deck(chosen, enabled: false));
      await _swipe(tester, const Offset(500, 0));
      await tester.tap(find.text('Keep'));
      expect(chosen, isEmpty);
    });

    for (final dark in [false, true]) {
      testWidgets('dark=$dark at text scale 2.0 right to left it fits', (
        tester,
      ) async {
        await tester.pumpWidget(
          _deck([], direction: TextDirection.rtl, textScale: 2, dark: dark),
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Later'), findsOneWidget);
      });
    }
  });

  group('storage meter', () {
    testWidgets('a known fraction is drawn clamped and an unknown one is not', (
      tester,
    ) async {
      Future<double?> drawn(double? fraction) async {
        await tester.pumpWidget(
          host(
            BrickStorageMeter(
              label: 'In the tray',
              valueLabel: '1.2 GB',
              fraction: fraction,
            ),
          ),
        );
        final bars = find.byType(LinearProgressIndicator);
        if (bars.evaluate().isEmpty) return null;
        return tester.widget<LinearProgressIndicator>(bars).value;
      }

      expect(await drawn(0.25), 0.25);
      expect(await drawn(3), 1);
      expect(await drawn(double.infinity), isNull);
      expect(await drawn(double.nan), isNull);
      expect(await drawn(null), isNull);
    });

    testWidgets('a screen reader hears the label and the value together', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(const BrickStorageMeter(label: 'Space freed', valueLabel: '3 GB')),
      );
      final data = tester
          .getSemantics(find.bySemanticsLabel('Space freed'))
          .getSemanticsData();
      expect(data.value, '3 GB');
      handle.dispose();
    });

    testWidgets('at text scale 2.0 right to left in dark it fits', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const BrickStorageMeter(
            label: 'Space freed this session',
            valueLabel: '12.4 GB',
            fraction: 0.5,
            detail: 'Returns when the system trash is emptied',
          ),
          textScale: 2,
          direction: TextDirection.rtl,
          dark: true,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('media tile and badge', () {
    testWidgets('without a preview the placeholder icon stands in', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const SizedBox.square(
            dimension: 120,
            child: BrickMediaTile(placeholderIcon: Icons.cloud_outlined),
          ),
        ),
      );
      expect(find.byIcon(Icons.cloud_outlined), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('badges and caption are shown over the tile', (tester) async {
      await tester.pumpWidget(
        host(
          const SizedBox.square(
            dimension: 120,
            child: BrickMediaTile(
              placeholderIcon: Icons.photo_outlined,
              badges: [BrickBadge(label: 'Not here', icon: Icons.cloud_off)],
              caption: '0:42',
            ),
          ),
        ),
      );
      expect(find.text('Not here'), findsOneWidget);
      expect(find.text('0:42'), findsOneWidget);
    });

    testWidgets('a badge carries its meaning in text, not only colour', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final tone in BrickBadgeTone.values) {
        await tester.pumpWidget(
          host(BrickBadge(label: 'Screen capture', tone: tone)),
        );
        expect(find.bySemanticsLabel('Screen capture'), findsOneWidget);
      }
      handle.dispose();
    });
  });
}
