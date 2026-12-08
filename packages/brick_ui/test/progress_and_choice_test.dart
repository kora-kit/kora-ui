import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/host.dart';

enum _View { pages, text, both }

const List<BrickSegment<_View>> _segments = [
  BrickSegment(value: _View.pages, label: 'Pages'),
  BrickSegment(value: _View.text, label: 'Recognised text'),
  BrickSegment(value: _View.both, label: 'Side by side'),
];

void main() {
  group('progress', () {
    testWidgets('a known fraction is shown and out-of-range values clamp', (
      tester,
    ) async {
      Future<double?> shown(double? value) async {
        await tester.pumpWidget(
          host(BrickProgress(label: 'Importing', value: value)),
        );
        return tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value;
      }

      expect(await shown(0.4), 0.4);
      expect(await shown(1.7), 1);
      expect(await shown(-3), 0);
      expect(await shown(null), isNull);
      expect(await shown(double.nan), isNull);
    });

    testWidgets('cancel is offered only with a handler and fires once', (
      tester,
    ) async {
      var cancels = 0;
      await tester.pumpWidget(
        host(const BrickProgress(label: 'Importing', cancelLabel: 'Stop')),
      );
      expect(find.text('Stop'), findsNothing);
      await tester.pumpWidget(
        host(
          BrickProgress(
            label: 'Importing',
            cancelLabel: 'Stop',
            onCancel: () => cancels++,
          ),
        ),
      );
      await tester.tap(find.text('Stop'));
      expect(cancels, 1);
    });

    testWidgets('while cancelling, further cancel taps are ignored', (
      tester,
    ) async {
      var cancels = 0;
      await tester.pumpWidget(
        host(
          BrickProgress(
            label: 'Importing',
            value: 0.5,
            cancelLabel: 'Stop',
            cancelling: true,
            onCancel: () => cancels++,
          ),
        ),
      );
      await tester.tap(find.text('Stop'), warnIfMissed: false);
      expect(cancels, 0);
    });
  });

  group('segmented choice', () {
    testWidgets('choosing another segment reports it; the current one is '
        'not reported again', (tester) async {
      final chosen = <_View>[];
      await tester.pumpWidget(
        host(
          BrickSegmentedChoice<_View>(
            segments: _segments,
            selected: _View.pages,
            onChanged: chosen.add,
          ),
        ),
      );
      await tester.tap(find.text('Pages'));
      await tester.tap(find.text('Side by side'));
      expect(chosen, [_View.both]);
    });

    testWidgets('screen readers hear which segment is selected', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          BrickSegmentedChoice<_View>(
            segments: _segments,
            selected: _View.text,
            onChanged: (_) {},
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Recognised text')),
        isSemantics(label: 'Recognised text', isSelected: true, isButton: true),
      );
      expect(
        tester.getSemantics(find.text('Pages')),
        isSemantics(label: 'Pages', isSelected: false, isButton: true),
      );
      semantics.dispose();
    });

    testWidgets('without a handler every segment is announced as disabled', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const BrickSegmentedChoice<_View>(
            segments: _segments,
            selected: _View.pages,
            onChanged: null,
          ),
        ),
      );
      for (final segment in _segments) {
        expect(
          tester.getSemantics(find.text(segment.label)),
          isSemantics(
            label: segment.label,
            hasEnabledState: true,
            isEnabled: false,
          ),
        );
      }
      semantics.dispose();
    });

    testWidgets('segments fit a narrow screen at double text size and '
        'follow right-to-left order', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(
          BrickSegmentedChoice<_View>(
            segments: _segments,
            selected: _View.pages,
            onChanged: (_) {},
          ),
          textScale: 2,
          direction: TextDirection.rtl,
        ),
      );
      expect(tester.takeException(), isNull);
      final pages = tester.getCenter(find.text('Pages'));
      final both = tester.getCenter(find.text('Side by side'));
      expect(pages.dx, greaterThan(both.dx));
      final height = tester.getSize(find.byType(BrickSegmentedChoice<_View>));
      expect(
        height.height,
        greaterThanOrEqualTo(BrickTokens.light.spacing.minTapTarget),
      );
    });
  });
}
