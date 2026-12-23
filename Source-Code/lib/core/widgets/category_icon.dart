import 'package:flutter/material.dart';

import '../../models/obstacle_report.dart';

/// Consistent category icon tile used in lists, forms and detail views.
class CategoryIcon extends StatelessWidget {
  const CategoryIcon({
    super.key,
    required this.category,
    this.size = 40,
    this.iconSize = 20,
  });

  final ObstacleCategory category;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: category.label,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: category.color.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: category.color.withValues(alpha: 0.35)),
        ),
        child: Icon(category.icon, size: iconSize, color: category.color),
      ),
    );
  }
}

/// Accessible illustration shown when a report has no attached photograph.
class BarrierIllustration extends StatelessWidget {
  const BarrierIllustration({
    super.key,
    required this.category,
    this.height = 160,
    this.showCaption = true,
  });

  final ObstacleCategory category;
  final double height;
  final bool showCaption;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: '${category.label} placeholder illustration; no photograph attached',
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              category.color.withValues(alpha: 0.16),
              scheme.surfaceContainerHighest,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(category.icon, size: height * 0.32, color: category.color),
              if (showCaption) ...[
                const SizedBox(height: 8),
                Text(
                  category.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Sample entry - no photo attached',
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
