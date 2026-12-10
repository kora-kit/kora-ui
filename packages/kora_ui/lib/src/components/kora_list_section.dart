import 'package:kora_ui/src/components/kora_list_item.dart';
import 'package:kora_ui/src/tokens/kora_tokens.dart';
import 'package:material_ui/material_ui.dart';

class KoraListSectionScope extends InheritedWidget {
  const new({required this.separated, required super.child, super.key});

  final bool separated;

  static KoraListSectionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<KoraListSectionScope>();

  @override
  bool updateShouldNotify(KoraListSectionScope oldWidget) =>
      oldWidget.separated != separated;
}

class KoraListSection extends StatelessWidget {
  const new({
    required this.children,
    this.header,
    this.footer,
    this.margin,
    super.key,
  });

  final List<Widget> children;
  final String? header;
  final String? footer;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    final spacing = tokens.spacing;
    final header = this.header;
    final footer = this.footer;
    final edge = tokens.depth.cardEdge
        ? BorderSide(color: tokens.colors.separator, width: spacing.hairline)
        : BorderSide.none;
    return Padding(
      padding: margin ?? EdgeInsetsDirectional.symmetric(vertical: spacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (header != null) _SectionNote(text: header, header: true),
          if (children.isNotEmpty)
            DecoratedBox(
              decoration: ShapeDecoration(
                color: tokens.colors.surfaceRaised,
                shape: tokens.radius.shape(tokens.radius.group, side: edge),
              ),
              child: ClipRSuperellipse(
                borderRadius: tokens.radius.group,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < children.length; i++)
                      _SectionRow(
                        separated: i < children.length - 1,
                        child: children[i],
                      ),
                  ],
                ),
              ),
            ),
          if (footer != null) _SectionNote(text: footer, header: false),
        ],
      ),
    );
  }
}

class _SectionRow extends StatelessWidget {
  const new({required this.separated, required this.child});

  final bool separated;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scoped = KoraListSectionScope(separated: separated, child: child);
    if (!separated || child is KoraListItem) return scoped;
    final tokens = context.kora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        scoped,
        Padding(
          padding: EdgeInsetsDirectional.only(start: tokens.spacing.md),
          child: SizedBox(
            height: tokens.spacing.hairline,
            child: ColoredBox(color: tokens.colors.separator),
          ),
        ),
      ],
    );
  }
}

class _SectionNote extends StatelessWidget {
  const new({required this.text, required this.header});

  final String text;
  final bool header;

  @override
  Widget build(BuildContext context) {
    final tokens = context.kora;
    final spacing = tokens.spacing;
    final label = Text(
      text,
      style: tokens.typography.footnote.copyWith(color: tokens.colors.muted),
    );
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        spacing.md,
        spacing.sm,
        spacing.md,
        header ? spacing.sm - spacing.xxs : 0,
      ),
      child: header ? Semantics(header: true, child: label) : label,
    );
  }
}
