import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/host.dart';

void main() {
  group('switch', () {
    testWidgets('tapping the row flips the value and reports it toggled', (
      tester,
    ) async {
      var on = false;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => BrickSwitchItem(
              title: 'Auto capture',
              subtitle: on ? 'On' : 'Off',
              icon: Icons.bolt,
              value: on,
              onChanged: (value) => setState(() => on = value),
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Auto capture')),
        isSemantics(isToggled: false, hasToggledState: true),
      );
      await tester.tap(find.text('Auto capture'));
      await tester.pumpAndSettle();
      expect(on, isTrue);
      expect(find.text('On'), findsOneWidget);
      expect(
        tester.getSemantics(find.text('Auto capture')),
        isSemantics(isToggled: true, hasToggledState: true),
      );
    });

    testWidgets('a disabled switch ignores taps', (tester) async {
      await tester.pumpWidget(
        host(
          const BrickSwitch(value: true, onChanged: null, semanticLabel: 'x'),
        ),
      );
      await tester.tap(find.byType(BrickSwitch));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('the switch alone meets the tap target', (tester) async {
      await tester.pumpWidget(
        host(BrickSwitch(value: false, onChanged: (_) {})),
      );
      final size = tester.getSize(find.byType(BrickSwitch));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    });
  });

  testWidgets('the shutter fires once and goes quiet while busy', (
    tester,
  ) async {
    var shots = 0;
    await tester.pumpWidget(
      host(
        Center(
          child: BrickShutter(label: 'Take photo', onPressed: () => shots++),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Take photo'));
    await tester.pumpAndSettle();
    expect(shots, 1);
    await tester.pumpWidget(
      host(
        Center(
          child: BrickShutter(
            label: 'Take photo',
            busy: true,
            onPressed: () => shots++,
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Take photo'));
    await tester.pump();
    expect(shots, 1);
  });

  testWidgets('a status chip reads its label and fits at large text', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const Center(
          child: BrickStatusChip(
            label: 'Edges locked',
            tone: BrickTone.success,
            live: true,
          ),
        ),
        textScale: 2,
      ),
    );
    expect(find.bySemanticsLabel('Edges locked'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a dark zone gives its subtree dark tokens', (tester) async {
    late Brightness seen;
    await tester.pumpWidget(
      host(
        BrickDarkZone(
          accent: BrickAccent.ember,
          child: Builder(
            builder: (context) {
              seen = Theme.of(context).brightness;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(seen, Brightness.dark);
  });
}
