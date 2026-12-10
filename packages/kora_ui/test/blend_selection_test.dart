import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kora_ui/src/components/kora_checkbox.dart';
import 'package:kora_ui/src/components/kora_radio_group.dart';
import 'package:kora_ui/src/components/kora_rating.dart';
import 'package:kora_ui/src/components/kora_swap.dart';
import 'package:kora_ui/src/theme/kora_theme.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(
  Widget child, {
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
  bool dark = false,
  bool reduceMotion = false,
}) => MaterialApp(
  theme: dark ? KoraTheme.dark() : KoraTheme.light(),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      textScaler: TextScaler.linear(textScale),
      disableAnimations: reduceMotion,
    ),
    child: Directionality(textDirection: direction, child: child!),
  ),
  home: Material(
    child: SingleChildScrollView(
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  ),
);

class _Stateful<T> extends StatefulWidget {
  const new({required this.initial, required this.builder});

  final T initial;
  final Widget Function(T value, ValueChanged<T> set) builder;

  @override
  State<_Stateful<T>> createState() => _StatefulState<T>();
}

class _StatefulState<T> extends State<_Stateful<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(_value, (next) => setState(() => _value = next));
}

const List<KoraRadioOption<String>> _fruit = [
  KoraRadioOption(value: 'a', title: 'Apple'),
  KoraRadioOption(value: 'b', title: 'Banana', subtitle: 'Yellow'),
  KoraRadioOption(value: 'c', title: 'Cherry', icon: Icons.circle),
];

