import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../controller/module_management_controller.dart';
import '../../../controller/storage_service.dart';
import '../../../controller/subscription_access_controller.dart';

class SplashController extends GetxController {
  @override
  void onReady() {
    super.onReady();
    appOpen();
  }
}

Future<void> appOpen() async {
  final StorageService storageService = Get.find<StorageService>();
  if (await storageService.restoreLoginState()) {
    await storageService.updateUser(); // hydrates token and module permissions

    if (Get.find<ModuleManagementController>().isManager) {
      Get.offAllNamed(Routes.home);
    } else {
      final access = await Get.find<SubscriptionAccessController>()
          .checkSubscription();
      if (access == SubscriptionAccessState.active ||
          access == SubscriptionAccessState.required) {
        Get.offAllNamed(Routes.home);
      } else {
        Get.offAllNamed(
          Routes.subscriptionPlans,
          arguments: {
            'required': true,
            'statusUnavailable': access == SubscriptionAccessState.unavailable,
          },
        );
      }
    }
  } else if (!storageService.iswalkthroughCompleted) {
    Get.offAllNamed(Routes.walkthrough);
  } else {
    Get.offAllNamed(Routes.login);
  }
}
