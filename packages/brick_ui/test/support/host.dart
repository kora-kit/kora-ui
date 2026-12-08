import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

Widget host(
  Widget child, {
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
  bool dark = false,
}) => MaterialApp(
  theme: dark ? BrickTheme.dark() : BrickTheme.light(),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(textScale)),
    child: Directionality(textDirection: direction, child: child!),
  ),
  home: BrickScaffold(title: 'Host', body: child),
);
