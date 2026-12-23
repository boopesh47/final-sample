import 'package:flutter/material.dart';

import '../models/obstacle_report.dart';
import '../state/access_map_controller.dart';

/// Search field plus category and status filter chips for the public feed.
class FilterBar extends StatelessWidget {
  const FilterBar({super.key, required this.controller});

  final AccessMapController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final hasFilters = controller.searchQuery.isNotEmpty ||
            controller.categoryFilter != null ||
            controller.statusFilter != null;
        final statuses = <ReportStatus>[
          ...ReportStatus.values.where((s) => s != ReportStatus.queuedOffline),
          if (controller.queuedReports.isNotEmpty) ReportStatus.queuedOffline,
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              label: 'Search reports by title, ward, address or ID',
              child: TextField(
                onChanged: controller.setSearchQuery,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search barriers, wards or report ID',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: controller.searchQuery.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () => controller.setSearchQuery(''),
                          icon: const Icon(Icons.close),
                        ),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Barrier category',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  label: const Text('All categories'),
                  selected: controller.categoryFilter == null,
                  onSelected: (_) => controller.setCategoryFilter(null),
                ),
                ...ObstacleCategory.values.map((category) {
                  return FilterChip(
                    avatar: Icon(category.icon, size: 16, color: category.color),
                    label: Text(category.shortLabel),
                    selected: controller.categoryFilter == category,
                    onSelected: (selected) => controller.setCategoryFilter(
                      selected ? category : null,
                    ),
                  );
                }),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Public status',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: const Text('Any status'),
                      selected: controller.statusFilter == null,
                      onSelected: (_) => controller.setStatusFilter(null),
                    ),
                  ),
                  ...statuses.map((status) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        avatar: Icon(status.icon, size: 16, color: status.color),
                        label: Text(status.label),
                        selected: controller.statusFilter == status,
                        onSelected: (selected) => controller.setStatusFilter(
                          selected ? status : null,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            if (hasFilters)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: controller.clearFilters,
                  icon: const Icon(Icons.filter_alt_off_outlined, size: 16),
                  label: const Text('Clear filters'),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Small helper used by cards to show a category chip with icon + label.
class CategoryTag extends StatelessWidget {
  const CategoryTag({super.key, required this.category, this.compact = false});

  final ObstacleCategory category;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(category.icon, size: compact ? 12 : 14, color: category.color),
        const SizedBox(width: 4),
        Text(
          category.shortLabel,
          style: TextStyle(
            fontSize: compact ? 11 : 12,
            fontWeight: FontWeight.w700,
            color: category.color,
          ),
        ),
      ],
    );
  }
}
