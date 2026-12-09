import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:flutter/material.dart';

class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    this.onChanged,
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final direction =
            constraints.maxWidth < options.length * AppSpacing.segmentWidth
            ? Axis.vertical
            : Axis.horizontal;
        return SegmentedButton<T>(
          direction: direction,
          segments: [
            for (final entry in options.entries)
              ButtonSegment(
                value: entry.key,
                label: Text(entry.value, textAlign: TextAlign.center),
              ),
          ],
          selected: {selected},
          showSelectedIcon: false,
          style: ButtonStyle(
            textStyle: WidgetStatePropertyAll(context.texts.labelLarge),
          ),
          onSelectionChanged: onChanged == null
              ? null
              : (values) => onChanged!(values.single),
        );
      },
    );
  }
}
