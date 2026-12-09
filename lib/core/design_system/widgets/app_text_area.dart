import 'package:findo_erp/core/design_system/widgets/app_text_field.dart';
import 'package:flutter/material.dart';

class AppTextArea extends AppTextField {
  const AppTextArea({
    super.key,
    required super.label,
    super.controller,
    super.onChanged,
    super.hint,
    super.helperText,
    super.errorText,
    super.enabled,
    super.minLines = 3,
    super.maxLines = 6,
  }) : super(keyboardType: TextInputType.multiline);
}
