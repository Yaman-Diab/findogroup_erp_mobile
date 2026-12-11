import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_colors.dart';
import 'package:findo_erp/core/design_system/tokens/app_radius.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:flutter/material.dart';

/// Tone of the badge in the hero's top row.
enum HeroBadgeTone { calm, attention }

/// A button of a [HeroCard].
final class HeroAction {
  const HeroAction({
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
    this.key,
  });

  /// Key of the rendered button (tests, gallery).
  final Key? key;
  final String label;
  final IconData? icon;

  /// `null` disables the button.
  final VoidCallback? onPressed;

  /// Shows a spinner and ignores taps.
  final bool busy;
}

/// The navy card at the top of "Today" and "Attendance": a label, a badge,
/// one large figure (a time or a percentage), a line of context and up to two
/// actions. It knows nothing about attendance or projects.
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.eyebrow,
    required this.value,
    this.icon,
    this.badge,
    this.badgeTone = HeroBadgeTone.calm,
    this.message,
    this.primary,
    this.secondary,
    this.valueSemantics,
  });

  final IconData? icon;
  final String eyebrow;
  final String? badge;
  final HeroBadgeTone badgeTone;

  /// Shown left-to-right in both languages (times, percentages).
  final String value;

  /// What a screen reader says for [value], e.g. "Check-in time 09:58".
  final String? valueSemantics;
  final String? message;
  final HeroAction? primary;
  final HeroAction? secondary;

  @override
  Widget build(BuildContext context) {
    final onNavy = context.texts.bodyMedium!.copyWith(color: AppColors.navyInk);
    final badge = this.badge;
    final message = this.message;
    final primary = this.primary;
    final secondary = this.secondary;
    return ClipRRect(
      borderRadius: AppRadius.card,
      child: DecoratedBox(
        decoration: const BoxDecoration(color: AppColors.navy),
        child: CustomPaint(
          painter: const _StripesPainter(),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xs,
              children: [
                Row(
                  spacing: AppSpacing.xs,
                  children: [
                    if (icon != null)
                      Icon(icon, color: AppColors.navyInk, size: AppSpacing.xl),
                    Expanded(
                      child: Text(
                        eyebrow,
                        style: onNavy.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (badge != null) _Badge(label: badge, tone: badgeTone),
                  ],
                ),
                Semantics(
                  container: valueSemantics != null,
                  label: valueSemantics,
                  excludeSemantics: valueSemantics != null,
                  child: Text(
                    value,
                    textDirection: TextDirection.ltr,
                    style: context.texts.displaySmall!.copyWith(
                      color: AppColors.onAccent,
                    ),
                  ),
                ),
                if (message != null)
                  Text(
                    message,
                    style: context.texts.bodySmall!.copyWith(
                      color: AppColors.navyMuted,
                    ),
                  ),
                if (primary != null || secondary != null) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      if (primary != null)
                        _HeroButton(
                          key: primary.key,
                          action: primary,
                          filled: true,
                        ),
                      if (secondary != null)
                        _HeroButton(
                          key: secondary.key,
                          action: secondary,
                          filled: false,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.tone});

  final String label;
  final HeroBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (tone) {
      HeroBadgeTone.calm => (AppColors.heroChip, AppColors.onAccent),
      HeroBadgeTone.attention => (AppColors.ember, AppColors.ptBlack),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.pill,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
        child: Text(
          label,
          style: context.texts.bodySmall!.copyWith(
            color: foreground,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _HeroButton extends StatelessWidget {
  const _HeroButton({super.key, required this.action, required this.filled});

  final HeroAction action;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final foreground = filled ? AppColors.ptBlack : AppColors.navyInk;
    final enabled = action.onPressed != null && !action.busy;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpacing.touchTarget),
      child: Opacity(
        opacity: enabled || action.busy ? 1 : 0.55,
        child: Material(
          color: filled ? AppColors.ember : AppColors.transparent,
          shape: StadiumBorder(
            side: filled
                ? BorderSide.none
                : const BorderSide(color: AppColors.heroOutline),
          ),
          child: InkWell(
            onTap: enabled ? action.onPressed : null,
            customBorder: const StadiumBorder(),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.xs,
                children: [
                  if (action.busy)
                    const SizedBox.square(
                      dimension: AppSpacing.lg,
                      child: CircularProgressIndicator(
                        strokeWidth: AppSpacing.progressStroke,
                        color: AppColors.ptBlack,
                      ),
                    )
                  else if (action.icon != null)
                    Icon(action.icon, size: AppSpacing.lg, color: foreground),
                  Flexible(
                    child: Text(
                      action.label,
                      style: context.texts.labelLarge!.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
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

class _StripesPainter extends CustomPainter {
  const _StripesPainter();

  static const _gap = 10.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.heroStripe
      ..strokeWidth = 1.2;
    for (var x = -size.height; x < size.width; x += _gap) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
