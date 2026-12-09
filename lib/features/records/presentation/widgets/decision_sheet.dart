import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_bottom_sheet.dart';
import 'package:findo_erp/core/design_system/widgets/app_button.dart';
import 'package:findo_erp/core/design_system/widgets/app_segmented_control.dart';
import 'package:findo_erp/core/design_system/widgets/app_text_area.dart';
import 'package:findo_erp/core/design_system/widgets/section_header.dart';
import 'package:findo_erp/features/records/domain/records_repository.dart';
import 'package:flutter/material.dart';

typedef DecisionInput = ({RecordDecision decision, String? note});

class DecisionSheet extends StatefulWidget {
  const DecisionSheet({super.key, this.initial = RecordDecision.approve});

  static const noteLimit = 1000;
  final RecordDecision initial;

  static Future<DecisionInput?> show(
    BuildContext context, {
    RecordDecision initial = RecordDecision.approve,
  }) {
    return showAppBottomSheet<DecisionInput>(
      context,
      builder: (_) => DecisionSheet(initial: initial),
    );
  }

  @override
  State<DecisionSheet> createState() => _DecisionSheetState();
}

class _DecisionSheetState extends State<DecisionSheet> {
  final _note = TextEditingController();
  late RecordDecision _decision = widget.initial;
  bool _invalid = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _note.text;
    if (text.runes.length > DecisionSheet.noteLimit) {
      setState(() => _invalid = true);
      return;
    }
    final note = text.trim();
    Navigator.of(context).pop<DecisionInput>((
      decision: _decision,
      note: note.isEmpty ? null : note,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final limit = DecisionSheet.noteLimit.toString();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        SectionHeader(title: context.tr('common.record_decision')),
        AppSegmentedControl<RecordDecision>(
          options: {
            RecordDecision.approve: context.tr('common.record_approve'),
            RecordDecision.reject: context.tr('common.record_reject'),
          },
          selected: _decision,
          onChanged: (value) => setState(() => _decision = value),
        ),
        AppTextArea(
          label: context.tr('common.gallery_notes'),
          helperText: context.tr('common.record_note_limit', args: [limit]),
          errorText: _invalid
              ? context.tr('common.record_note_invalid', args: [limit])
              : null,
          controller: _note,
          onChanged: (_) {
            if (_invalid) setState(() => _invalid = false);
          },
        ),
        AppButton(
          label: context.tr('common.record_submit_decision'),
          tone: _decision == RecordDecision.reject
              ? AppButtonTone.danger
              : AppButtonTone.primary,
          onPressed: _submit,
        ),
      ],
    );
  }
}
