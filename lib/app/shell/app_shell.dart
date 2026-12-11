import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/app/shell/bottom_nav/app_bottom_nav.dart';
import 'package:findo_erp/app/shell/module_registry.dart';
import 'package:findo_erp/app/shell/shell_routes.dart';
import 'package:findo_erp/app/shell/top_bar/app_top_bar.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/widgets/app_background.dart';
import 'package:findo_erp/core/design_system/widgets/app_page_header.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The frame of every signed-in screen: the header and a bottom bar (Today ·
/// Attendance · My tasks · Projects · More) that floats over the page, which
/// scrolls on behind it. Pages keep `context.bottomInset` free at their end.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.path,
    required this.child,
    this.titleKey,
  });

  final String path;
  final Widget child;
  final String? titleKey;

  /// Tab roots have no back button; every other page has one.
  bool get _isTabRoot =>
      path == moreTab.path || bottomNavTabs.any((tab) => tab.path == path);

  @override
  Widget build(BuildContext context) {
    final title =
        titleKey ??
        ShellRoutes.titleKey(path) ??
        currentModuleAndItem(path)?.item.labelKey ??
        'common.app_name';
    return Scaffold(
      backgroundColor: AppColors.transparent,
      extendBody: true,
      bottomNavigationBar: AppBottomNav(path: path),
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTopBar(
                onBack: _isTabRoot ? null : () => unawaited(_back(context)),
                onSearch: () => unawaited(context.push(ShellRoutes.search)),
                onNotifications: () =>
                    unawaited(context.push(ShellRoutes.notifications)),
              ),
              if (!ShellRoutes.pageOwnsHeader(path))
                AppPageHeader(
                  title: context.tr(title),
                  subtitle: switch (ShellRoutes.subtitleKey(path)) {
                    final String key => context.tr(key),
                    null => null,
                  },
                ),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }

  /// Pops like the system back gesture (so a page's `PopScope` guard still
  /// asks first); with nothing to pop, goes to the page's parent.
  Future<void> _back(BuildContext context) async {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      await router.routerDelegate.popRoute();
    } else {
      router.go(ShellRoutes.parentOf(path));
    }
  }
}
