import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';

/// Selectable pill for filter rows (the web's segmented control, §7.10).
/// The selected state is a raised surface with an accent rim and bold
/// accent text; an optional tone dot marks stage filters.
class FilterPill extends StatelessWidget {
  const FilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.tone,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final StatusTone? tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? c.surface : c.surfaceSoft,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? c.accent : c.glassBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 38),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xxs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (tone != null) ...[
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: c.toneColor(tone!),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: (selected ? text.label : text.bodySmall).copyWith(
                      color: selected ? c.accentStrong : c.textSecondary,
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
