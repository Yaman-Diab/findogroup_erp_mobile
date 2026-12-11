import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_radius.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/glass_card.dart';
import 'package:flutter/material.dart';

/// A shortcut to another screen ("Attendance log", "Leave").
final class QuickTileData {
  const QuickTileData({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;

  /// `null` shows the tile disabled.
  final VoidCallback? onTap;
}

class QuickTile extends StatelessWidget {
  const QuickTile({super.key, required this.data});

  final QuickTileData data;

  @override
  Widget build(BuildContext context) {
    final enabled = data.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: data.label,
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: data.onTap,
            customBorder: const RoundedRectangleBorder(
              borderRadius: AppRadius.card,
            ),
            child: GlassCard(
              child: Row(
                spacing: AppSpacing.xs,
                children: [
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      color: AppColors.tileBlue,
                      shape: BoxShape.circle,
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(AppSpacing.xs),
                      child: Icon(
                        data.icon,
                        size: AppSpacing.xl,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      data.label,
                      style: context.texts.labelMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two tiles per row; an odd last tile keeps half the width.
class QuickTilesGrid extends StatelessWidget {
  const QuickTilesGrid({super.key, required this.items});

  final List<QuickTileData> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.xs,
      children: [
        for (var i = 0; i < items.length; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xs,
              children: [
                Expanded(child: QuickTile(data: items[i])),
                Expanded(
                  child: i + 1 < items.length
                      ? QuickTile(data: items[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
