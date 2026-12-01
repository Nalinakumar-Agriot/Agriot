import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../controller/module_management_controller.dart';
import '../controller/storage_service.dart';
import '../controller/subscription_access_controller.dart';
import 'app_routes.dart';

class SubscriptionRouteGuard extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    if (!Get.find<StorageService>().isLoggedIn) {
      return const RouteSettings(name: Routes.login);
    }

    final accessController = Get.find<SubscriptionAccessController>();
    if (accessController.canAccessDashboard) return null;
    if (accessController.state.value == SubscriptionAccessState.unknown ||
        accessController.state.value == SubscriptionAccessState.checking) {
      return const RouteSettings(name: Routes.splash);
    }

    return RouteSettings(
      name: Routes.subscriptionPlans,
      arguments: {
        'required': true,
        'statusUnavailable':
            accessController.state.value == SubscriptionAccessState.unavailable,
      },
    );
  }
}

class OwnerOnlySubscriptionGuard extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    if (Get.find<StorageService>().isLoggedIn &&
        Get.find<ModuleManagementController>().isManager) {
      return const RouteSettings(name: Routes.home);
    }
    return null;
  }
}
