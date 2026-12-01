import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:argiot/src/core/app_colors.dart';

/// Single styled text field used across the registration form.
class RegistrationTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final bool showIndiaCountryCode;
  final int maxLines;

  const RegistrationTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.validator,
    this.showIndiaCountryCode = false,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    textCapitalization: textCapitalization,
    inputFormatters: inputFormatters,
    validator: validator,
    maxLines: maxLines,
    autovalidateMode: AutovalidateMode.onUserInteraction,
    decoration: InputDecoration(
      hintText: label,
      prefixIcon: showIndiaCountryCode
          ? const Center(
              child: Text(
                '+91',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          : Icon(icon, color: AppColors.primary),
      prefixIconConstraints: showIndiaCountryCode
          ? const BoxConstraints(
              minWidth: 50,
              maxWidth: 50,
              minHeight: 56,
              maxHeight: 56,
            )
          : null,
      filled: true,
      fillColor: Colors.white.withAlpha(220),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    ),
  );
}
