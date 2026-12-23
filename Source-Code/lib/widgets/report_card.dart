import 'dart:convert';

import 'package:flutter/material.dart';

import '../core/widgets/category_icon.dart';
import '../core/widgets/status_badge.dart';
import '../models/obstacle_report.dart';
import 'filter_bar.dart';

/// Human-friendly relative time label (e.g. "3d ago").
String formatRelativeTime(DateTime time, [DateTime? now]) {
  final diff = (now ?? DateTime.now()).difference(time);
  final minutes = diff.inMinutes;
  if (minutes < 1) return 'Just now';
  if (minutes < 60) return '${minutes}m ago';
  final hours = diff.inHours;
  if (hours < 24) return '${hours}h ago';
  final days = diff.inDays;
  if (days < 30) return '${days}d ago';
  return '${(days / 30).round()}mo ago';
}

/// Accessible public feed card showing photo/illustration, status and authority.
class ReportCard extends StatelessWidget {
  const ReportCard({
    super.key,
    required this.report,
    this.authorityName = '',
    this.onTap,
  });

  final ObstacleReport report;
  final String authorityName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final thumbnail = _PhotoThumbnail(report: report);
    return Semantics(
      button: onTap != null,
      label: '${report.title}, ${report.category.label}, '
          '${report.status.label}, ${report.ward}. '
          '${report.confirmations} still-blocked confirmations.',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          minimumSize: const Size.fromHeight(48),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(width: 76, height: 92, child: thumbnail),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.id,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: scheme.primary,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        report.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          CategoryTag(category: report.category, compact: true),
                          Text(
                            report.severity.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: report.severity.color,
                            ),
                          ),
                          Text(
                            formatRelativeTime(report.createdAt),
                            style: TextStyle(
                              fontSize: 11,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${report.ward} - ${report.address}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          StatusBadge(status: report.status, compact: true),
                          const Spacer(),
                          if (report.confirmations > 0)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.thumb_up_alt_outlined,
                                    size: 13, color: scheme.onSurfaceVariant),
                                const SizedBox(width: 3),
                                Text(
                                  '${report.confirmations}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                      if (authorityName.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          'To: $authorityName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhotoThumbnail extends StatelessWidget {
  const _PhotoThumbnail({required this.report});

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
              BarrierIllustration(category: report.category, showCaption: false),
        );
      } catch (_) {
        return BarrierIllustration(category: report.category, showCaption: false);
      }
    }
    return BarrierIllustration(category: report.category, showCaption: false);
  }
}
