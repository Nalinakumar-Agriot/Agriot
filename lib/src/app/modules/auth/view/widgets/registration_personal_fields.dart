import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:argiot/src/core/app_colors.dart';

import '../../../../service/utils/utils.dart';
import '../../controller/registration_controller.dart';
import 'registration_text_field.dart';

/// Name / mobile / gender / email / farmer category fields of the
/// registration form.
class RegistrationPersonalFields extends StatelessWidget {
  final RegistrationController controller;

  const RegistrationPersonalFields({super.key, required this.controller});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Personal details',
        style: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1F3A24),
        ),
      ),
      const SizedBox(height: 10),
      RegistrationTextField(
        controller: controller.farmerNameController,
        label: 'Full name *',
        icon: Icons.person_outline,
        textCapitalization: TextCapitalization.words,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter your name.';
          }
          return null;
        },
      ),
      const SizedBox(height: 10),
      RegistrationTextField(
        controller: controller.mobileController,
        label: 'Mobile number *',
        icon: Icons.phone_android_outlined,
        showIndiaCountryCode: true,
        keyboardType: TextInputType.phone,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(10),
        ],
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter your mobile number.';
          }
          if (!RegExp(r'^[6-9]\d{9}$').hasMatch(value.trim())) {
            return 'Enter a valid 10-digit mobile number.';
          }
          return null;
        },
      ),
      const SizedBox(height: 10),
      _buildGenderDropdown(),
      const SizedBox(height: 10),
      RegistrationTextField(
        controller: controller.emailController,
        label: 'Email (optional)',
        icon: Icons.mail_outline,
        keyboardType: TextInputType.emailAddress,
        validator: validateEmail,
      ),
      const SizedBox(height: 10),
      _buildFarmerCategory(),
      Obx(() {
        if (controller.farmerType.value != 'company') {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: RegistrationTextField(
            controller: controller.companyController,
            label: 'Company name',
            icon: Icons.business_outlined,
            textCapitalization: TextCapitalization.words,
            validator: (value) {
              if (controller.farmerType.value != 'company') return null;
              if (value == null || value.trim().isEmpty) {
                return 'Please enter your company name.';
              }
              return null;
            },
          ),
        );
      }),
    ],
  );

  Widget _buildGenderDropdown() => Obx(
    () => DropdownButtonFormField<String>(
      initialValue: controller.selectedGender.value.isEmpty
          ? null
          : controller.selectedGender.value,
      decoration: InputDecoration(
        hintText: 'Gender *',
        prefixIcon: const Icon(Icons.person_outline, color: AppColors.primary),
        filled: true,
        fillColor: Colors.white.withAlpha(220),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      items: RegistrationController.genders
          .map((gender) => DropdownMenuItem(value: gender, child: Text(gender)))
          .toList(),
      onChanged: (gender) => controller.selectedGender.value = gender ?? '',
      validator: (gender) => gender == null || gender.isEmpty
          ? 'Please select your gender.'
          : null,
    ),
  );

  Widget _buildFarmerCategory() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Farmer category',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      const SizedBox(height: 8),
      Obx(
        () => Row(
          children: [
            _categoryOption(
              value: 'individual',
              label: 'Individual',
              icon: Icons.person_outline,
            ),
            const SizedBox(width: 12),
            _categoryOption(
              value: 'company',
              label: 'Company',
              icon: Icons.business_outlined,
            ),
          ],
        ),
      ),
    ],
  );

  Widget _categoryOption({
    required String value,
    required String label,
    required IconData icon,
  }) {
    final selected = controller.farmerType.value == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.farmerType.value = value,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withAlpha(30)
                : Colors.white.withAlpha(220),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? AppColors.primary : AppColors.slate,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? AppColors.textPrimary : AppColors.slate,
                  ),
                ),
              ),
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                size: 18,
                color: selected ? AppColors.primary : AppColors.disable,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
