import 'dart:ui' show ImageFilter;

import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_gradients.dart';
import 'package:findo_erp/core/design_system/tokens/app_motion.dart';
import 'package:findo_erp/core/design_system/tokens/app_radius.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:flutter/material.dart';

Future<T?> showAppBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: AppColors.transparent,
    barrierColor: AppColors.backdrop,
    builder: (sheetContext) => Padding(
      padding: EdgeInsetsDirectional.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: ClipRRect(
        borderRadius: AppRadius.sheet,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: AppMotion.sheetBlur,
            sigmaY: AppMotion.sheetBlur,
          ),
          child: DecoratedBox(
            decoration: const BoxDecoration(gradient: AppGradients.raisedGlass),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.lg,
                  children: [
                    Center(
                      child: Container(
                        width: AppSpacing.xxxl,
                        height: AppSpacing.xxs,
                        decoration: const BoxDecoration(
                          color: AppColors.lineStrong,
                          borderRadius: AppRadius.pill,
                        ),
                      ),
                    ),
                    builder(sheetContext),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
