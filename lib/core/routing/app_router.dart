import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../../features/account/presentation/account_screen.dart';
import '../../features/auth/presentation/session_cubit.dart';
import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/modules/presentation/module_screen.dart';
import '../../features/modules/presentation/modules_screen.dart';
import '../../features/modules/presentation/page_screen.dart';
import '../../features/records/presentation/record_detail_screen.dart';

abstract final class AppRoutes {
  static const splash = '/splash';
  static const signIn = '/sign-in';
  static const modules = '/modules';
  static const account = '/account';
}

/// Re-runs the router's redirect whenever the session changes.
class _SessionRefresh extends ChangeNotifier {
  _SessionRefresh(SessionCubit session) {
    _sub = session.stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<SessionState> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

/// Route table + session guard (FLUTTER_ARCHITECTURE.md §3, §8):
/// unknown → splash, signed out → sign-in, signed in → home.
GoRouter createRouter(SessionCubit session, {String? initialLocation}) {
  final refresh = _SessionRefresh(session);
  return GoRouter(
    initialLocation: initialLocation ?? AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final here = state.matchedLocation;
      final s = session.state;
      if (s is SessionUnknown) {
        return here == AppRoutes.splash ? null : AppRoutes.splash;
      }
      if (s is SessionSignedOut) {
        return here == AppRoutes.signIn ? null : AppRoutes.signIn;
      }
      if (here == AppRoutes.splash || here == AppRoutes.signIn) {
        return AppRoutes.modules;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.modules,
        builder: (context, state) => const ModulesScreen(),
      ),
      GoRoute(
        path: AppRoutes.account,
        builder: (context, state) => const AccountScreen(),
      ),
      GoRoute(
        path: '/m/:module',
        builder: (context, state) =>
            ModuleScreen(module: state.pathParameters['module']!),
      ),
      GoRoute(
        path: '/m/:module/:page',
        builder: (context, state) => PageScreen(
          module: state.pathParameters['module']!,
          page: state.pathParameters['page']!,
        ),
      ),
      GoRoute(
        path: '/r/:type/:id',
        builder: (context, state) => RecordDetailScreen(
          type: state.pathParameters['type']!,
          id: state.pathParameters['id']!,
        ),
      ),
    ],
  );
}
