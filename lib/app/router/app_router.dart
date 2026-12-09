import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/app/shell/app_shell.dart';
import 'package:findo_erp/app/shell/module_registry.dart';
import 'package:findo_erp/app/shell/placeholder_page.dart';
import 'package:findo_erp/app/shell/sidebar/sidebar_cubit.dart';
import 'package:findo_erp/core/design_system/gallery/gallery_page.dart';
import 'package:findo_erp/core/design_system/widgets/app_background.dart';
import 'package:findo_erp/core/design_system/widgets/error_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

GoRouter createAppRouter({
  required SidebarCubit Function() createSidebarCubit,
  required String version,
}) {
  return GoRouter(
    routes: [
      GoRoute(path: '/', redirect: (_, _) => firstModulePath),
      ShellRoute(
        builder: (context, state, child) => BlocProvider(
          create: (_) => createSidebarCubit(),
          child: AppShell(path: state.uri.path, version: version, child: child),
        ),
        routes: [
          for (final module in moduleRegistry)
            for (final item in module.items)
              GoRoute(
                path: item.path,
                builder: (_, _) => PlaceholderPage(item: item),
              ),
          if (kDebugMode)
            GoRoute(path: '/gallery', builder: (_, _) => const GalleryPage()),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: ErrorState(
              title: context.tr('common.route_not_found'),
              actionLabel: context.tr('common.go_home'),
              onAction: () => context.go(firstModulePath),
            ),
          ),
        ),
      ),
    ),
  );
}
