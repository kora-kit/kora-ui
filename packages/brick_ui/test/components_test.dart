import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Widget child) => MaterialApp(
  theme: BrickTheme.light(),
  home: BrickScaffold(title: 'Host', body: child),
);

void main() {
  testWidgets('a loading button ignores taps and a ready one fires', (
    tester,
  ) async {
    var taps = 0;
    Widget button({required bool loading}) => _host(
      BrickButton(label: 'Save', loading: loading, onPressed: () => taps++),
    );
    await tester.pumpWidget(button(loading: true));
    await tester.tap(find.text('Save'), warnIfMissed: false);
    expect(taps, 0);
    await tester.pumpWidget(button(loading: false));
    await tester.tap(find.text('Save'));
    expect(taps, 1);
  });

  testWidgets('buttons are at least the minimum tap target', (tester) async {
    await tester.pumpWidget(
      _host(
        Center(
          child: BrickButton(label: 'A', onPressed: () {}),
        ),
      ),
    );
    final size = tester.getSize(find.byType(BrickButton));
    final target = BrickTokens.light.spacing.minTapTarget;
    expect(size.height, greaterThanOrEqualTo(target));
    expect(size.width, greaterThanOrEqualTo(target));
  });

  testWidgets('async view shows exactly one of its four states', (
    tester,
  ) async {
    Widget view(BrickLoadState<List<int>> state) => _host(
      BrickAsyncView<List<int>>(
        state: state,
        isEmpty: (value) => value.isEmpty,
        data: (_, value) => Text('items ${value.length}'),
        empty: (_) => const BrickEmptyState(title: 'Nothing yet'),
        error: (_, failure) => Text('failed $failure'),
      ),
    );
    await tester.pumpWidget(view(const BrickLoading()));
    expect(find.byKey(const ValueKey('brick-async-loading')), findsOneWidget);
    await tester.pumpWidget(view(const BrickLoaded([])));
    await tester.pumpAndSettle();
    expect(find.text('Nothing yet'), findsOneWidget);
    await tester.pumpWidget(view(const BrickLoaded([1, 2])));
    await tester.pumpAndSettle();
    expect(find.text('items 2'), findsOneWidget);
    expect(find.text('Nothing yet'), findsNothing);
    await tester.pumpWidget(view(const BrickLoadFailed('disk')));
    await tester.pumpAndSettle();
    expect(find.text('failed disk'), findsOneWidget);
    expect(find.text('items 2'), findsNothing);
  });

  testWidgets('an action sheet returns the chosen value', (tester) async {
    String? chosen;
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) => BrickButton(
            label: 'Open',
            onPressed: () async {
              chosen = await BrickActionSheet.show<String>(
                context: context,
                title: 'Add pages',
                actions: const [
                  BrickSheetAction(value: 'camera', label: 'Camera'),
                  BrickSheetAction(value: 'files', label: 'Files'),
                ],
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Add pages'), findsOneWidget);
    await tester.tap(find.text('Files'));
    await tester.pumpAndSettle();
    expect(chosen, 'files');
  });

  testWidgets('an empty state survives double text scale without overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: _host(
          BrickEmptyState(
            title: 'No documents on this device yet',
            message: 'Scan a page or import a file to get started.',
            icon: Icons.description_outlined,
            action: BrickButton(label: 'Scan a page', onPressed: () {}),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a list item reports taps and shows its subtitle', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        BrickListItem(
          title: 'Receipts',
          subtitle: '3 documents',
          onTap: () => taps++,
        ),
      ),
    );
    await tester.tap(find.text('Receipts'));
    expect(taps, 1);
    expect(find.text('3 documents'), findsOneWidget);
  });
}
