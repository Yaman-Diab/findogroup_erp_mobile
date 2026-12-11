import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_bottom_sheet.dart';
import 'package:findo_erp/core/design_system/widgets/app_button.dart';
import 'package:flutter/material.dart';

/// A bottom-sheet confirmation ("Confirm check-in"). Resolves to `true` only
/// when the confirm button is tapped; dismissing the sheet gives `false`.
Future<bool> showConfirmSheet(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  String? message,
  IconData? icon,
}) async {
  final confirmed = await showAppBottomSheet<bool>(
    context,
    builder: (sheetContext) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: sheetContext.texts.titleLarge),
        ),
        if (message != null)
          Text(message, style: sheetContext.texts.bodyMedium),
        const SizedBox(height: AppSpacing.xxs),
        AppButton(
          key: const ValueKey('confirm-sheet-confirm'),
          label: confirmLabel,
          leadingIcon: icon,
          size: AppButtonSize.large,
          onPressed: () => Navigator.of(sheetContext).pop(true),
        ),
        AppButton(
          label: sheetContext.tr('common.cancel'),
          tone: AppButtonTone.ghost,
          onPressed: () => Navigator.of(sheetContext).pop(false),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
