import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';

/// Bottom sheet asking for the optional note of an approve / reject decision.
/// Returns the note (possibly empty) when confirmed, or null when dismissed.
Future<String?> showDecisionSheet(
  BuildContext context, {
  required bool approve,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadii.sheet),
      ),
    ),
    builder: (_) => _DecisionSheet(approve: approve),
  );
}

class _DecisionSheet extends StatefulWidget {
  const _DecisionSheet({required this.approve});

  final bool approve;

  @override
  State<_DecisionSheet> createState() => _DecisionSheetState();
}

class _DecisionSheetState extends State<_DecisionSheet> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final approve = widget.approve;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.dialog,
        AppSpacing.dialog,
        AppSpacing.dialog,
        AppSpacing.dialog + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            approve
                ? 'record.approve_title'.tr()
                : 'record.reject_title'.tr(),
            style: context.text.sectionTitle,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'record.note_label'.tr(),
            hint: 'record.note_hint'.tr(),
            controller: _note,
            maxLines: 3,
            textInputAction: TextInputAction.newline,
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'common.cancel'.tr(),
                  kind: AppButtonKind.secondary,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppButton(
                  label: approve
                      ? 'record.approve'.tr()
                      : 'record.reject'.tr(),
                  onPressed: () =>
                      Navigator.of(context).pop(_note.text.trim()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
