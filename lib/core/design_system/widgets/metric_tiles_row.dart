import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_radius.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:flutter/material.dart';

/// Background of a [MetricTile].
enum MetricTint { blue, pink, olive }

/// One small figure with a label ("Shift starts 10:00", "Tasks today 3").
final class MetricTileData {
  const MetricTileData({
    required this.icon,
    required this.value,
    required this.label,
    this.tint = MetricTint.blue,
    this.onTap,
    this.ltrValue = true,
  });

  final IconData icon;
  final String value;
  final String label;
  final MetricTint tint;
  final VoidCallback? onTap;

  /// Times and numbers read left-to-right in Arabic too.
  final bool ltrValue;
}

class MetricTile extends StatelessWidget {
  const MetricTile({super.key, required this.data});

  final MetricTileData data;

  @override
  Widget build(BuildContext context) {
    final color = switch (data.tint) {
      MetricTint.blue => AppColors.tileBlue,
      MetricTint.pink => AppColors.tilePink,
      MetricTint.olive => AppColors.tileOlive,
    };
    return Semantics(
      button: data.onTap != null,
      label: '${data.label} ${data.value}',
      excludeSemantics: true,
      child: Material(
        color: color,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: data.onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xxs,
              children: [
                Icon(data.icon, size: AppSpacing.link, color: AppColors.navy),
                Text(
                  data.value,
                  textDirection: data.ltrValue ? TextDirection.ltr : null,
                  maxLines: 1,
                  style: context.texts.titleLarge,
                ),
                Text(
                  data.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Up to three [MetricTile]s sharing one row, equal width.
class MetricTilesRow extends StatelessWidget {
  const MetricTilesRow({super.key, required this.items})
    : assert(items.length > 0 && items.length <= 3);

  final List<MetricTileData> items;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          for (final item in items) Expanded(child: MetricTile(data: item)),
        ],
      ),
    );
  }
}
