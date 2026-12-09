import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:flutter/widgets.dart';

abstract final class AppShadows {
  static const insetHighlight = PositionedDirectional(
    start: 0,
    end: 0,
    top: 0,
    child: IgnorePointer(
      child: SizedBox(
        height: AppSpacing.highlightWidth,
        child: ColoredBox(color: AppColors.highlight),
      ),
    ),
  );

  static const shadow1 = BoxShadow(
    color: Color(0x0428333C),
    offset: Offset(0, 8),
    blurRadius: 20,
  );
  static const lift = BoxShadow(
    color: Color(0x1233434F),
    offset: Offset(0, 10),
    blurRadius: 22,
  );
  static const panel = BoxShadow(
    color: Color(0x04244052),
    offset: Offset(0, 10),
    blurRadius: 24,
  );
  static const pop = BoxShadow(
    color: Color(0x33182D42),
    offset: Offset(0, 28),
    blurRadius: 90,
  );
}
