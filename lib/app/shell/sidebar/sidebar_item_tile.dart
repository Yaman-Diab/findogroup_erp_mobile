import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/app/shell/module_registry.dart';
import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_radius.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/stage_badge.dart';
import 'package:flutter/material.dart';

class SidebarItemTile extends StatelessWidget {
  const SidebarItemTile({
    super.key,
    required this.item,
    required this.isActive,
    required this.onTap,
    this.badge = 0,
  });

  final ModuleItemDef item;
  final bool isActive;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final icon = item.icon;
    final color = isActive ? context.colors.accentStrong : context.colors.muted;
    return Semantics(
      selected: isActive,
      button: true,
      child: Material(
        color: isActive ? AppColors.surface2 : AppColors.transparent,
        borderRadius: AppRadius.pill,
        child: InkWell(
          onTap: onTap,
          customBorder: const RoundedRectangleBorder(
            borderRadius: AppRadius.pill,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.touchTarget,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: AppSpacing.lg, color: color),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                  Expanded(
                    child: Text(
                      context.tr(item.labelKey),
                      style: context.texts.bodyMedium!.copyWith(
                        color: color,
                        fontWeight: isActive
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                  if (badge > 0) ...[
                    const SizedBox(width: AppSpacing.xs),
                    Semantics(
                      label: context.tr(
                        'common.nav_pending_count',
                        args: [badge.toString()],
                      ),
                      excludeSemantics: true,
                      child: StageBadge(
                        label: badge.toString(),
                        tone: StageTone.ember,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
