import 'package:brick_ui/brick_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/host.dart';

void main() {
  group('button', () {
    testWidgets('every size keeps the minimum tap target', (tester) async {
      for (final size in BrickButtonSize.values) {
        await tester.pumpWidget(
          host(
            Center(
              child: BrickButton(
                label: 'Go',
                size: size,
                variant: BrickButtonVariant.gray,
                onPressed: () {},
              ),
            ),
          ),
        );
        final box = tester.getSize(find.byType(BrickButton));
        expect(box.height, greaterThanOrEqualTo(48), reason: size.name);
        expect(box.width, greaterThanOrEqualTo(48), reason: size.name);
      }
    });

    testWidgets('loading keeps the width and blocks taps', (tester) async {
      var taps = 0;
      Widget button({required bool loading}) => host(
        Center(
          child: BrickButton(
            label: 'Send report',
            loading: loading,
            onPressed: () => taps++,
          ),
        ),
      );
      await tester.pumpWidget(button(loading: false));
      final idle = tester.getSize(find.byType(BrickButton)).width;
      await tester.pumpWidget(button(loading: true));
      await tester.pump();
      expect(tester.getSize(find.byType(BrickButton)).width, idle);
      await tester.tap(find.byType(BrickButton), warnIfMissed: false);
      expect(taps, 0);
    });

    testWidgets('an expanded button answers taps across its full width', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        host(
          BrickButton(label: 'Continue', expand: true, onPressed: () => taps++),
        ),
      );
      final rect = tester.getRect(find.byType(BrickButton));
      expect(
        rect.width,
        greaterThan(tester.getSize(find.text('Continue')).width * 2),
      );
      await tester.tapAt(Offset(rect.left + 4, rect.center.dy));
      await tester.tapAt(Offset(rect.right - 4, rect.center.dy));
      expect(taps, 2);
    });

    testWidgets('a button without a handler is announced as disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(const Center(child: BrickButton(label: 'Go', onPressed: null))),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Go')),
        isSemantics(
          label: 'Go',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });
  });

  group('switch', () {
    Widget toggle(ValueChanged<bool> onChanged, {bool rtl = false}) => host(
      Center(
        child: BrickSwitch(
          value: false,
          onChanged: onChanged,
          semanticLabel: 'Wi-Fi',
        ),
      ),
      direction: rtl ? TextDirection.rtl : TextDirection.ltr,
    );

    testWidgets('dragging the knob toward the end turns it on', (tester) async {
      bool? seen;
      await tester.pumpWidget(toggle((value) => seen = value));
      await tester.drag(find.byType(BrickSwitch), const Offset(-30, 0));
      expect(seen, isNull);
      await tester.drag(find.byType(BrickSwitch), const Offset(30, 0));
      expect(seen, isTrue);
    });

    testWidgets('right to left, the end is on the left', (tester) async {
      bool? seen;
      await tester.pumpWidget(toggle((value) => seen = value, rtl: true));
      await tester.drag(find.byType(BrickSwitch), const Offset(-30, 0));
      expect(seen, isTrue);
    });
  });

  testWidgets('a segment is chosen from anywhere in its tap target', (
    tester,
  ) async {
    int? chosen;
    await tester.pumpWidget(
      host(
        Center(
          child: BrickSegmentedChoice<int>(
            segments: const [
              BrickSegment(value: 0, label: 'Day'),
              BrickSegment(value: 1, label: 'Week'),
            ],
            selected: 0,
            onChanged: (value) => chosen = value,
          ),
        ),
      ),
    );
    final rect = tester.getRect(find.byType(BrickSegmentedChoice<int>));
    await tester.tapAt(Offset(rect.right - 8, rect.top + 1));
    expect(chosen, 1);
  });

  group('input', () {
    testWidgets('the clear button shows only with text and empties the field', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final changes = <String>[];
      await tester.pumpWidget(
        host(
          BrickInput(
            label: 'Name',
            controller: controller,
            clearLabel: 'Clear',
            onChanged: changes.add,
          ),
        ),
      );
      expect(find.bySemanticsLabel('Clear'), findsNothing);
      await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Desk');
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Clear'));
      await tester.pump();
      expect(controller.text, isEmpty);
      expect(changes.last, isEmpty);
      expect(find.bySemanticsLabel('Clear'), findsNothing);
    });

    testWidgets('an error is shown with an icon, not colour alone', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(const BrickInput(label: 'Port', errorText: 'Use 1 to 65535')),
      );
      expect(find.text('Use 1 to 65535'), findsOneWidget);
      expect(find.byIcon(Icons.error_rounded), findsOneWidget);
    });
  });

  group('search field', () {
    testWidgets('cancel appears while focused and clears and leaves', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      var cancels = 0;
      await tester.pumpWidget(
        host(
          BrickSearchField(
            hint: 'Search',
            controller: controller,
            cancelLabel: 'Cancel',
            onCancel: () => cancels++,
          ),
        ),
      );
      expect(find.text('Cancel'), findsNothing);
      await tester.tap(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'tax');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(cancels, 1);
      expect(controller.text, isEmpty);
      expect(find.text('Cancel'), findsNothing);
    });

    testWidgets('without a cancel label no cancel is offered', (tester) async {
      await tester.pumpWidget(
        host(const BrickSearchField(hint: 'Search', clearLabel: 'Clear')),
      );
      await tester.tap(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'a');
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Clear'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Clear'));
      await tester.pump();
      expect(find.text('a'), findsNothing);
    });
  });

  group('slider', () {
    testWidgets('announces its label and value and reports a drag', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var value = 0.5;
      double? ended;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => BrickSlider(
              value: value,
              semanticLabel: 'Brightness',
              semanticValue: (v) => '${(v * 100).round()} percent',
              leadingIcon: Icons.light_mode_outlined,
              onChanged: (next) => setState(() => value = next),
              onChangeEnd: (next) => ended = next,
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(Slider)),
        isSemantics(label: 'Brightness', value: '50 percent'),
      );
      await tester.drag(find.byType(Slider), const Offset(-400, 0));
      await tester.pump();
      expect(value, 0);
      expect(ended, 0);
      handle.dispose();
    });

    testWidgets('divisions snap to steps', (tester) async {
      double? seen;
      await tester.pumpWidget(
        host(
          BrickSlider(
            value: 0,
            max: 4,
            divisions: 4,
            semanticLabel: 'Size',
            onChanged: (next) => seen = next,
          ),
        ),
      );
      final rect = tester.getRect(find.byType(Slider));
      await tester.tapAt(Offset(rect.left + rect.width * 0.55, rect.center.dy));
      expect(seen, 2);
    });
  });

  group('stepper', () {
    Widget stepper(int value, ValueChanged<int> onChanged) => host(
      Center(
        child: BrickStepper(
          value: value,
          min: 1,
          max: 9,
          step: 2,
          decreaseLabel: 'Fewer copies',
          increaseLabel: 'More copies',
          onChanged: onChanged,
        ),
      ),
    );

    testWidgets('steps by its step and stops at the bounds', (tester) async {
      final seen = <int>[];
      await tester.pumpWidget(stepper(8, seen.add));
      await tester.tap(find.bySemanticsLabel('More copies'));
      await tester.tap(find.bySemanticsLabel('Fewer copies'));
      expect(seen, [9, 6]);
    });

    testWidgets('the control at a bound is announced as disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(stepper(1, (_) {}));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Fewer copies')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      expect(
        tester.getSize(find.byType(BrickStepper)).height,
        greaterThanOrEqualTo(48),
      );
      handle.dispose();
    });
  });

  testWidgets('selection, light and medium reach distinct haptics', (
    tester,
  ) async {
    final calls = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') calls.add(call.arguments);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await BrickHaptics.selection();
    await BrickHaptics.light();
    await BrickHaptics.medium();
    await BrickHaptics.tap();
    await BrickHaptics.impact();
    expect(calls, [
      'HapticFeedbackType.selectionClick',
      'HapticFeedbackType.lightImpact',
      'HapticFeedbackType.mediumImpact',
      'HapticFeedbackType.lightImpact',
      'HapticFeedbackType.mediumImpact',
    ]);
  });
}
