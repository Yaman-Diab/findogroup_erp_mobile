import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';

/// Frosted card: glass fill + 1.5 px rim (`.glass` / `.panel`, §2.10).
///
/// No backdrop blur by default — blur is a performance budget item on
/// low-end Android (OPEN_QUESTIONS Q8). The translucent fill over the page
/// gradient carries the look; add blur only to a few hero surfaces.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsetsDirectional.all(AppSpacing.panel),
    this.radius = AppRadii.card,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shape = BorderRadius.circular(radius);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.glass,
        borderRadius: shape,
        border: Border.all(color: c.glassBorder, width: 1.5),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: c.accentSoft,
          highlightColor: c.surfacePressed,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
