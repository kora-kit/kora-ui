import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

sealed class BrickLoadState<T> {
  const new();
}

final class BrickLoading<T> extends BrickLoadState<T> {
  const new();
}

final class BrickLoaded<T> extends BrickLoadState<T> {
  const new(this.value);

  final T value;
}

final class BrickLoadFailed<T> extends BrickLoadState<T> {
  const new(this.failure);

  final Object failure;
}

class BrickAsyncView<T> extends StatelessWidget {
  const new({
    required this.state,
    required this.data,
    required this.empty,
    required this.error,
    this.isEmpty,
    super.key,
  });

  final BrickLoadState<T> state;
  final Widget Function(BuildContext context, T value) data;
  final WidgetBuilder empty;
  final Widget Function(BuildContext context, Object failure) error;
  final bool Function(T value)? isEmpty;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final child = switch (state) {
      BrickLoading<T>() => Center(
        key: const ValueKey('brick-async-loading'),
        child: CircularProgressIndicator(
          color: tokens.colors.primary,
          strokeWidth: tokens.spacing.xs,
          strokeCap: StrokeCap.round,
        ),
      ),
      BrickLoadFailed<T>(:final failure) => error(context, failure),
      BrickLoaded<T>(:final value) =>
        (isEmpty?.call(value) ?? false) ? empty(context) : data(context, value),
    };
    return AnimatedSwitcher(
      duration: tokens.motion.standard,
      switchInCurve: tokens.motion.emphasized,
      child: child,
    );
  }
}
