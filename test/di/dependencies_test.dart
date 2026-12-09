import 'package:findo_erp/app/di.dart';
import 'package:findo_erp/app/shell/sidebar/nav_badges_cubit.dart';
import 'package:findo_erp/app/shell/sidebar/sidebar_cubit.dart';
import 'package:findo_erp/core/clock/clock.dart';
import 'package:findo_erp/core/config/app_config.dart';
import 'package:findo_erp/core/data/counts_source.dart';
import 'package:findo_erp/core/data/example_fake_data_source.dart';
import 'package:findo_erp/features/records/data/fake_records_repository.dart';
import 'package:findo_erp/features/records/data/mock_behavior.dart';
import 'package:findo_erp/features/records/data/record_asset_source.dart';
import 'package:findo_erp/features/records/domain/default_entity_registry.dart';
import 'package:findo_erp/features/records/domain/entity_registry.dart';
import 'package:findo_erp/features/records/domain/record_query.dart';
import 'package:findo_erp/features/records/domain/records_repository.dart';
import 'package:findo_erp/features/records/presentation/cubit/record_list_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('DI resolves core services and router as singletons and cubits as factories', () async {
    final locator = GetIt.asNewInstance();
    addTearDown(locator.reset);
    setupCoreDependencies(locator: locator);

    final config = locator<AppConfig>();
    final example = locator<ExampleFakeDataSource>();
    final router = locator<GoRouter>();
    final badgeCubit = locator<NavBadgesCubit>();
    addTearDown(badgeCubit.close);
    expect(badgeCubit.source, same(locator<CountsSource>()));
    final firstCubit = locator<SidebarCubit>();
    final secondCubit = locator<SidebarCubit>();
    addTearDown(firstCubit.close);
    addTearDown(secondCubit.close);

    expect(config, same(locator<AppConfig>()));
    expect(config.isMock, isTrue);
    final leadConfig = defaultEntityRegistry['leads']!;
    final listCubit = locator<RecordListCubit>(
      param1: leadConfig,
      param2: const RecordQuery(),
    );
    addTearDown(listCubit.close);
    expect(listCubit.config, same(leadConfig));
    expect(locator<EntityRegistry>(), same(defaultEntityRegistry));
    expect(locator<MockBehavior>(), same(locator<MockBehavior>()));
    expect(locator<RecordAssetSource>(), same(locator<RecordAssetSource>()));
    expect(locator<RecordsRepository>(), isA<FakeRecordsRepository>());
    expect(locator<RecordsRepository>(), same(locator<RecordsRepository>()));
    expect(config.currencyCode, 'EGP');
    expect(config.defaultLocale, 'ar');
    expect(locator<Clock>(), isA<FixedClock>());
    expect(locator<Clock>(), same(locator<Clock>()));
    expect(example, same(locator<ExampleFakeDataSource>()));
    expect(await example.load(), {'schema_version': 1});
    expect(router, same(locator<GoRouter>()));
    expect(firstCubit, isNot(same(secondCubit)));
  });
}
