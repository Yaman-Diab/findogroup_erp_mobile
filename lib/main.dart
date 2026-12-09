import 'package:findo_erp/app/app.dart';
import 'package:findo_erp/app/di.dart';
import 'package:findo_erp/core/l10n/app_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppLocalization.initialize();
  setupCoreDependencies();
  runApp(AppLocalization.wrap(App(router: getIt<GoRouter>())));
}
