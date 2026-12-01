import 'package:argiot/src/app/service/utils/pop_messages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';
import '../../../controller/app_controller.dart';
import '../../../controller/storage_service.dart';
import '../../../controller/module_management_controller.dart';
import '../../../controller/subscription_access_controller.dart';
import '../repository/auth_repository.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepository = Get.find();
  final StorageService _storageService = Get.put(StorageService());
  final ModuleManagementController module = Get.find();
  final AppDataController appData = Get.find();
  final RxBool isLoading = false.obs;
  final RxString mobileNumber = ''.obs;
  final RxString userName = ''.obs;
  final RxString password = ''.obs;
  final RxString otp = ''.obs;
  final RxInt currentStep = 0.obs;
  final RxBool isRegistrationFlow = false.obs;

  /// Full registration form payload captured on the registration screen, so a
  /// "Resend code" from the OTP screen re-sends the exact same details.
  final RxMap<String, String> registrationDetails = <String, String>{}.obs;
  final formKey = GlobalKey<FormState>();

  static final RegExp _mobileRegex = RegExp(r'^[6-9]\d{9}$');

  @override
  void onInit() {
    super.onInit();
    final initialMobile = Get.arguments;
    if (initialMobile is String) {
      mobileNumber.value = initialMobile;
    } else if (initialMobile is Map && initialMobile['registration'] == true) {
      isRegistrationFlow.value = true;
      mobileNumber.value = initialMobile['mobile']?.toString() ?? '';
    }
  }

  void beginRegistration(String mobile) {
    isRegistrationFlow.value = true;
    mobileNumber.value = mobile;
    otp.value = '';
  }

  formClear() {
    mobileNumber.value = "";
    userName.value = "";
    password.value = "";
    otp.value = "";
    registrationDetails.clear();
  }

  bool isValidMobileNumber(String value) => _mobileRegex.hasMatch(value.trim());

  Future<void> sendOtp({
    bool navigateToOtp = true,
    bool isLogin = false,
  }) async {
    if (isLoading.value) return;
    if (navigateToOtp && formKey.currentState?.validate() != true) {
      showWarning('fill_in_all_required_fields');
      return;
    }

    if (!isValidMobileNumber(mobileNumber.value)) {
      showError('Please enter a valid 10-digit mobile number');
      return;
    }

    try {
      isLoading.value = true;
      if (isLogin) {
        registrationDetails.clear();
        isRegistrationFlow.value = false;
      }
      if (isRegistrationFlow.value) {
        final details = registrationDetails.isNotEmpty
            ? Map<String, String>.from(registrationDetails)
            : {
                'name': userName.value.trim(),
                'mobile': mobileNumber.value.trim(),
              };
        details['mobile'] = mobileNumber.value.trim();
        await _authRepository.sendRegistrationOtp(details);
        otp.value = '';
        if (navigateToOtp) {
          Get.toNamed(Routes.otp);
        }
        showSuccess('OTP sent to your mobile number.');
        return;
      }

      final response = await _authRepository.loginWithMobile(
        mobileNumber.value.trim(),
        false,
      );
      if (response.message != null && response.error == null) {
        otp.value = '';
        if (navigateToOtp) {
          Get.toNamed(Routes.otp);
        }
        showSuccess('OTP sent to your mobile number.');
      } else {
        showError(response.error ?? 'Failed to send OTP');
      }
    } catch (e) {
      showError((e).toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> verifyOtp() async {
    if (isLoading.value) return;
    if (otp.value.length != 6) {
      showWarning('Please enter 6-digit OTP');
      return;
    }
    try {
      isLoading.value = true;
      final response = isRegistrationFlow.value
          ? await _authRepository.verifyRegistrationOtp(
              mobileNumber.value.trim(),
              otp.value,
            )
          : await _authRepository.verifyOtp(
              mobileNumber.value.trim(),
              otp.value,
              false,
            );

      if (response.token != null) {
        appData.token.value = response.token!;
        await _storageService.saveToken(response.token!);
        if (isRegistrationFlow.value) {
          module.clearManagerPermissions();
        }
        await _storageService.updateLoginState(true);

        // Permissions API only (verify-OTP stays {token, message})
        if (!isRegistrationFlow.value) {
          await fetchManagerPermissions();
          try {
            final profiles = await _authRepository.getAvailableProfiles();
            final activeProfiles = profiles.profiles
                .where((profile) => profile.isAccountActive)
                .toList();
            if (profiles.success && activeProfiles.length > 1) {
              Get.offAllNamed(Routes.profileSelection, arguments: profiles);
              showSuccess(response.message ?? 'Login successful');
              return;
            }
          } catch (e) {
            showWarning(
              'Could not check linked profiles: '
              '${e.toString().replaceFirst('Exception: ', '')}. '
              'Signing in to the default account.',
            );
          }
        }
        await _navigateAfterAuthentication(
          response.message ??
              (isRegistrationFlow.value
                  ? 'Mobile number verified.'
                  : 'Login successful'),
        );
      } else {
        showError(response.message ?? 'Invalid OTP');
      }
    } catch (e) {
      showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _navigateAfterAuthentication(String successMessage) async {
    if (module.isManager) {
      Get.offAllNamed(Routes.home);
      showSuccess(successMessage);
      return;
    }

    final access = await Get.find<SubscriptionAccessController>()
        .checkSubscription();
    if (access == SubscriptionAccessState.active) {
      Get.offAllNamed(Routes.home);
    } else {
      Get.offAllNamed(
        Routes.subscriptionPlans,
        arguments: {
          'required': true,
          'registration': isRegistrationFlow.value,
          'statusUnavailable': access == SubscriptionAccessState.unavailable,
        },
      );
    }
    showSuccess(successMessage);
  }

  /// Fetch manager permissions for the logged-in user and persist them.
  /// Called after a successful login to load the manager's module permissions.
  Future<void> fetchManagerPermissions() async {
    try {
      final permissions = await _authRepository.getManagerPermissions();
      module.setManagerPermissions(permissions);
      await _storageService.saveManagerData(
        isManager: permissions.isManager,
        permissions: permissions.permissionsCsv,
      );
    } catch (_) {
      // Non-blocking: keep previously stored values; menu falls back safely
    }
  }

  Future<void> logout() async {
    if (_storageService.isLoggedIn) {
      try {
        await _storageService.clear();
        module.clearManagerPermissions();
        formClear();
        Get.offAllNamed(Routes.login);
        // await _authRepository.logout();
      } catch (e) {
        showError(e.toString());
      }
    }
  }
}
