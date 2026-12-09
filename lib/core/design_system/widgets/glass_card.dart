import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_gradients.dart';
import 'package:findo_erp/core/design_system/tokens/app_radius.dart';
import 'package:findo_erp/core/design_system/tokens/app_shadows.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:flutter/widgets.dart';

class GlassCard extends StatelessWidget {
  const GlassCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppGradients.innerGlass,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.rim, width: AppSpacing.borderWidth),
        boxShadow: const [AppShadows.panel],
      ),
      child: ClipRRect(
        borderRadius: AppRadius.card,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
              child: child,
            ),
            const PositionedDirectional(
              start: 0,
              end: 0,
              top: 0,
              child: IgnorePointer(
                child: SizedBox(
                  height: AppSpacing.highlightWidth,
                  child: ColoredBox(color: AppColors.highlight),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
