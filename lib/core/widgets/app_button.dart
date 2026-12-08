import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';

enum AppButtonKind { primary, secondary }

/// Pill button. Primary uses the terracotta gradient + 1 px border
/// (`.btn-primary`, §2.2); secondary is a glass pill with a rim.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = AppButtonKind.primary,
    this.loading = false,
    this.icon,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonKind kind;
  final bool loading;
  final IconData? icon;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;
    final enabled = onPressed != null && !loading;
    final primary = kind == AppButtonKind.primary;
    final fg = primary ? c.onPrimaryButton : c.textPrimary;

    final content = Row(
      mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
          )
        else if (icon != null)
          Icon(icon, size: 18, color: fg),
        if (loading || icon != null) const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodyStrong.copyWith(color: fg),
          ),
        ),
      ],
    );

    return Opacity(
      opacity: (onPressed == null && !loading) ? 0.42 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: primary ? c.primaryButtonGradient : null,
          color: primary ? null : c.surfaceSoft,
          borderRadius: AppRadii.pillShape,
          border: Border.all(
            color: primary ? c.primaryButtonBorder : c.glassBorder,
            width: primary ? 1 : 1.5,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: AppRadii.pillShape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            splashColor: primary ? c.primaryButtonPressed : c.accentSoft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.minTouchTarget,
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.xs,
                ),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
