import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/app/shell/module_registry.dart';
import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_gradients.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/tokens/app_radius.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:flutter/material.dart';

class SidebarModuleTile extends StatelessWidget {
  const SidebarModuleTile({
    super.key,
    required this.module,
    required this.isActive,
    required this.isExpanded,
    required this.onTap,
  });

  final ModuleDef module;
  final bool isActive;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      expanded: isExpanded,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            gradient: isActive
                ? AppGradients.raisedGlass
                : AppGradients.innerGlass,
            borderRadius: AppRadius.pill,
            border: Border.all(
              color: AppColors.rim,
              width: AppSpacing.borderWidth,
            ),
          ),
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
                    Icon(
                      module.icon,
                      color: isActive
                          ? context.colors.accent
                          : context.colors.heading,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        context.tr(module.labelKey),
                        style: context.texts.titleMedium,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Icon(
                      isExpanded ? AppIcons.collapse : AppIcons.expand,
                      color: context.colors.muted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
