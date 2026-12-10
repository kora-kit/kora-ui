import 'package:kora_ui/src/components/kora_list_item.dart';
import 'package:kora_ui/src/components/kora_list_section.dart';
import 'package:kora_ui/src/tokens/kora_colors.dart';
import 'package:kora_ui/src/tokens/kora_tokens.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class KoraRadioOption<T> {
  const new({
    required this.value,
    required this.title,
    this.subtitle,
    this.icon,
    this.hue = KoraHue.accent,
  });

  final T value;
  final String title;
  final String? subtitle;
  final IconData? icon;
  final KoraHue hue;
}

class KoraRadioGroup<T> extends StatelessWidget {
  const new({
    required this.options,
    required this.value,
    required this.onChanged,
    this.header,
    this.footer,
    this.margin,
    super.key,
  });

  final List<KoraRadioOption<T>> options;
  final T? value;
  final ValueChanged<T>? onChanged;
  final String? header;
  final String? footer;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return KoraListSection(
      header: header,
      footer: footer,
      margin: margin,
      children: [
        for (final option in options)
          _RadioRow<T>(
            option: option,
            selected: option.value == value,
            onChanged: onChanged,
          ),
      ],
    );
  }
}

class _RadioRow<T> extends StatelessWidget {
  const new({
    required this.option,
    required this.selected,
    required this.onChanged,
  });

  final KoraRadioOption<T> option;
  final bool selected;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final enabled = onChanged != null;
    return MergeSemantics(
      child: Semantics(
        checked: selected,
        selected: selected,
        inMutuallyExclusiveGroup: true,
        enabled: enabled,
        child: KoraListItem(
          title: option.title,
          subtitle: option.subtitle,
          icon: option.icon,
          hue: option.hue,
          muted: !enabled,
          showChevron: false,
          onTap: enabled ? () => onChanged(option.value) : null,
          trailing: _Tick(visible: selected, enabled: enabled),
        ),
      ),
    );
  }
}

class _Tick extends StatelessWidget {
  const new({required this.visible, required this.enabled});

  final bool visible;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    final colors = tokens.colors;
    final motion = tokens.motion;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return ExcludeSemantics(
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: reduce ? Duration.zero : motion.fast,
        curve: motion.curve,
        child: AnimatedScale(
          scale: visible ? 1 : 0,
          duration: reduce ? Duration.zero : motion.slow,
          curve: visible ? motion.springCurve(motion.springy) : motion.exit,
          child: Icon(
            Icons.check_rounded,
            size: tokens.spacing.lg - tokens.spacing.xxs,
            color: enabled ? colors.primary : colors.tertiary,
          ),
        ),
      ),
    );
  }
}
