import 'package:flutter/material.dart';

import 'app_motion.dart';

/// Page changes stay the platform's own (DESIGN_SYSTEM.md §9.2). The one
/// exception: on Android with reduced motion the page only fades.
///
/// iOS keeps the Cupertino transition either way, because its swipe-back
/// gesture lives inside it.
const PageTransitionsTheme appPageTransitions = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: ReducibleTransitionsBuilder(
      PredictiveBackPageTransitionsBuilder(),
    ),
    TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
  },
);

class ReducibleTransitionsBuilder extends PageTransitionsBuilder {
  const ReducibleTransitionsBuilder(this.native);

  final PageTransitionsBuilder native;

  @override
  Duration get transitionDuration => native.transitionDuration;

  @override
  Duration get reverseTransitionDuration => native.reverseTransitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      native.delegatedTransition;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (AppMotion.reduced(context)) {
      return FadeTransition(opacity: animation, child: child);
    }
    return native.buildTransitions(
      route,
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}
