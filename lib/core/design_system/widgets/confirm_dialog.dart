import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/widgets/app_button.dart';
import 'package:flutter/material.dart';

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  bool danger = false,
}) async {
  return await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          scrollable: true,
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(dialogContext.tr('common.cancel')),
            ),
            AppButton(
              label: confirmLabel ?? dialogContext.tr('common.ok'),
              tone: danger ? AppButtonTone.danger : AppButtonTone.primary,
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        ),
      ) ??
      false;
}
