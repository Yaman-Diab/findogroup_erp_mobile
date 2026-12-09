import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:flutter/material.dart';

class FilterChipsRow<T> extends StatelessWidget {
  const FilterChipsRow({
    super.key,
    required this.options,
    required this.selected,
    this.onChanged,
  });

  final Map<T, String> options;
  final Set<T> selected;
  final void Function(T value, bool selected)? onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final option in options.entries)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
              child: FilterChip(
                label: Text(option.value),
                labelStyle: context.texts.labelMedium!.copyWith(
                  color: selected.contains(option.key)
                      ? AppColors.navyInk
                      : context.colors.ink,
                ),
                showCheckmark: false,
                selectedColor: context.colors.heading,
                selected: selected.contains(option.key),
                onSelected: onChanged == null
                    ? null
                    : (value) => onChanged!(option.key, value),
              ),
            ),
        ],
      ),
    );
  }
}
