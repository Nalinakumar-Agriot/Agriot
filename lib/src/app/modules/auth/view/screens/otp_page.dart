import 'dart:ui';
import 'package:argiot/src/app/service/utils/pop_messages.dart';
import 'package:argiot/src/core/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../../controller/auth_controller.dart';

class OtpPage extends GetView<AuthController> {
  const OtpPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: Stack(
      children: [
        _buildBackgroundDecorations(),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              children: [
                _buildHeader(context),
                const SizedBox(height: 100),
                _buildOtpCard(context),
              ],
            ),
          ),
        ),
      ],
    ),
  );
  Widget _buildBackgroundDecorations() => Stack(
    children: [
      Positioned(
        top: -100,
        left: -100,
        child: Container(
          width: 350,
          height: 350,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                AppColors.primary.withAlpha(180),
                AppColors.primary.withAlpha(0),
              ],
            ),
          ),
        ),
      ),
      Positioned(
        right: -150,
        top: -50,
        child: Container(
          width: 400,
          height: 400,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                const Color(0xFFE8F5E9).withAlpha(200), // Light green tint
                const Color(0xFFE8F5E9).withAlpha(0),
              ],
            ),
          ),
        ),
      ),
      Positioned(
        right: -50,
        bottom: -50,
        child: Container(
          width: 250,
          height: 250,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                const Color(
                  0xFFFFD54F,
                ).withAlpha(120), // Subtle yellow/gold pop
                const Color(0xFFFFD54F).withAlpha(0),
              ],
            ),
          ),
        ),
      ),
      Positioned(
        left: -50,
        bottom: 100,
        child: Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                const Color(0xFF00BFA5).withAlpha(120), // Teal pop
                const Color(0xFF00BFA5).withAlpha(0),
              ],
            ),
          ),
        ),
      ),
    ],
  );
  Widget _buildHeader(BuildContext context) => Row(
    children: [
      IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        color: Colors.black,
        onPressed: () {
          controller.currentStep.value = 0;
          Get.back();
        },
      ),
      const Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'OTP Verification',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1F3A24),
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Step 2 of 2',
              style: TextStyle(fontSize: 14, color: Color(0xFF6B6B6B)),
            ),
          ],
        ),
      ),
      const SizedBox(width: 48),
    ],
  );

  Widget _buildOtpCard(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 32),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(150),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withAlpha(180), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 20,
              spreadRadius: 2,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Enter your code',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1F3A24),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'We sent a 6-digit code to ${controller.mobileNumber.value}',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF6B6B6B),
                height: 1.6,
              ),
            ),
            const SizedBox(height: 28),
            PinCodeTextField(
              appContext: context,
              length: 6,
              keyboardType: TextInputType.number,
              animationType: AnimationType.fade,
              onChanged: (value) {
                controller.otp.value = value;
              },
              onCompleted: (_) {
                if (!controller.isLoading.value) {
                  controller.verifyOtp();
                }
              },
              pinTheme: PinTheme(
                shape: PinCodeFieldShape.box,
                borderRadius: BorderRadius.circular(18),
                fieldHeight: 48,
                fieldWidth: 38,
                activeFillColor: const Color(0xFFF4F7EF),
                selectedFillColor: const Color(0xFFF4F7EF),
                inactiveFillColor: const Color(0xFFF4F7EF),
                activeColor: AppColors.primary,
                selectedColor: AppColors.primary,
                inactiveColor: const Color(0xFFD9E5D7),
              ),
              textStyle: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1F3A24),
              ),
            ),
            const SizedBox(height: 32),
            Obx(
              () => Container(
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.primary,
                      AppColors.primary,
                    ], // Gradient button
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withAlpha(80),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent, // Let gradient show
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    if (controller.isLoading.value) return;
                    if (controller.otp.value.length == 6) {
                      controller.verifyOtp();
                    } else {
                      showWarning('Please enter 6-digit OTP');
                    }
                  },
                  child: controller.isLoading.value
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 3,
                          ),
                        )
                      : const Text(
                          'Verify code',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: GestureDetector(
                onTap: () => controller.sendOtp(navigateToOtp: false),
                child: const Text(
                  'Resend code',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
