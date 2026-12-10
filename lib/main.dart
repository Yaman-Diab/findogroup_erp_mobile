<<<<<<< HEAD
import 'package:findo_erp/app/app.dart';
import 'package:findo_erp/app/di.dart';
import 'package:findo_erp/core/config/app_config.dart';
import 'package:findo_erp/core/l10n/app_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppLocalization.initialize();
  setupCoreDependencies();
  runApp(
    AppLocalization.wrap(
      App(router: sl<GoRouter>()),
      startLocale: Locale(sl<AppConfig>().defaultLocale),
=======
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/di/injector.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await initializeDateFormatting();
  await configureDependencies();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('ar'), Locale('en')],
      fallbackLocale: const Locale('ar'),
      startLocale: const Locale('ar'),
      path: 'assets/translations',
      child: const FindoApp(),
>>>>>>> d3d5d5fbdddd0a6721ec99cf41a74357416607d5
    ),
  );
}
