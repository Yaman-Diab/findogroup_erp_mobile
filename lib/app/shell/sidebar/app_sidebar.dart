import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/app/shell/module_registry.dart';
import 'package:findo_erp/app/shell/sidebar/sidebar_cubit.dart';
import 'package:findo_erp/app/shell/sidebar/sidebar_item_tile.dart';
import 'package:findo_erp/app/shell/sidebar/sidebar_module_tile.dart';
import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_background.dart';
import 'package:findo_erp/core/l10n/app_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
    final inset = AppSpacing.md.w;
    final isArabic = context.locale == AppLocalization.arabic;
    final nextLocale = isArabic
        ? AppLocalization.english
        : AppLocalization.arabic;
    final languageLabel = context.tr(
      isArabic ? 'common.language_en' : 'common.language_ar',
    );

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
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.lg,
                    AppSpacing.xs,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Divider(
                        height: AppSpacing.xs,
                        color: AppColors.line,
                      ),
                      TextButton.icon(
                        onPressed: () => context.setLocale(nextLocale),
                        icon: const Icon(AppIcons.language),
                        label: Text(
                          languageLabel,
                          semanticsLabel:
                              '${context.tr('common.language')} $languageLabel',
                        ),
                      ),
                      Text(
                        context.tr('common.version', args: [version]),
                        style: context.texts.bodySmall,
                      ),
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
