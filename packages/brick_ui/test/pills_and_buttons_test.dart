import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/host.dart';

void main() {
  testWidgets('a pill bar reports the chosen value and marks it selected', (
    tester,
  ) async {
    var chosen = 'b';
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, setState) => BrickPillBar<String>(
            pills: const [
              BrickPill(value: 'a', label: 'Original'),
              BrickPill(value: 'b', label: 'Clean'),
            ],
            selected: chosen,
            onChanged: (value) => setState(() => chosen = value),
          ),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Clean')),
      isSemantics(isSelected: true, hasSelectedState: true),
    );
    await tester.tap(find.text('Original'));
    await tester.pumpAndSettle();
    expect(chosen, 'a');
    expect(
      tester.getSemantics(find.bySemanticsLabel('Original')),
      isSemantics(isSelected: true, hasSelectedState: true),
    );
  });

  testWidgets('a long press on a pill reports its value', (tester) async {
    String? held;
    await tester.pumpWidget(
      host(
        BrickPillBar<String>(
          pills: const [BrickPill(value: 'a', label: 'Bills')],
          selected: null,
          onChanged: (_) {},
          onLongPress: (value) => held = value,
        ),
      ),
    );
    await tester.longPress(find.text('Bills'));
    expect(held, 'a');
  });

  testWidgets('an icon button reads its badge and meets the tap target', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      host(
        Center(
          child: BrickIconButton(
            icon: Icons.picture_as_pdf,
            label: 'Pages',
            badge: '3',
            shape: BrickIconButtonShape.square,
            onPressed: () => taps++,
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Pages, 3'));
    expect(taps, 1);
    expect(
      tester.getSize(find.byType(BrickIconButton)).height,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets('a search bar is announced as a field and opens on tap', (
    tester,
  ) async {
    var opened = false;
    await tester.pumpWidget(
      host(BrickSearchBar(hint: 'Search', onTap: () => opened = true)),
    );
    await tester.tap(find.text('Search'));
    expect(opened, isTrue);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Search')),
      isSemantics(isTextField: true),
    );
  });
}
