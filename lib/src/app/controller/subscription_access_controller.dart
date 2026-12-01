import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app_controller.dart';
import '../modules/subscription/model/subscription_model.dart';
import '../modules/subscription/repository/subscription_repository.dart';
import '../routes/app_routes.dart';

enum SubscriptionAccessState {
  unknown,
  checking,
  required,
  active,
  unavailable,
}

class SubscriptionAccessController extends GetxController {
  final SubscriptionRepository _repository = SubscriptionRepository();
  final AppDataController _appData = Get.find<AppDataController>();
  final Rx<SubscriptionAccessState> state = SubscriptionAccessState.unknown.obs;
  final Rx<SubscriptionModel?> currentSubscription = Rx<SubscriptionModel?>(
    null,
  );
  final RxString errorMessage = ''.obs;
  Future<SubscriptionAccessState>? _checkInProgress;
  Future<void>? _requiredDialogInProgress;

  bool get canAccessDashboard =>
      _appData.isManager.value ||
      state.value == SubscriptionAccessState.active ||
      state.value == SubscriptionAccessState.required;

  Future<SubscriptionAccessState> checkSubscription() =>
      _checkInProgress ??= _performCheck().whenComplete(() {
        _checkInProgress = null;
      });

  Future<bool> ensureCanCreate() async {
    final access = await checkSubscription();
    if (access == SubscriptionAccessState.active) return true;
    await _showSubscriptionRequiredDialog();
    return false;
  }

  Future<void> showSubscriptionRequiredDialog() =>
      _showSubscriptionRequiredDialog();

  Future<void> _showSubscriptionRequiredDialog() =>
      _requiredDialogInProgress ??= _presentSubscriptionRequiredDialog()
          .whenComplete(() {
            _requiredDialogInProgress = null;
          });

  Future<void> _presentSubscriptionRequiredDialog() async {
    if (Get.context == null) return;
    final isManager = _appData.isManager.value;
    final couldNotVerify = state.value == SubscriptionAccessState.unavailable;
    await Get.dialog<void>(
      AlertDialog(
        title: Text(isManager ? 'Action unavailable' : 'Subscription required'),
        content: Text(
          isManager
              ? 'Please contact the farm owner to continue.'
              : couldNotVerify
              ? 'We could not verify your subscription. An active plan is '
                    'required to create records. Please check your connection '
                    'or view the available plans.'
              : 'An active, paid subscription is required to create records. '
                    'Subscribe or renew your plan to continue.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back<void>(),
            child: Text(isManager ? 'Close' : 'Not now'),
          ),
          if (!isManager)
            ElevatedButton(
              onPressed: () {
                Get.back();
                Get.toNamed(Routes.subscriptionPlans);
              },
              child: const Text('View plans'),
            ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  Future<SubscriptionAccessState> _performCheck() async {
    state.value = SubscriptionAccessState.checking;
    errorMessage.value = '';
    if (_appData.isManager.value) currentSubscription.value = null;
    try {
      final subscription = await _repository.getCurrentSubscription();
      currentSubscription.value = _appData.isManager.value
          ? null
          : subscription;
      state.value =
          subscription != null &&
              subscription.isActive &&
              DateTime.tryParse(subscription.endDate) != null
          ? SubscriptionAccessState.active
          : SubscriptionAccessState.required;
    } catch (error) {
      errorMessage.value = error.toString().replaceFirst('Exception: ', '');
      state.value = SubscriptionAccessState.unavailable;
    }
    return state.value;
  }

  void markActive() {
    state.value = SubscriptionAccessState.active;
    errorMessage.value = '';
  }
}
