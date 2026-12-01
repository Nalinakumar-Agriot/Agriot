import 'package:argiot/src/core/app_colors.dart';
import 'package:argiot/src/app/modules/auth/controller/auth_controller.dart';
import 'package:argiot/src/app/modules/profile/controller/profile_switch_controller.dart';
import 'package:argiot/src/app/modules/profile/views/widgets/profile_switch_section.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginProfileSelectionView extends GetView<ProfileSwitchController> {
  const LoginProfileSelectionView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: AppColors.background,
      title: const Text('Choose account'),
      actions: [
        TextButton(
          onPressed: () => Get.put(AuthController()).logout(),
          child: const Text('Log out'),
        ),
      ],
    ),
    body: Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.availableProfiles.value == null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  controller.errorMessage.value.isEmpty
                      ? 'Unable to load your accounts.'
                      : controller.errorMessage.value,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: controller.fetchAvailableProfiles,
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        );
      }

      return ListView(
        padding: const EdgeInsets.only(top: 12, bottom: 24),
        children: const [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text(
              'More than one account is linked to this mobile number. '
              'Choose an account to continue.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          SizedBox(height: 8),
          ProfileSwitchSection(isLoginSelection: true),
        ],
      );
    }),
  );
}
