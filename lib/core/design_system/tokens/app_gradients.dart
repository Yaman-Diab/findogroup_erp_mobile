import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:flutter/widgets.dart';

abstract final class AppGradients {
  static const _begin = AlignmentDirectional(-0.574, -0.819);
  static const _end = AlignmentDirectional(0.574, 0.819);

  static const innerGlass = LinearGradient(
    begin: _begin,
    end: _end,
    colors: [Color(0x80FFFFFF), Color(0x35FFFFFF), Color(0x2CB8CCD8)],
    stops: [0, 0.60, 1],
  );
  static const fieldGlass = LinearGradient(
    begin: _begin,
    end: _end,
    colors: [Color(0xBDFFFFFF), Color(0x70FFFFFF)],
  );
  static const raisedGlass = LinearGradient(
    begin: _begin,
    end: _end,
    colors: [AppColors.surface, AppColors.surface2],
  );

  static const pageBackground = [
    RadialGradient(
      center: Alignment(-0.4, -0.6),
      radius: 1,
      colors: [Color(0x60E8D2BB), Color(0x00E8D2BB)],
      stops: [0, 0.50],
    ),
    RadialGradient(
      center: Alignment(0.76, 0.90),
      radius: 1,
      colors: [Color(0x52426883), Color(0x00426883)],
      stops: [0, 0.55],
    ),
    RadialGradient(
      center: Alignment(-0.7, 0.96),
      radius: 1,
      colors: [Color(0x85EE9C7D), Color(0x00EE9C7D)],
      stops: [0, 0.48],
    ),
  ];
}
