import 'package:findo_erp/app/router/app_router.dart';
import 'package:findo_erp/app/shell/sidebar/sidebar_cubit.dart';
import 'package:findo_erp/core/config/app_config.dart';
import 'package:findo_erp/core/data/example_fake_data_source.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

final getIt = GetIt.instance;

void setupCoreDependencies({GetIt? locator}) {
  final dependencies = locator ?? getIt;
  dependencies.registerLazySingleton<AppConfig>(AppConfig.new);
  dependencies.registerLazySingleton<ExampleFakeDataSource>(
    () => ExampleFakeDataSource(rootBundle),
  );
  registerShellDependencies(dependencies);
}

void registerShellDependencies(GetIt locator) {
  locator.registerFactory<SidebarCubit>(SidebarCubit.new);
  locator.registerLazySingleton<GoRouter>(
    () => createAppRouter(
      createSidebarCubit: () => locator<SidebarCubit>(),
      version: locator<AppConfig>().version,
    ),
    dispose: (router) => router.dispose(),
  );
}
