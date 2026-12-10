import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/mock_auth_repository.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/presentation/session_cubit.dart';
import '../../features/records/data/mock_records_repository.dart';
import '../../features/records/domain/records_repository.dart';
import '../catalog/catalog_cubit.dart';
import '../catalog/catalog_repository.dart';
import '../events/record_change_bus.dart';
import '../mock/mock_config.dart';
import '../theme/reduce_motion_cubit.dart';
import '../theme/theme_mode_cubit.dart';

final GetIt getIt = GetIt.instance;

/// Composition root. Manual registration — no code generation (see
/// FLUTTER_ARCHITECTURE.md §2).
///
/// While the app is UI-only (STATUS.md → Direction) the repositories are the
/// `Mock*` ones. Wiring the real API means replacing those registrations —
/// nothing else changes.
Future<void> configureDependencies({
  MockConfig config = const MockConfig(),
  SharedPreferences? preferences,
  AssetBundle? bundle,
}) async {
  await getIt.reset();
  final prefs = preferences ?? await SharedPreferences.getInstance();

  getIt
    ..registerSingleton<SharedPreferences>(prefs)
    ..registerSingleton<MockConfig>(config)
    ..registerSingleton<RecordChangeBus>(RecordChangeBus())
    ..registerSingleton<ThemeModeCubit>(ThemeModeCubit(prefs))
    ..registerSingleton<ReduceMotionCubit>(ReduceMotionCubit(prefs))
    ..registerSingleton<AuthRepository>(MockAuthRepository(prefs, config))
    ..registerSingleton<SessionCubit>(SessionCubit(getIt<AuthRepository>()))
    ..registerSingleton<CatalogRepository>(MockCatalogRepository(config, bundle: bundle))
    ..registerSingleton<CatalogCubit>(CatalogCubit(getIt<CatalogRepository>()))
    ..registerSingleton<RecordsRepository>(
      MockRecordsRepository(
        getIt<CatalogRepository>(),
        config,
        getIt<RecordChangeBus>(),
        meEmployeeId: MockAuthRepository.demoEmployeeId,
        currentUserName: () {
          final state = getIt<SessionCubit>().state;
          return state is SessionSignedIn ? state.user.name : '';
        },
      ),
    );
}
