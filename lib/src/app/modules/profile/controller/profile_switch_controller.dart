import 'package:argiot/src/app/controller/app_controller.dart';
import 'package:argiot/src/app/controller/module_management_controller.dart';
import 'package:argiot/src/app/controller/storage_service.dart';
import 'package:argiot/src/app/controller/subscription_access_controller.dart';
import 'package:argiot/src/app/modules/auth/controller/auth_controller.dart';
import 'package:argiot/src/app/modules/profile/model/available_profiles_model.dart';
import 'package:argiot/src/app/modules/profile/repository/profile_switch_repository.dart';
import 'package:argiot/src/app/routes/app_routes.dart';
import 'package:argiot/src/app/service/utils/pop_messages.dart';
import 'package:get/get.dart';

class ProfileSwitchController extends GetxController {
  final ProfileSwitchRepository _repository = Get.find();
  final StorageService _storageService = Get.put(StorageService());
  final AppDataController appData = Get.find();
  final ModuleManagementController module = Get.find();

  final Rx<AvailableProfilesResponse?> availableProfiles =
      Rx<AvailableProfilesResponse?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isSwitching = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    final initialProfiles = Get.arguments;
    if (initialProfiles is AvailableProfilesResponse) {
      availableProfiles.value = initialProfiles;
    } else {
      fetchAvailableProfiles();
    }
  }

  /// Hide the whole section unless the user has both profiles.
  bool get hasMultipleProfiles =>
      (availableProfiles.value?.profiles.length ?? 0) > 1;

  Future<void> fetchAvailableProfiles() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final response = await _repository.getAvailableProfiles();

      // Remove deactivated accounts from the switcher list.
      final activeProfiles = response.profiles
          .where((p) => p.isAccountActive)
          .toList();

      // The session's own profile type is no longer among the active
      // accounts → this user was deactivated: end the session now.
      final currentProfileIsAvailable = response.currentProfile == 'manager'
          ? activeProfiles.any(
              (p) =>
                  p.profileType == 'manager' &&
                  p.staffId == response.activeStaffId,
            )
          : activeProfiles.any(
              (p) => p.profileType == response.currentProfile,
            );
      if (response.success &&
          !currentProfileIsAvailable) {
        availableProfiles.value = AvailableProfilesResponse(
          success: response.success,
          currentProfile: response.currentProfile,
          activeStaffId: response.activeStaffId,
          profiles: const [],
        );
        await _logoutInactiveAccount();
        return;
      }

      availableProfiles.value = AvailableProfilesResponse(
        success: response.success,
        currentProfile: response.currentProfile,
        activeStaffId: response.activeStaffId,
        profiles: activeProfiles,
      );
    } catch (e) {
      availableProfiles.value = null;
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  /// Account was deactivated while logged in: clear the session and land
  /// on the login screen (same cleanup as the 401/403 path in HttpService).
  Future<void> _logoutInactiveAccount() async {
    if (Get.currentRoute == Routes.login) return;
    showError('Your account has been deactivated. Please contact support.');
    await Get.put(AuthController()).logout();
  }

  /// Switch to [target]. On success: saves the new token, clears cached
  /// account state, reloads permissions/subscription, and navigates fresh.
  /// On failure the previous session and token are retained untouched.
  Future<void> switchToProfile(AvailableProfile target) async {
    if (isSwitching.value) return;
    try {
      isSwitching.value = true;
      final result = await _repository.switchProfile(
        target.profileType,
        staffId: target.staffId,
      );
      final token = result.token;
      if (token == null || token.isEmpty) {
        throw Exception(result.message ?? 'Profile switch failed');
      }

      // 1. New token replaces the old one everywhere (memory + secure storage)
      await _storageService.saveToken(token);

      // 2. Clear account-specific cached state and reload for the new identity
      module.clearManagerPermissions();
      await module.load();

      // 3. Subscription gate for the new profile
      // 4. Fresh navigation stack
      if (module.isManager) {
        Get.offAllNamed(Routes.home);
      } else {
        final access = await Get.find<SubscriptionAccessController>()
            .checkSubscription();
        if (access == SubscriptionAccessState.active) {
          Get.offAllNamed(Routes.home);
        } else {
          Get.offAllNamed(
            Routes.subscriptionPlans,
            arguments: {
              'required': true,
              'statusUnavailable':
                  access == SubscriptionAccessState.unavailable,
            },
          );
        }
      }
      showSuccess(result.message ?? 'Profile switched successfully');
    } catch (e) {
      showError(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      isSwitching.value = false;
    }
  }
}
