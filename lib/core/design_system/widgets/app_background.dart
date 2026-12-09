import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_gradients.dart';
import 'package:flutter/widgets.dart';

class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.paper,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Paint the warm foreground wash over the other radial layers.
          for (final gradient in AppGradients.pageBackground)
            DecoratedBox(decoration: BoxDecoration(gradient: gradient)),
          child,
        ],
      ),
    );
  }
}
