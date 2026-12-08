import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';

/// A short, fixed set of equal choices with a selection pill that slides to
/// the chosen one (the web's segmented control, DESIGN_SYSTEM.md §7.10).
///
/// For long or scrolling rows (stage filters) use `FilterPill` instead.
class SegmentedPill<T> extends StatelessWidget {
  const SegmentedPill({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;
    final index = values.indexOf(selected);
    // -1 is the start edge and 1 the end edge, so RTL needs nothing extra.
    final x = values.length < 2 ? 0.0 : -1 + 2 * index / (values.length - 1);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surfaceSoft,
        borderRadius: AppRadii.pillShape,
        border: Border.all(color: c.glassBorder),
      ),
      child: SizedBox(
        height: AppSpacing.minTouchTarget,
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedAlign(
                // A change of direction (language) moves the pill with no
                // slide: the labels swap sides at the same moment.
                key: ValueKey(Directionality.of(context)),
                duration: AppMotion.resolve(context, AppMotion.segment),
                curve: AppMotion.spring,
                alignment: AlignmentDirectional(x, 0),
                child: FractionallySizedBox(
                  widthFactor: 1 / values.length,
                  heightFactor: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: AppRadii.pillShape,
                        border: Border.all(color: c.accent, width: 1.5),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                for (final value in values)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: value == selected,
                      child: Material(
                        type: MaterialType.transparency,
                        child: InkWell(
                          customBorder: const StadiumBorder(),
                          onTap: () => onSelected(value),
                          child: Center(
                            child: Text(
                              labelOf(value),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  (value == selected
                                          ? text.label
                                          : text.bodySmall)
                                      .copyWith(
                                        color: value == selected
                                            ? c.accentStrong
                                            : c.textSecondary,
                                        fontWeight: value == selected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
