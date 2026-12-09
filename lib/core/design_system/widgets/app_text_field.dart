import 'package:findo_erp/core/design_system/tokens/app_gradients.dart';
import 'package:findo_erp/core/design_system/tokens/app_radius.dart';
import 'package:flutter/material.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.onChanged,
    this.hint,
    this.leadingIcon,
    this.errorText,
    this.enabled = true,
  });

  final String label;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String? hint;
  final IconData? leadingIcon;
  final String? errorText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: AppGradients.fieldGlass,
        borderRadius: AppRadius.pill,
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        enabled: enabled,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          errorText: errorText,
          prefixIcon: leadingIcon == null ? null : Icon(leadingIcon),
        ),
      ),
    );
  }
}
