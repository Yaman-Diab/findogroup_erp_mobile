import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/catalog/catalog_cubit.dart';
import 'core/di/injector.dart';
import 'core/l10n/locale_holder.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/reduce_motion_cubit.dart';
import 'core/theme/theme_mode_cubit.dart';
import 'features/auth/presentation/session_cubit.dart';

class FindoApp extends StatefulWidget {
  const FindoApp({super.key});

  @override
  State<FindoApp> createState() => _FindoAppState();
}

class _FindoAppState extends State<FindoApp> {
  late final SessionCubit _session = getIt<SessionCubit>();
  late final GoRouter _router = createRouter(_session);

  @override
  void initState() {
    super.initState();
    // Restore the stored session; the router leaves the splash screen when
    // the answer arrives.
    _session.start();
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    LocaleHolder.code = context.locale.languageCode;

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<ThemeModeCubit>()),
        BlocProvider.value(value: getIt<ReduceMotionCubit>()),
        BlocProvider.value(value: _session),
        BlocProvider.value(value: getIt<CatalogCubit>()),
      ],
      // The catalog is per account: load it after sign-in, drop it on sign-out.
      child: BlocListener<SessionCubit, SessionState>(
        listener: (context, state) {
          final catalog = getIt<CatalogCubit>();
          if (state is SessionSignedIn) {
            catalog.load();
          } else if (state is SessionSignedOut) {
            catalog.clear();
          }
        },
        child: BlocBuilder<ThemeModeCubit, ThemeMode>(
          builder: (context, mode) => MaterialApp.router(
            onGenerateTitle: (_) => 'app.name'.tr(),
            debugShowCheckedModeBanner: false,
            routerConfig: _router,
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            themeMode: mode,
            theme: AppTheme.light(isArabic: isArabic),
            darkTheme: AppTheme.dark(isArabic: isArabic),
            // One answer for "reduce motion" below this point: the OS
            // setting or the in-app switch.
            builder: (context, child) {
              final media = MediaQuery.of(context);
              final reduce = context.watch<ReduceMotionCubit>().state;
              return MediaQuery(
                data: media.copyWith(
                  disableAnimations: media.disableAnimations || reduce,
                ),
                child: child!,
              );
            },
          ),
        ),
      ),
    );
  }
}
