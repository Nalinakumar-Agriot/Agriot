import 'dart:ui';

import 'package:argiot/src/app/modules/auth/controller/registration_controller.dart';
import 'package:argiot/src/app/modules/auth/view/widgets/registration_background.dart';
import 'package:argiot/src/app/modules/auth/view/widgets/registration_location_fields.dart';
import 'package:argiot/src/app/modules/auth/view/widgets/registration_personal_fields.dart';
import 'package:argiot/src/app/modules/auth/view/widgets/registration_step_actions.dart';
import 'package:argiot/src/app/modules/auth/view/widgets/registration_step_indicator.dart';
import 'package:argiot/src/app/routes/app_routes.dart';
import 'package:argiot/src/core/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RegistrationPage extends GetView<RegistrationController> {
  const RegistrationPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: Stack(
      children: [
        const RegistrationBackgroundDecorations(),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Create your account',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF162F1B),
                  ),
                ),
                // const SizedBox(height: 3),
                Obx(
                  () => Text(
                    controller.currentStep.value == 0
                        ? 'Step 1 of 2. Enter your personal details. We will send a verification code to your mobile.'
                        : 'Step 2 of 2. Select your state and district to complete your profile.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      // height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                RegistrationStepIndicator(controller: controller),
                const SizedBox(height: 8),
                _buildFormCard(),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildFormCard() => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(150), // Frosted glass look
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 20,
              spreadRadius: 2,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Form(
          key: controller.formKey,
          child: Obx(() {
            final isPersonal = controller.currentStep.value == 0;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isPersonal) ...[
                  RegistrationPersonalFields(controller: controller),
                ] else ...[
                  RegistrationLocationFields(controller: controller),
                ],
                const SizedBox(height: 16),
                RegistrationStepActions(controller: controller),
                const SizedBox(height: 10),
                _buildLoginLink(),
              ],
            );
          }),
        ),
      ),
    ),
  );

  Widget _buildLoginLink() => Center(
    child: TextButton(
      onPressed: () => Get.offAllNamed(Routes.login),
      child: RichText(
        text: const TextSpan(
          text: "Already have an account? ",
          style: TextStyle(
            color: Color(0xFF4A4A4A),
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
          children: [
            TextSpan(
              text: 'Login',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
