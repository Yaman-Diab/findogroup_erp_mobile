import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/format/app_format.dart';
import 'package:flutter/material.dart';

class PercentSlider extends StatelessWidget {
  const PercentSlider({
    super.key,
    required this.label,
    required this.value,
    this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    final percentage = value.clamp(0, 100).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpacing.xs,
          children: [Text(label), Text(AppFormat.percent(percentage))],
        ),
        Slider(
          min: 0,
          max: 100,
          divisions: 100,
          value: percentage,
          label: AppFormat.percent(percentage),
          semanticFormatterCallback: AppFormat.percent,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
