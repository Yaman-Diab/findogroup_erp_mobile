import 'dart:math' as math;

import 'package:findo_erp/app/shell/module_registry.dart';
import 'package:findo_erp/app/shell/sidebar/nav_badges_cubit.dart';
import 'package:findo_erp/app/shell/sidebar/sidebar_cubit.dart';
import 'package:findo_erp/app/shell/sidebar/sidebar_footer.dart';
import 'package:findo_erp/app/shell/sidebar/sidebar_item_tile.dart';
import 'package:findo_erp/app/shell/sidebar/sidebar_module_tile.dart';
import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    required this.activePath,
    required this.version,
    required this.onSelect,
  });

  final String activePath;
  final String version;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final activeModule = currentModuleAndItem(activePath)?.module;
    final expandedKey = context.select(
      (SidebarCubit cubit) => cubit.state.expandedModuleKey,
    );
    final counts = context.select((NavBadgesCubit cubit) => cubit.state.counts);
    final inset = context.spacing.scaled(AppSpacing.md);

    return Drawer(
      width: math.min(
        AppSpacing.sidebarMaxWidth,
        MediaQuery.sizeOf(context).width * AppSpacing.sidebarWidthFraction,
      ),
      child: AppBackground(
        child: ColoredBox(
          color: AppColors.glass,
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ListView(
                    padding: EdgeInsetsDirectional.all(inset),
                    children: [
                      for (final module in moduleRegistry) ...[
                        SidebarModuleTile(
                          module: module,
                          isActive: activeModule == module,
                          isExpanded: expandedKey == module.key,
                          onTap: () => context
                              .read<SidebarCubit>()
                              .toggleModule(module.key),
                        ),
                        if (expandedKey == module.key)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              start: AppSpacing.lg,
                              top: AppSpacing.xxs,
                            ),
                            child: DecoratedBox(
                              decoration: const BoxDecoration(
                                border: BorderDirectional(
                                  start: BorderSide(color: AppColors.line),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: AppSpacing.xs,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    for (final item in module.items)
                                      SidebarItemTile(
                                        item: item,
                                        badge: counts.forKey(item.badgeKey),
                                        isActive: activePath == item.path,
                                        onTap: () => onSelect(item.path),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: AppSpacing.xs),
                      ],
                    ],
                  ),
                ),
                SidebarFooter(version: version),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
