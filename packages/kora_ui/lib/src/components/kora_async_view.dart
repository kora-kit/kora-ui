import 'package:kora_ui/src/tokens/kora_tokens.dart';
import 'package:material_ui/material_ui.dart';

sealed class KoraLoadState<T> {
  const new();
}

final class KoraLoading<T> extends KoraLoadState<T> {
  const new();
}

final class KoraLoaded<T> extends KoraLoadState<T> {
  const new(this.value);

  final T value;
}

final class KoraLoadFailed<T> extends KoraLoadState<T> {
  const new(this.failure);

  final Object failure;
}

class KoraAsyncView<T> extends StatelessWidget {
  const new({
    required this.state,
    required this.data,
    required this.empty,
    required this.error,
    this.isEmpty,
    super.key,
  });

  final KoraLoadState<T> state;
  final Widget Function(BuildContext context, T value) data;
  final WidgetBuilder empty;
  final Widget Function(BuildContext context, Object failure) error;
  final bool Function(T value)? isEmpty;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    final motion = tokens.motion;
    final child = switch (state) {
      KoraLoading<T>() => const Center(
        key: ValueKey('kora-async-loading'),
        child: CircularProgressIndicator.adaptive(),
      ),
      KoraLoadFailed<T>(:final failure) => error(context, failure),
      KoraLoaded<T>(:final value) =>
        (isEmpty?.call(value) ?? false) ? empty(context) : data(context, value),
    };
    return AnimatedSwitcher(
      duration: motion.standard,
      reverseDuration: motion.fast,
      switchInCurve: motion.springCurve(motion.smooth),
      switchOutCurve: motion.exit,
      child: child,
    );
  }
}
