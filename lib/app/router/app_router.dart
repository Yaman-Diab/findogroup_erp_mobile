import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/app/shell/app_shell.dart';
import 'package:findo_erp/app/shell/module_registry.dart';
import 'package:findo_erp/app/shell/more/more_page.dart';
import 'package:findo_erp/app/shell/nav_badges_cubit.dart';
import 'package:findo_erp/app/shell/placeholder_page.dart';
import 'package:findo_erp/app/shell/shell_routes.dart';
import 'package:findo_erp/core/clock/clock.dart';
import 'package:findo_erp/core/design_system/gallery/gallery_page.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/widgets/app_background.dart';
import 'package:findo_erp/core/design_system/widgets/app_icon_button.dart';
import 'package:findo_erp/core/design_system/widgets/app_page_header.dart';
import 'package:findo_erp/core/design_system/widgets/error_state.dart';
import 'package:findo_erp/features/records/domain/entity_registry.dart';
import 'package:findo_erp/features/records/domain/records_repository.dart';
import 'package:findo_erp/features/records/presentation/pages/record_components_gallery.dart';
import 'package:findo_erp/features/records/presentation/pages/record_detail_page.dart';
import 'package:findo_erp/features/records/presentation/pages/record_form_page.dart';
import 'package:findo_erp/features/records/presentation/pages/record_list_page.dart';
import 'package:findo_erp/features/records/presentation/record_paths.dart';
import 'package:findo_erp/features/workspace/presentation/cubit/attendance_cubit.dart';
import 'package:findo_erp/features/workspace/presentation/pages/attendance_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

GoRouter createAppRouter({
  required NavBadgesCubit Function() createNavBadgesCubit,
  required String version,
  required EntityRegistry entities,
  required Clock clock,
  required RecordsRepository recordsRepository,
  required RecordListFactory createRecordListCubit,
  required RecordDetailFactory createRecordDetailCubit,
  required RecordFormFactory createRecordFormCubit,
  required AttendanceCubit Function() createAttendanceCubit,
}) {
  return GoRouter(
    routes: [
      GoRoute(path: '/', redirect: (_, _) => firstModulePath),
      if (kDebugMode)
        GoRoute(
          path: '/gallery',
          builder: (context, _) => Scaffold(
            body: AppBackground(
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppPageHeader(
                      title: context.tr('common.gallery'),
                      leading: AppIconButton(
                        icon: AppIcons.back,
                        tooltip: context.tr('common.back'),
                        onPressed: () => context.go(firstModulePath),
                      ),
                    ),
                    Expanded(
                      child: GalleryPage(
                        recordComponents: RecordComponentsGallery(
                          repository: recordsRepository,
                          clock: clock,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ShellRoute(
        builder: (context, state, child) => MultiRepositoryProvider(
          providers: [
            RepositoryProvider<EntityRegistry>.value(value: entities),
            RepositoryProvider<RecordListFactory>.value(
              value: createRecordListCubit,
            ),
            RepositoryProvider<Clock>.value(value: clock),
            RepositoryProvider<RecordDetailFactory>.value(
              value: createRecordDetailCubit,
            ),
            RepositoryProvider<RecordFormFactory>.value(
              value: createRecordFormCubit,
            ),
          ],
          child: BlocProvider(
            create: (_) => createNavBadgesCubit(),
            child: AppShell(
              path: state.uri.path,
              titleKey:
                  entities[state.pathParameters['entity'] ?? '']?.labelKey,
              child: child,
            ),
          ),
        ),
        routes: [
          GoRoute(
            name: 'record-list',
            path: '/r/:entity',
            builder: (context, state) => RecordListPage(
              entityKey: state.pathParameters['entity']!,
              onCreate: () => unawaited(
                context.push<void>(
                  recordCreatePath(state.pathParameters['entity']!),
                ),
              ),
            ),
          ),
          GoRoute(
            name: 'record-create',
            path: '/r/:entity/new',
            builder: (context, state) {
              final extra = state.extra;
              return RecordFormPage(
                entityKey: state.pathParameters['entity']!,
                prefill: extra is Map<String, Object?> ? extra : const {},
              );
            },
          ),
          GoRoute(
            name: 'record-edit',
            path: '/r/:entity/:id/edit',
            builder: (context, state) => RecordFormPage(
              entityKey: state.pathParameters['entity']!,
              id: state.pathParameters['id'],
            ),
          ),
          GoRoute(
            name: 'record-detail',
            path: '/r/:entity/:id',
            builder: (context, state) => RecordDetailPage(
              entityKey: state.pathParameters['entity']!,
              id: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            name: 'attendance',
            path: ShellRoutes.attendance,
            builder: (context, _) => AttendancePage(
              createCubit: createAttendanceCubit,
              onOpenLog: () => context.go(ShellRoutes.attendanceHistory),
              onOpenLeaves: () => context.go(ShellRoutes.attendanceLeave),
            ),
            routes: [
              // Not built yet: the history (from `recent`) and leave screens.
              GoRoute(
                name: 'attendance-history',
                path: 'history',
                builder: (_, _) =>
                    const ComingSoonPage(titleKey: 'attendance.history'),
              ),
              GoRoute(
                name: 'attendance-leave',
                path: 'leave',
                builder: (_, _) =>
                    const ComingSoonPage(titleKey: 'attendance.leaves'),
              ),
            ],
          ),
          // Not built yet: the unified search (prototype `/search`).
          GoRoute(
            name: 'search',
            path: ShellRoutes.search,
            builder: (_, _) => const ComingSoonPage(titleKey: 'common.search'),
          ),
          GoRoute(
            name: 'more',
            path: ShellRoutes.more,
            builder: (_, _) => MorePage(version: version),
          ),
          for (final module in moduleRegistry)
            for (final item in module.items)
              GoRoute(
                name: item.key,
                path: item.path,
                builder: (context, _) =>
                    item.screenBuilder?.call(context) ??
                    PlaceholderPage(item: item),
              ),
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
