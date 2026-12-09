import 'package:brick_ui/src/tokens/brick_colors.dart';
import 'package:brick_ui/src/tokens/brick_tokens.dart';
import 'package:material_ui/material_ui.dart';

part 'brick_storage_meter_segments.dart';

@immutable
class BrickMeterSegment {
  const new({required this.fraction, required this.hue, this.label});

  final double fraction;
  final BrickHue hue;
  final String? label;
}

class BrickStorageMeter extends StatelessWidget {
  const new({
    required this.label,
    required this.valueLabel,
    this.fraction,
    this.detail,
    this.segments,
    super.key,
  });

  final String label;
  final String valueLabel;
  final double? fraction;
  final String? detail;
  final List<BrickMeterSegment>? segments;

  double? get _shown {
    final fraction = this.fraction;
    if (fraction == null || !fraction.isFinite) return null;
    return fraction.clamp(0, 1).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final colors = tokens.colors;
    final shown = _shown;
    final detail = this.detail;
    final segments = this.segments ?? const <BrickMeterSegment>[];
    final named = [for (final segment in segments) ?segment.label];
    return Semantics(
      container: true,
      label: label,
      value: [valueLabel, ...named].join(', '),
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: tokens.spacing.sm,
            children: [
              Text(
                label,
                style: tokens.typography.subheadline.copyWith(
                  color: colors.muted,
                ),
              ),
              Text(
                valueLabel,
                style: tokens.typography.heading.copyWith(
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
          if (segments.isNotEmpty) ...[
            SizedBox(height: tokens.spacing.sm),
            _SegmentBar(segments: segments),
            if (named.isNotEmpty) ...[
              SizedBox(height: tokens.spacing.sm),
              _Legend(segments: segments),
            ],
          ] else if (shown != null) ...[
            SizedBox(height: tokens.spacing.sm),
            ClipRSuperellipse(
              borderRadius: tokens.radius.pill,
              child: LinearProgressIndicator(
                value: shown,
                minHeight: tokens.spacing.sm,
                color: colors.primary,
                backgroundColor: colors.fillStrong,
                borderRadius: tokens.radius.pill,
              ),
            ),
          ],
          if (detail != null) ...[
            SizedBox(height: tokens.spacing.xs),
            Text(
              detail,
              style: tokens.typography.footnote.copyWith(color: colors.muted),
            ),
          ],
        ],
      ),
    );
  }
}
