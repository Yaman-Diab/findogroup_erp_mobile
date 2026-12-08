import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';

/// Every bottom sheet opens through here: one look, one motion.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadii.sheet),
      ),
    ),
    sheetAnimationStyle: AnimationStyle(
      duration: AppMotion.resolve(context, AppMotion.sheetIn),
      reverseDuration: AppMotion.resolve(context, AppMotion.sheetOut),
    ),
    builder: builder,
  );
}
