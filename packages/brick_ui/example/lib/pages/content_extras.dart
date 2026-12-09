import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class ContentExtras extends StatefulWidget {
  const new({super.key});

  @override
  State<ContentExtras> createState() => _ContentExtrasState();
}

class _ContentExtrasState extends State<ContentExtras> {
  int _saved = 1284;

  @override
  Widget build(BuildContext context) {
    final spacing = context.brick.spacing;
    final gap = SizedBox(height: spacing.md);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        gap,
        const BrickSectionHeader(eyebrow: 'This week', title: 'Overview'),
        const BrickStatGroup(
          stats: [
            BrickStat(
              label: 'Scans',
              value: '128',
              trend: BrickTrend(
                direction: BrickTrendDirection.up,
                label: '12%',
              ),
            ),
            BrickStat(
              label: 'Pages',
              value: '1,042',
              trend: BrickTrend(
                direction: BrickTrendDirection.flat,
                label: '0%',
              ),
            ),
          ],
        ),
        gap,
        const BrickStorageMeter(
          label: 'Storage',
          valueLabel: '96 of 128 GB',
          segments: [
            BrickMeterSegment(
              fraction: 0.42,
              hue: BrickHue.cobalt,
              label: 'Photos',
            ),
            BrickMeterSegment(
              fraction: 0.2,
              hue: BrickHue.violet,
              label: 'Videos',
            ),
            BrickMeterSegment(
              fraction: 0.13,
              hue: BrickHue.amber,
              label: 'Documents',
            ),
          ],
        ),
        gap,
        GestureDetector(
          onTap: () => setState(() => _saved += 37),
          child: Row(
            children: [
              BrickRollingNumber(
                value: '$_saved',
                style: context.brick.typography.display,
              ),
              SizedBox(width: spacing.sm),
              Text('MB freed', style: context.brick.typography.callout),
            ],
          ),
        ),
        gap,
        const BrickSteps(
          labels: ['Capture', 'Crop', 'Enhance', 'Save'],
          current: 2,
        ),
        gap,
        const Row(
          children: [
            BrickAvatarGroup(
              overflowText: '+3',
              avatars: [
                BrickAvatar(initials: 'AK', hue: BrickHue.cobalt),
                BrickAvatar(initials: 'MR', hue: BrickHue.violet),
                BrickAvatar(initials: 'JS', hue: BrickHue.lagoon),
              ],
            ),
            Spacer(),
            BrickIndicator(
              count: '3',
              semanticLabel: '3 new',
              child: BrickAvatar(
                initials: 'PS',
                hue: BrickHue.ember,
                size: BrickAvatarSize.large,
                status: BrickPresence.online,
                statusLabel: 'Online',
              ),
            ),
          ],
        ),
        gap,
        BrickListSection(
          header: 'History',
          children: [
            Padding(
              padding: EdgeInsets.all(spacing.md),
              child: const BrickTimeline(
                entries: [
                  BrickTimelineEntry(
                    title: 'Scanned',
                    time: '09:12',
                    state: BrickStepState.done,
                  ),
                  BrickTimelineEntry(
                    title: 'Text recognised',
                    time: '09:13',
                    body: '4 pages, English',
                    state: BrickStepState.current,
                  ),
                  BrickTimelineEntry(title: 'Backed up'),
                ],
              ),
            ),
          ],
        ),
        gap,
        const BrickEmptyState(
          framed: true,
          title: 'Drop files here',
          message: 'PDFs and photos are kept on this phone.',
          icon: Icons.upload_file_outlined,
        ),
      ],
    );
  }
}
