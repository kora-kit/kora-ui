import 'package:brick_ui/src/components/brick_avatar.dart';
import 'package:brick_ui/src/components/brick_indicator.dart';
import 'package:brick_ui/src/components/brick_rolling_number.dart';
import 'package:brick_ui/src/components/brick_stat.dart';
import 'package:brick_ui/src/components/brick_steps.dart';
import 'package:brick_ui/src/theme/brick_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(
  Widget child, {
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
  bool dark = false,
  bool reduceMotion = false,
}) => MaterialApp(
  theme: dark ? BrickTheme.dark() : BrickTheme.light(),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      textScaler: TextScaler.linear(textScale),
      disableAnimations: reduceMotion,
    ),
    child: Directionality(textDirection: direction, child: child!),
  ),
  home: Material(
    child: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    ),
  ),
);

const _stats = [
  BrickStat(
    label: 'Freed',
    value: '12.4 GB',
    caption: 'this week',
    trend: BrickTrend(direction: BrickTrendDirection.up, label: '8%'),
  ),
  BrickStat(label: 'Files', value: '1,204'),
  BrickStat(
    label: 'Duplicates',
    value: '86',
    trend: BrickTrend(direction: BrickTrendDirection.flat, label: 'Same'),
  ),
];

const _timeline = BrickTimeline(
  entries: [
    BrickTimelineEntry(
      title: 'Scanned',
      state: BrickStepState.done,
      time: '09:12',
      stateLabel: 'Done',
    ),
    BrickTimelineEntry(
      title: 'Reviewing',
      state: BrickStepState.current,
      body: 'Pick what to keep from each similar set.',
      stateLabel: 'In progress',
    ),
    BrickTimelineEntry(title: 'Cleaned', stateLabel: 'Not started'),
  ],
);

void main() {
  testWidgets('initials keep their type size instead of filling the avatar', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const BrickAvatar(initials: 'I', size: BrickAvatarSize.large)),
    );
    final avatar = tester.getSize(find.byType(BrickAvatar));
    final letters = tester.getRect(find.text('I'));
    expect(letters.height, lessThan(avatar.height / 2));
  });

  group('avatar', () {
    testWidgets('announces name and presence and shows initials', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const BrickAvatar(
            initials: 'AL',
            semanticLabel: 'Ada Lovelace',
            status: BrickPresence.away,
            statusLabel: 'Away',
          ),
        ),
      );
      expect(find.text('AL'), findsOneWidget);
      expect(find.bySemanticsLabel('Ada Lovelace, Away'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a group past its maximum shows the overflow count', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          BrickAvatarGroup(
            max: 3,
            overflowFormatter: (hidden) => '+$hidden',
            avatars: const [
              BrickAvatar(initials: 'A'),
              BrickAvatar(initials: 'B'),
              BrickAvatar(initials: 'C'),
              BrickAvatar(initials: 'D'),
              BrickAvatar(initials: 'E'),
            ],
          ),
        ),
      );
      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
      expect(find.text('C'), findsNothing);
      expect(find.text('+3'), findsOneWidget);
    });

    testWidgets('a group overlaps from the start edge in right to left', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const BrickAvatarGroup(
            overflowText: '+0',
            avatars: [
              BrickAvatar(initials: 'A'),
              BrickAvatar(initials: 'B'),
            ],
          ),
          direction: TextDirection.rtl,
        ),
      );
      final first = tester.getCenter(find.text('A'));
      final second = tester.getCenter(find.text('B'));
      expect(first.dx, greaterThan(second.dx));
    });
  });

  group('indicator', () {
    testWidgets('shows a count at the top end and hides when null', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      const anchor = SizedBox.square(dimension: 48, key: Key('anchor'));
      await tester.pumpWidget(
        _host(
          const Align(
            child: BrickIndicator(
              count: '3',
              semanticLabel: '3 unread',
              child: anchor,
            ),
          ),
          direction: TextDirection.rtl,
        ),
      );
      final badge = tester.getCenter(find.text('3'));
      final box = tester.getRect(find.byKey(const Key('anchor')));
      expect(badge.dx, lessThan(box.center.dx));
      expect(badge.dy, lessThan(box.center.dy));
      expect(find.bySemanticsLabel('3 unread'), findsOneWidget);

      await tester.pumpWidget(
        _host(const Align(child: BrickIndicator(child: anchor))),
      );
      expect(find.text('3'), findsNothing);
      expect(find.bySemanticsLabel('3 unread'), findsNothing);
      handle.dispose();
    });
  });

  group('stat', () {
    testWidgets('reads label, value, caption and trend as one node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_stats.first));
      expect(find.byIcon(Icons.arrow_upward_rounded), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(BrickStat)),
        isSemantics(label: 'Freed', value: '12.4 GB, this week, 8%'),
      );
      handle.dispose();
    });

    testWidgets('a group sits side by side, then stacks at text scale 2', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const BrickStatGroup(stats: _stats)));
      final freed = tester.getTopLeft(find.text('FREED'));
      final files = tester.getTopLeft(find.text('FILES'));
      expect(files.dy, freed.dy);

      await tester.pumpWidget(
        _host(
          const BrickStatGroup(stats: _stats),
          textScale: 2,
          direction: TextDirection.rtl,
          dark: true,
        ),
      );
      expect(tester.takeException(), isNull);
      final stackedFreed = tester.getTopLeft(find.text('FREED'));
      final stackedFiles = tester.getTopLeft(find.text('FILES'));
      expect(stackedFiles.dy, greaterThan(stackedFreed.dy));
    });
  });

  group('steps', () {
    testWidgets('done steps show a check and each step reads its state', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          BrickSteps(
            labels: const ['Pick', 'Review', 'Clean'],
            current: 1,
            stepSemantics: (index, state) => '${index + 1} ${state.name}',
          ),
        ),
      );
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      expect(find.text('1'), findsNothing);
      expect(find.text('2'), findsOneWidget);
      expect(find.bySemanticsLabel('2 current'), findsOneWidget);
      expect(find.bySemanticsLabel('3 upcoming'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('many steps fit at text scale 2 right to left', (tester) async {
      await tester.pumpWidget(
        _host(
          const Column(
            children: [
              BrickSteps(
                labels: ['Choose', 'Compare', 'Review', 'Confirm', 'Finish'],
                current: 2,
              ),
              _timeline,
            ],
          ),
          textScale: 2,
          direction: TextDirection.rtl,
          dark: true,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Finish'), findsOneWidget);
      expect(find.text('Cleaned'), findsOneWidget);
    });

    testWidgets('a timeline entry reads its title, state and time', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_timeline));
      expect(
        tester.getSemantics(find.text('Scanned')),
        isSemantics(label: 'Scanned', value: 'Done, 09:12'),
      );
      handle.dispose();
    });
  });

  group('rolling number', () {
    testWidgets('ends on the new value and announces it', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(const BrickRollingNumber(value: '129')));
      await tester.pumpWidget(_host(const BrickRollingNumber(value: '1,350')));
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.text('9'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('9'), findsNothing);
      expect(find.text('2'), findsNothing);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text(','), findsOneWidget);
      expect(find.bySemanticsLabel('1,350'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('swaps at once when animations are off', (tester) async {
      await tester.pumpWidget(
        _host(const BrickRollingNumber(value: '4'), reduceMotion: true),
      );
      await tester.pumpWidget(
        _host(const BrickRollingNumber(value: '7'), reduceMotion: true),
      );
      expect(find.text('4'), findsNothing);
      expect(find.text('7'), findsOneWidget);
    });
  });
}
