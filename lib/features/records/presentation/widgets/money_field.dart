import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_text_field.dart';
import 'package:flutter/material.dart';

class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.label,
    this.controller,
    this.onChanged,
    this.errorText,
    this.enabled = true,
  });

  final String label;
  final TextEditingController? controller;
  final ValueChanged<num?>? onChanged;
  final String? errorText;
  final bool enabled;

  static num? parse(String text) {
    final value = num.tryParse(text.trim().replaceAll(',', ''));
    return value?.isFinite == true ? value : null;
  }

  @override
  Widget build(BuildContext context) => AppTextField(
    label: label,
    controller: controller,
    enabled: enabled,
    errorText: errorText,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    onChanged: (text) => onChanged?.call(parse(text)),
    suffix: Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.xs),
      child: Center(
        widthFactor: 1,
        child: Text(context.tr('common.currency_symbol')),
      ),
    ),
  );
}
