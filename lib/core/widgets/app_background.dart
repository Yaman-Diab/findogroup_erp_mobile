import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The warm peach → blue-grey page background of the web client
/// (`--page-bg`, DESIGN_SYSTEM.md §2.9): a solid base with three soft radial
/// glows. Static and repaint-isolated, so it costs nothing while scrolling.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    Widget blob(Alignment center, Color color, double radius) =>
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: center,
                radius: radius,
                colors: [color, color.withValues(alpha: 0)],
              ),
            ),
          ),
        );

    return ColoredBox(
      color: c.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: Stack(
              fit: StackFit.expand,
              children: [
                blob(const Alignment(-0.7, 0.96), c.pageBlobPeach, 1.15),
                blob(const Alignment(0.76, 0.9), c.pageBlobBlue, 1.1),
                blob(const Alignment(-0.4, -0.6), c.pageBlobSand, 1.0),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// A [Scaffold] that paints the app background itself, so every route is
/// opaque during page transitions.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.bottomNavigationBar,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? bottomNavigationBar;

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: appBar,
        body: body,
        bottomNavigationBar: bottomNavigationBar,
      ),
    );
  }
}
