import 'package:findo_erp/app/router/app_router.dart';
import 'package:findo_erp/app/shell/nav_badges_cubit.dart';
import 'package:findo_erp/core/clock/clock.dart';
import 'package:findo_erp/core/config/app_config.dart';
import 'package:findo_erp/core/data/counts_source.dart';
import 'package:findo_erp/core/data/example_fake_data_source.dart';
import 'package:findo_erp/features/records/data/fake_records_repository.dart';
import 'package:findo_erp/features/records/data/mock_behavior.dart';
import 'package:findo_erp/features/records/data/mock_session.dart';
import 'package:findo_erp/features/records/data/record_asset_source.dart';
import 'package:findo_erp/features/records/domain/default_entity_registry.dart';
import 'package:findo_erp/features/records/domain/entity_config.dart';
import 'package:findo_erp/features/records/domain/entity_registry.dart';
import 'package:findo_erp/features/records/domain/record_query.dart';
import 'package:findo_erp/features/records/domain/records_repository.dart';
import 'package:findo_erp/features/records/presentation/cubit/record_detail_cubit.dart';
import 'package:findo_erp/features/records/presentation/cubit/record_form_cubit.dart';
import 'package:findo_erp/features/records/presentation/cubit/record_list_cubit.dart';
import 'package:findo_erp/features/records/presentation/pages/record_form_page.dart';
import 'package:findo_erp/features/workspace/data/fake_attendance_repository.dart';
import 'package:findo_erp/features/workspace/data/fake_today_repository.dart';
import 'package:findo_erp/features/workspace/domain/attendance_repository.dart';
import 'package:findo_erp/features/workspace/domain/today_repository.dart';
import 'package:findo_erp/features/workspace/presentation/cubit/attendance_cubit.dart';
import 'package:findo_erp/features/workspace/presentation/cubit/today_cubit.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

final sl = GetIt.instance;

void setupCoreDependencies({GetIt? locator}) {
  final dependencies = locator ?? sl;
  dependencies.registerLazySingleton<AppConfig>(AppConfig.new);
  dependencies.registerLazySingleton<Clock>(
    () => dependencies<AppConfig>().isMock
        ? FixedClock.mock()
        : const SystemClock(),
  );
  dependencies.registerLazySingleton<ExampleFakeDataSource>(
    () => ExampleFakeDataSource(rootBundle),
  );
  registerRecords(dependencies);
  registerWorkspace(dependencies);
  registerShellDependencies(dependencies);
}

void registerShellDependencies(GetIt locator) {
  locator.registerLazySingleton<CountsSource>(FakeCountsSource.new);
  locator.registerFactory<NavBadgesCubit>(
    () => NavBadgesCubit(locator<CountsSource>()),
  );
  locator.registerLazySingleton<GoRouter>(
    () => createAppRouter(
      createNavBadgesCubit: () => locator<NavBadgesCubit>(),
      version: locator<AppConfig>().version,
      createRecordListCubit: (config, query) =>
          locator<RecordListCubit>(param1: config, param2: query),
      createRecordDetailCubit: (config, id) =>
          locator<RecordDetailCubit>(param1: config, param2: id),
      createRecordFormCubit: locator<RecordFormFactory>(),
      entities: locator<EntityRegistry>(),
      recordsRepository: locator<RecordsRepository>(),
      clock: locator<Clock>(),
      createAttendanceCubit: () => locator<AttendanceCubit>(),
    ),
    dispose: (router) => router.dispose(),
  );
}

void registerRecords(GetIt locator) {
  locator.registerLazySingleton<EntityRegistry>(() => defaultEntityRegistry);
  locator.registerLazySingleton<MockBehavior>(MockBehavior.new);
  locator.registerLazySingleton<RecordAssetSource>(
    () => RecordAssetSource(rootBundle),
  );
  locator.registerFactoryParam<RecordDetailCubit, EntityConfig, String>(
    (config, id) => RecordDetailCubit(config, id, locator<RecordsRepository>()),
  );
  locator.registerFactoryParam<RecordListCubit, EntityConfig, RecordQuery>(
    (config, query) =>
        RecordListCubit(config, locator<RecordsRepository>(), query),
  );
  locator.registerLazySingleton<RecordFormFactory>(
    () =>
        (config, id, prefill) => RecordFormCubit(
          config,
          locator<RecordsRepository>(),
          id: id,
          prefill: prefill,
        ),
  );
  locator.registerLazySingleton<RecordsRepository>(
    () => FakeRecordsRepository(
      registry: locator<EntityRegistry>(),
      load: locator<RecordAssetSource>().load,
      clock: locator<Clock>(),
      behavior: locator<MockBehavior>(),
    ),
  );
}

/// MOCK only (UI-only phase): Dio-backed implementations replace these.
void registerWorkspace(GetIt locator) {
  locator.registerLazySingleton<AttendanceRepository>(
    () => FakeAttendanceRepository(clock: locator<Clock>()),
  );
  locator.registerLazySingleton<TodayRepository>(
    () => FakeTodayRepository(clock: locator<Clock>()),
  );
  locator.registerFactory<AttendanceCubit>(
    () => AttendanceCubit(locator<AttendanceRepository>()),
  );
  // ASSUMPTION(mock): the audience follows the mock role until `/me` gives
  // the real role — developers see "يومي", PM / sales manager "نظرة اليوم".
  locator.registerFactory<TodayCubit>(
    () => TodayCubit(
      locator<TodayRepository>(),
      audience: locator<MockBehavior>().role == MockRole.developer
          ? TodayAudience.employee
          : TodayAudience.manager,
    ),
  );
}
