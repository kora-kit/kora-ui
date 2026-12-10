import 'package:kora_ui/kora_ui.dart';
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
    final spacing = context.kora.spacing;
    final gap = SizedBox(height: spacing.md);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        gap,
        const KoraSectionHeader(eyebrow: 'This week', title: 'Overview'),
        const KoraStatGroup(
          stats: [
            KoraStat(
              label: 'Scans',
              value: '128',
              trend: KoraTrend(direction: KoraTrendDirection.up, label: '12%'),
            ),
            KoraStat(
              label: 'Pages',
              value: '1,042',
              trend: KoraTrend(direction: KoraTrendDirection.flat, label: '0%'),
            ),
          ],
        ),
        gap,
        const KoraStorageMeter(
          label: 'Storage',
          valueLabel: '96 of 128 GB',
          segments: [
            KoraMeterSegment(
              fraction: 0.42,
              hue: KoraHue.cobalt,
              label: 'Photos',
            ),
            KoraMeterSegment(
              fraction: 0.2,
              hue: KoraHue.violet,
              label: 'Videos',
            ),
            KoraMeterSegment(
              fraction: 0.13,
              hue: KoraHue.amber,
              label: 'Documents',
            ),
          ],
        ),
        gap,
        GestureDetector(
          onTap: () => setState(() => _saved += 37),
          child: Row(
            children: [
              KoraRollingNumber(
                value: '$_saved',
                style: context.kora.typography.display,
              ),
              SizedBox(width: spacing.sm),
              Text('MB freed', style: context.kora.typography.callout),
            ],
          ),
        ),
        gap,
        const KoraSteps(
          labels: ['Capture', 'Crop', 'Enhance', 'Save'],
          current: 2,
        ),
        gap,
        const Row(
          children: [
            KoraAvatarGroup(
              overflowText: '+3',
              avatars: [
                KoraAvatar(initials: 'AK', hue: KoraHue.cobalt),
                KoraAvatar(initials: 'MR', hue: KoraHue.violet),
                KoraAvatar(initials: 'JS', hue: KoraHue.lagoon),
              ],
            ),
            Spacer(),
            KoraIndicator(
              count: '3',
              semanticLabel: '3 new',
              child: KoraAvatar(
                initials: 'PS',
                hue: KoraHue.ember,
                size: KoraAvatarSize.large,
                status: KoraPresence.online,
                statusLabel: 'Online',
              ),
            ),
          ],
        ),
        gap,
        KoraListSection(
          header: 'History',
          children: [
            Padding(
              padding: EdgeInsets.all(spacing.md),
              child: const KoraTimeline(
                entries: [
                  KoraTimelineEntry(
                    title: 'Scanned',
                    time: '09:12',
                    state: KoraStepState.done,
                  ),
                  KoraTimelineEntry(
                    title: 'Text recognised',
                    time: '09:13',
                    body: '4 pages, English',
                    state: KoraStepState.current,
                  ),
                  KoraTimelineEntry(title: 'Backed up'),
                ],
              ),
            ),
          ],
        ),
        gap,
        const KoraEmptyState(
          framed: true,
          title: 'Drop files here',
          message: 'PDFs and photos are kept on this phone.',
          icon: Icons.upload_file_outlined,
        ),
      ],
    );
  }
}
