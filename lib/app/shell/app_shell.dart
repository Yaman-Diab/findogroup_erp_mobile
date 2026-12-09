import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/app/shell/module_registry.dart';
import 'package:findo_erp/app/shell/sidebar/app_sidebar.dart';
import 'package:findo_erp/app/shell/sidebar/nav_badges_cubit.dart';
import 'package:findo_erp/app/shell/sidebar/sidebar_cubit.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/widgets/app_background.dart';
import 'package:findo_erp/core/design_system/widgets/app_icon_button.dart';
import 'package:findo_erp/core/design_system/widgets/app_page_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.path,
    required this.version,
    required this.child,
    this.titleKey,
  });

  final String path;
  final String version;
  final Widget child;
  final String? titleKey;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  @override
  void initState() {
    super.initState();
    _showActiveModule();
  }

  @override
  void didUpdateWidget(covariant AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) _showActiveModule();
  }

  void _showActiveModule() {
    context.read<SidebarCubit>().showActiveModule(
      currentModuleAndItem(widget.path)?.module.key,
    );
  }

  @override
  Widget build(BuildContext context) {
    final titleKey =
        widget.titleKey ??
        currentModuleAndItem(widget.path)?.item.labelKey ??
        'common.app_name';
    return Scaffold(
      backgroundColor: AppColors.transparent,
      drawer: Builder(
        builder: (drawerContext) => AppSidebar(
          activePath: widget.path,
          version: widget.version,
          onSelect: (path) {
            Scaffold.of(drawerContext).closeDrawer();
            drawerContext.go(path);
          },
        ),
      ),
      onDrawerChanged: (isOpen) {
        if (isOpen) {
          _showActiveModule();
          unawaited(context.read<NavBadgesCubit>().refresh());
        }
      },
      body: AppBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Builder(
                builder: (scaffoldContext) => AppPageHeader(
                  title: context.tr(titleKey),
                  leading: AppIconButton(
                    icon: AppIcons.menu,
                    tooltip: context.tr('common.open_menu'),
                    onPressed: Scaffold.of(scaffoldContext).openDrawer,
                  ),
                ),
              ),
              Expanded(child: widget.child),
            ],
          ),
        ),
      ),
    );
  }
}
