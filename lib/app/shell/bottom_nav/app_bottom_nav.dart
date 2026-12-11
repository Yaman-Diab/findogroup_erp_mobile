import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/app/shell/shell_routes.dart';
import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/tokens/app_motion.dart';
import 'package:findo_erp/core/design_system/tokens/app_radius.dart';
import 'package:findo_erp/core/design_system/tokens/app_shadows.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final class BottomNavTab {
  const BottomNavTab({
    required this.labelKey,
    required this.icon,
    required this.path,
    this.prefixes = const [],
  });

  final String labelKey;
  final IconData icon;
  final String path;

  /// Other locations that belong to this tab (its sub-pages, its records).
  final List<String> prefixes;

  bool matches(String location) =>
      location == path ||
      location.startsWith('$path/') ||
      prefixes.any(location.startsWith);
}

/// Tabs in reading order (start edge first: right in Arabic). [moreTab] comes
/// last and owns every location the other tabs do not.
const bottomNavTabs = [
  BottomNavTab(
    labelKey: 'bottom_nav.today',
    icon: AppIcons.workspace,
    path: '/workspace/my-dashboard',
  ),
  BottomNavTab(
    labelKey: 'bottom_nav.attendance',
    icon: AppIcons.time,
    path: ShellRoutes.attendance,
  ),
  BottomNavTab(
    labelKey: 'bottom_nav.tasks',
    icon: AppIcons.check,
    path: '/workspace/my-tasks',
  ),
  BottomNavTab(
    labelKey: 'bottom_nav.projects',
    icon: AppIcons.projects,
    path: '/projects/project-portfolio',
    prefixes: ['/r/projects'],
  ),
];

/// Every module and page outside the tabs above.
const moreTab = BottomNavTab(
  labelKey: 'bottom_nav.more',
  icon: AppIcons.more,
  path: ShellRoutes.more,
);

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final active = bottomNavTabs.firstWhere(
      (tab) => tab.matches(path),
      orElse: () => moreTab,
    );
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.sm,
        ),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.navy,
            borderRadius: AppRadius.button,
            boxShadow: [AppShadows.lift],
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.xxs),
            child: Row(
              children: [
                for (final tab in [...bottomNavTabs, moreTab])
                  Expanded(
                    child: _NavItem(
                      icon: tab.icon,
                      label: context.tr(tab.labelKey),
                      selected: tab == active,
                      onTap: () => context.go(tab.path),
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

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.ptBlack : AppColors.navyInk;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: AnimatedContainer(
          duration: AppMotion.quick,
          constraints: const BoxConstraints(minHeight: AppSpacing.touchTarget),
          padding: const EdgeInsetsDirectional.symmetric(
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: selected ? AppColors.ember : AppColors.transparent,
            borderRadius: AppRadius.button,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.xxs,
            children: [
              Icon(icon, size: AppSpacing.xl, color: color),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.texts.bodySmall!.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
