import 'package:findo_erp/core/design_system/tokens/app_gradients.dart';
import 'package:findo_erp/core/design_system/tokens/app_radius.dart';
import 'package:flutter/material.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.hint,
    this.helperText,
    this.leadingIcon,
    this.prefix,
    this.suffix,
    this.errorText,
    this.keyboardType,
    this.textInputAction,
    this.enabled = true,
    this.minLines = 1,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? hint;
  final String? helperText;
  final IconData? leadingIcon;
  final Widget? prefix;
  final Widget? suffix;
  final String? errorText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool enabled;
  final int minLines;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final radius = maxLines > 1 ? AppRadius.base : AppRadius.pill;
    final inputTheme = Theme.of(context).inputDecorationTheme;
    InputBorder? borderWithRadius(InputBorder? border) {
      return border is OutlineInputBorder
          ? border.copyWith(
              borderRadius: radius.resolve(Directionality.of(context)),
            )
          : border;
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppGradients.fieldGlass,
        borderRadius: radius,
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        minLines: minLines,
        maxLines: maxLines,
        enabled: enabled,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          helperText: helperText,
          errorText: errorText,
          helperMaxLines: 3,
          errorMaxLines: 3,
          prefixIcon:
              prefix ?? (leadingIcon == null ? null : Icon(leadingIcon)),
          suffixIcon: suffix,
          border: borderWithRadius(inputTheme.border),
          enabledBorder: borderWithRadius(inputTheme.enabledBorder),
          disabledBorder: borderWithRadius(inputTheme.disabledBorder),
          focusedBorder: borderWithRadius(inputTheme.focusedBorder),
          errorBorder: borderWithRadius(inputTheme.errorBorder),
          focusedErrorBorder: borderWithRadius(inputTheme.focusedErrorBorder),
        ),
      ),
    );
  }
}
