import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:argiot/src/core/app_colors.dart';

import '../../controller/registration_controller.dart';

/// Continue (step 1) / Back + Send verification code (step 2) buttons.
class RegistrationStepActions extends StatelessWidget {
  final RegistrationController controller;

  const RegistrationStepActions({super.key, required this.controller});

  @override
  Widget build(BuildContext context) => Obx(() {
    if (controller.currentStep.value == 0) {
      return _primaryButton(label: 'Continue', onPressed: controller.nextStep);
    }
    final submitting = controller.isSubmitting.value;
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 54,
            child: OutlinedButton(
              onPressed: submitting ? null : controller.previousStep,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Back',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: _primaryButton(
            label: 'Send verification code',
            loading: submitting,
            onPressed: controller.submitForm,
          ),
        ),
      ],
    );
  });

  Widget _primaryButton({
    required String label,
    required VoidCallback onPressed,
    bool loading = false,
  }) => SizedBox(
    width: double.infinity,
    height: 54,
    child: ElevatedButton(
      onPressed: loading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.primary.withAlpha(140),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: loading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
    ),
  );
}
