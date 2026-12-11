import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_motion.dart';
import 'package:findo_erp/core/design_system/tokens/app_radius.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/glass_card.dart';
import 'package:flutter/material.dart';

/// One bar of a [WeekBarsCard].
final class WeekBar {
  const WeekBar({required this.label, required this.ratio});

  /// Short day name, already localised by the caller.
  final String label;

  /// 0…1; clamped.
  final double ratio;

  int get percent => (ratio.clamp(0, 1) * 100).round();
}

/// A titled card of day bars. Tapping a bar selects it and shows its
/// percentage in the badge; tapping it again goes back to [summary].
class WeekBarsCard extends StatefulWidget {
  const WeekBarsCard({
    super.key,
    required this.title,
    required this.bars,
    this.summary,
    this.highlightIndex,
  });

  final String title;
  final List<WeekBar> bars;

  /// Badge text when no bar is selected (e.g. the week's "99%").
  final String? summary;

  /// The bar drawn in the accent colour (today).
  final int? highlightIndex;

  @override
  State<WeekBarsCard> createState() => _WeekBarsCardState();
}

class _WeekBarsCardState extends State<WeekBarsCard> {
  static const _chartHeight = 72.0;
  static const _minBar = 6.0;
  int? _selected;

  @override
  void didUpdateWidget(WeekBarsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final selected = _selected;
    if (selected != null && selected >= widget.bars.length) _selected = null;
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    final badge = selected == null
        ? widget.summary
        : '${widget.bars[selected].percent}%';
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(widget.title, style: context.texts.headlineMedium),
              ),
              if (badge != null)
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: AppRadius.pill,
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xxs,
                    ),
                    child: Text(
                      badge,
                      textDirection: TextDirection.ltr,
                      style: context.texts.labelMedium!.copyWith(
                        color: AppColors.onAccent,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: AppSpacing.xs,
            children: [
              for (final (index, bar) in widget.bars.indexed)
                Expanded(child: _bar(context, index, bar)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bar(BuildContext context, int index, WeekBar bar) {
    final isSelected = index == _selected;
    final color = index == widget.highlightIndex
        ? AppColors.ember
        : bar.ratio <= 0
        ? AppColors.lineStrong
        : isSelected
        ? AppColors.navy
        : AppColors.slate;
    return Semantics(
      button: true,
      selected: isSelected,
      label: '${bar.label} ${bar.percent}%',
      excludeSemantics: true,
      child: InkWell(
        customBorder: const RoundedRectangleBorder(
          borderRadius: AppRadius.base,
        ),
        onTap: () => setState(() => _selected = isSelected ? null : index),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xxs,
          children: [
            SizedBox(
              height: _chartHeight,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: AnimatedContainer(
                  duration: AppMotion.quick,
                  height: (_chartHeight * bar.ratio.clamp(0, 1)).clamp(
                    _minBar,
                    _chartHeight,
                  ),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(_minBar),
                    ),
                  ),
                ),
              ),
            ),
            Text(
              bar.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.texts.bodySmall!.copyWith(
                fontWeight: isSelected ? FontWeight.w700 : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
