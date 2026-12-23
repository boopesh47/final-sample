import 'package:flutter/material.dart';

import '../core/widgets/status_badge.dart';
import '../models/obstacle_report.dart';
import 'report_card.dart';

/// Accessible vertical timeline of public status events for one report.
class StatusTimeline extends StatelessWidget {
  const StatusTimeline({super.key, required this.events});

  final List<StatusEvent> events;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return Text(
        'No status updates yet.',
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }

    final sorted = [...events]..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < sorted.length; i++) ...[
          _TimelineEntry(
            event: sorted[i],
            isLast: i == sorted.length - 1,
          ),
        ],
      ],
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({required this.event, required this.isLast});

  final StatusEvent event;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: '${event.status.label}: ${event.note}, '
          '${formatRelativeTime(event.timestamp)}, by ${event.updatedBy}',
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: event.status.color.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: event.status.color),
                  ),
                  child: Icon(event.status.icon, size: 17, color: event.status.color),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: scheme.outlineVariant,
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusBadge(status: event.status, compact: true),
                    const SizedBox(height: 6),
                    Text(
                      event.note,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${formatRelativeTime(event.timestamp)} - ${event.updatedBy}',
                      style: TextStyle(
                        fontSize: 11,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