void main() {
  group('checkbox', () {
    testWidgets('tapping toggles and the tap target is at least 48', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          _Stateful<bool>(
            initial: false,
            builder: (value, set) => Center(
              child: KoraCheckbox(
                value: value,
                onChanged: set,
                semanticLabel: 'Agree',
              ),
            ),
          ),
        ),
      );
      final size = tester.getSize(find.byType(KoraCheckbox));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Agree')),
        isSemantics(
          label: 'Agree',
          hasCheckedState: true,
          isChecked: false,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      await tester.tap(find.byType(KoraCheckbox));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Agree')),
        isSemantics(
          label: 'Agree',
          hasCheckedState: true,
          isChecked: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('without a handler it is disabled and ignores taps', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const Center(
            child: KoraCheckbox(
              value: true,
              onChanged: null,
              semanticLabel: 'Locked',
            ),
          ),
        ),
      );
      final node = tester.getSemantics(find.bySemanticsLabel('Locked'));
      expect(
        node,
        isSemantics(
          hasEnabledState: true,
          isEnabled: false,
          hasCheckedState: true,
          isChecked: true,
        ),
      );
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
      handle.dispose();
    });

    for (final placement in KoraCheckPlacement.values) {
      testWidgets('a ${placement.name} item toggles from anywhere on the row', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            _Stateful<bool>(
              initial: false,
              builder: (value, set) => KoraCheckItem(
                title: 'Backups',
                subtitle: 'Nightly',
                icon: Icons.cloud,
                placement: placement,
                value: value,
                onChanged: set,
              ),
            ),
          ),
        );
        await tester.tap(find.text('Backups'));
        await tester.pumpAndSettle();
        final node = tester.getSemantics(find.text('Backups'));
        expect(node.getSemanticsData().label, contains('Backups'));
        expect(node.getSemanticsData().label, contains('Nightly'));
        expect(node, isSemantics(isChecked: true));
        await tester.tap(find.text('Nightly'));
        await tester.pumpAndSettle();
        expect(
          tester.getSemantics(find.text('Backups')),
          isSemantics(isChecked: false),
        );
        handle.dispose();
      });
    }
  });

  group('radio group', () {
    testWidgets('selecting a row moves the single selection', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          _Stateful<String>(
            initial: 'a',
            builder: (value, set) => KoraRadioGroup<String>(
              header: 'Fruit',
              options: _fruit,
              value: value,
              onChanged: set,
            ),
          ),
        ),
      );
      SemanticsNode node(String title) => tester.getSemantics(find.text(title));
      expect(node('Apple'), isSemantics(isChecked: true));
      expect(node('Banana'), isSemantics(isChecked: false));
      expect(node('Banana'), isSemantics(isInMutuallyExclusiveGroup: true));
      await tester.tap(find.text('Banana'));
      await tester.pumpAndSettle();
      expect(node('Apple'), isSemantics(isChecked: false));
      expect(node('Banana'), isSemantics(isChecked: true));
      expect(node('Banana'), isSemantics(isSelected: true));
      handle.dispose();
    });

    testWidgets('without a handler rows are disabled and offer no tap', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const KoraRadioGroup<String>(
            options: _fruit,
            value: 'a',
            onChanged: null,
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Cherry')),
        isSemantics(
          hasEnabledState: true,
          isEnabled: false,
          isChecked: false,
          hasTapAction: false,
        ),
      );
      handle.dispose();
    });
  });

  group('rating', () {
    testWidgets('tapping a star sets the value, mirrored in RTL', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        int? picked;
        await tester.pumpWidget(
          _host(
            Center(
              child: KoraRating(
                value: 0,
                semanticLabel: 'Score',
                onChanged: (v) => picked = v,
              ),
            ),
            direction: direction,
          ),
        );
        final rect = tester.getRect(find.byType(KoraRating));
        final left = Offset(rect.left + 4, rect.center.dy);
        await tester.tapAt(left);
        expect(picked, direction == TextDirection.ltr ? 1 : 5);
      }
    });

    testWidgets('dragging across the stars sets the value', (tester) async {
      await tester.pumpWidget(
        _host(
          _Stateful<int>(
            initial: 1,
            builder: (value, set) => Center(
              child: KoraRating(
                value: value,
                semanticLabel: 'Score',
                onChanged: set,
                semanticValue: (v) => '$v of 5',
              ),
            ),
          ),
        ),
      );
      final rect = tester.getRect(find.byType(KoraRating));
      await tester.dragFrom(
        Offset(rect.left + 4, rect.center.dy),
        Offset(rect.width * 0.7, 0),
      );
      await tester.pumpAndSettle();
      final handle = tester.ensureSemantics();
      await tester.pump();
      final node = tester.getSemantics(find.byType(KoraRating));
      expect(node.value, '4 of 5');
      handle.dispose();
    });

    testWidgets('is an adjustable slider with increase and decrease', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          _Stateful<int>(
            initial: 3,
            builder: (value, set) => Center(
              child: KoraRating(
                value: value,
                semanticLabel: 'Score',
                onChanged: set,
                semanticValue: (v) => '$v stars',
              ),
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Score')),
        isSemantics(
          label: 'Score',
          value: '3 stars',
          increasedValue: '4 stars',
          decreasedValue: '2 stars',
          isSlider: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      final slider = tester.getSemantics(find.bySemanticsLabel('Score'));
      slider.owner!.performAction(slider.id, SemanticsAction.increase);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Score')).value,
        '4 stars',
      );
      handle.dispose();
    });

    testWidgets('read only ignores taps and offers no adjust actions', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var calls = 0;
      await tester.pumpWidget(
        _host(
          Center(
            child: KoraRating(
              value: 2,
              readOnly: true,
              size: KoraRatingSize.small,
              semanticLabel: 'Score',
              onChanged: (_) => calls++,
            ),
          ),
        ),
      );
      await tester.tap(find.byType(KoraRating), warnIfMissed: false);
      expect(calls, 0);
      final data = tester
          .getSemantics(find.bySemanticsLabel('Score'))
          .getSemanticsData();
      expect(data.hasAction(SemanticsAction.increase), isFalse);
      expect(data.hasAction(SemanticsAction.decrease), isFalse);
      handle.dispose();
    });
  });

  group('swap', () {
    testWidgets('tapping swaps the icon and the toggled state', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          _Stateful<bool>(
            initial: false,
            builder: (value, set) => Center(
              child: KoraSwap(
                value: value,
                onIcon: Icons.pause,
                offIcon: Icons.play_arrow,
                onChanged: set,
                semanticLabel: 'Playback',
              ),
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.play_arrow), findsOneWidget);
      final size = tester.getSize(find.byType(KoraSwap));
      expect(size.shortestSide, greaterThanOrEqualTo(48));
      await tester.tap(find.byType(KoraSwap));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.pause), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow), findsNothing);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Playback')),
        isSemantics(
          label: 'Playback',
          hasToggledState: true,
          isToggled: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('with animations disabled the swap is immediate', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _Stateful<bool>(
            initial: false,
            builder: (value, set) => KoraSwap(
              value: value,
              onIcon: Icons.dark_mode,
              offIcon: Icons.light_mode,
              onChanged: set,
              semanticLabel: 'Theme',
            ),
          ),
          reduceMotion: true,
        ),
      );
      await tester.tap(find.byType(KoraSwap));
      await tester.pump();
      await tester.pump();
      expect(find.byIcon(Icons.light_mode), findsNothing);
      expect(find.byIcon(Icons.dark_mode), findsOneWidget);
    });
  });

  testWidgets('all four render at text scale 2, RTL, light and dark', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final dark in [false, true]) {
      await tester.pumpWidget(
        _host(
          Column(
            children: [
              KoraCheckItem(
                title: 'A long setting title that has to wrap',
                subtitle: 'And a subtitle that also wraps over lines',
                icon: Icons.cloud,
                placement: KoraCheckPlacement.leading,
                value: true,
                onChanged: (_) {},
              ),
              KoraCheckItem(
                title: 'A trailing check row with long words',
                value: false,
                onChanged: (_) {},
              ),
              KoraRadioGroup<String>(
                header: 'Choose one fruit please',
                options: _fruit,
                value: 'b',
                onChanged: (_) {},
              ),
              KoraRating(value: 3, semanticLabel: 'Score', onChanged: (_) {}),
              KoraSwap(
                value: true,
                onIcon: Icons.dark_mode,
                offIcon: Icons.light_mode,
                onChanged: (_) {},
                semanticLabel: 'Theme',
              ),
            ],
          ),
          textScale: 2,
          direction: TextDirection.rtl,
          dark: dark,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'dark: $dark');
    }
  });
}
