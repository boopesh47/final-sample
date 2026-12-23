import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/category_icon.dart';
import '../core/widgets/status_badge.dart';
import '../models/obstacle_report.dart';
import '../state/access_map_controller.dart';
import '../widgets/filter_bar.dart';
import '../widgets/report_card.dart';
import '../widgets/status_timeline.dart';

/// Secondary route: full barrier details, authority, timeline and public actions.
class ReportDetailScreen extends StatelessWidget {
  const ReportDetailScreen({
    super.key,
    required this.controller,
    required this.reportId,
  });

  final AccessMapController controller;
  final String reportId;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final report = controller.reportById(reportId);
        if (report == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Report detail')),
            body: const Center(child: Text('This report is no longer available.')),
          );
        }
        final authority = controller.authorityFor(report);
        final coordinates =
            '${report.latitude.toStringAsFixed(5)}, ${report.longitude.toStringAsFixed(5)}';

        return Scaffold(
          appBar: AppBar(
            title: Text('Report ${report.id}'),
            actions: [
              IconButton(
                tooltip: 'Copy coordinates',
                icon: const Icon(Icons.content_copy),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: coordinates));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Coordinates copied')),
                    );
                  }
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 210,
                  width: double.infinity,
                  child: _HeroPhoto(report: report),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusBadge(status: report.status),
                  CategoryTag(category: report.category),
                  _SeverityTag(severity: report.severity),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                report.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                report.description,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 10),
              Text(
                'Reported ${formatRelativeTime(report.createdAt)} - '
                'last update ${formatRelativeTime(report.updatedAt)} - '
                '${report.confirmations} "Still blocked" confirmations',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.location_on, color: AppTheme.seed),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Barrier location',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${report.ward} - ${report.address}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Semantics(
                        label: 'Coordinates $coordinates',
                        child: Text(
                          coordinates,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Coordinates identify the barrier only; AccessMap does not plan routes.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.account_balance, color: AppTheme.seed),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Responsible authority',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        authority.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(authority.department),
                      const SizedBox(height: 6),
                      Text(
                        'Target response: ${authority.slaDays} days - ${authority.contactEmail}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Dispatch is simulated locally; no live municipal API is connected.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Public status timeline',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 14),
                      StatusTimeline(events: report.timeline),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Community verification',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () async {
                        await controller.confirmStillBlocked(report.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Thanks - "Still blocked" recorded'),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.thumb_up_alt_outlined),
                      label: const Text('Still blocked'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: report.status == ReportStatus.fixed
                    ? null
                    : () async {
                        await controller.verifyFixed(report.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Report marked as community-verified fixed'),
                            ),
                          );
                        }
                      },
                icon: const Icon(Icons.verified_outlined),
                label: const Text('Verified fixed'),
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Simulated authority status updates',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'For testing public status tracking without a live backend.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final status in const [
                            ReportStatus.submitted,
                            ReportStatus.acknowledged,
                            ReportStatus.inProgress,
                            ReportStatus.fixed,
                          ])
                            OutlinedButton(
                              onPressed: status == report.status
                                  ? null
                                  : () => controller.updateStatus(report.id, status),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(status.icon, size: 16, color: status.color),
                                  const SizedBox(width: 6),
                                  Text(status.label),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SeverityTag extends StatelessWidget {
  const _SeverityTag({required this.severity});

  final ReportSeverity severity;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.priority_high, size: 14, color: severity.color),
        const SizedBox(width: 4),
        Text(
          '${severity.label} impact',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: severity.color,
          ),
        ),
      ],
    );
  }
}

class _HeroPhoto extends StatelessWidget {
  const _HeroPhoto({required this.report});

  final ObstacleReport report;

  @override
  Widget build(BuildContext context) {
    final data = report.photoDataBase64;
    if (data != null && data.isNotEmpty) {
      try {
        return Image.memory(
          base64Decode(data),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              BarrierIllustration(category: report.category, height: 210),
        );
      } catch (_) {
        return BarrierIllustration(category: report.category, height: 210);
      }
    }
    return BarrierIllustration(category: report.category, height: 210);
  }
}
