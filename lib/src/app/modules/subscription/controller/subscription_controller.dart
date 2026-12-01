import 'package:argiot/src/app/modules/subscription/model/subscription_model.dart';
import 'package:argiot/src/app/modules/subscription/model/package.dart';
import 'package:argiot/src/app/modules/subscription/model/package_list_response.dart';
import 'package:argiot/src/app/modules/subscription/model/create_order_response.dart';

import 'package:argiot/src/app/modules/subscription/repository/subscription_repository.dart';
import 'package:argiot/src/app/controller/storage_service.dart';
import 'package:argiot/src/app/controller/subscription_access_controller.dart';
import 'package:argiot/src/app/controller/module_management_controller.dart';
import 'package:argiot/src/app/routes/app_routes.dart';
import 'package:get/get.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:argiot/src/app/service/utils/pop_messages.dart';
import 'package:flutter/material.dart';

class SubscriptionController extends GetxController {
  static const int historyPageSize = 15;

  final SubscriptionRepository repository = SubscriptionRepository();
  final Rx<SubscriptionModel?> currentSubscription = Rx<SubscriptionModel?>(
    null,
  );
  final Rxn<Map<String, dynamic>> downgradeRequirements =
      Rxn<Map<String, dynamic>>();
  final RxList<SubscriptionModel> historyItems = <SubscriptionModel>[].obs;
  final RxBool historyHasMore = true.obs;
  final RxBool historyLoadingMore = false.obs;
  final Rx<PackageListResponse?> packages = Rx<PackageListResponse?>(null);
  final Rx<Package?> selectedPackage = Rx<Package?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isPayAmountLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isRegistrationFlow = false.obs;
  final RxBool statusUnavailable = false.obs;
  final RxString selectedBillingCycle = 'monthly'.obs;
  final PageController packagePageController = PageController(
    viewportFraction: 0.84,
  );
  final RxInt currentPackagePage = 0.obs;

  int _historyPage = 0;
  bool _historyFetching = false;
  bool _currentSubscriptionLookupSucceeded = false;
  bool _historyLoaded = false;
  CreateOrderResponse? _pendingOrder;
  bool _pendingOrderIsRenewal = false;

  bool get isManager =>
      Get.isRegistered<ModuleManagementController>() &&
      Get.find<ModuleManagementController>().isManager;

  List<Package> get visiblePackages {
    final cycle = selectedBillingCycle.value;
    return (packages.value?.results ?? const <Package>[]).where((package) {
      final quote = package.quoteForCycle(cycle);
      return package.isCycleActive(cycle) ||
          quote['is_current'] == true ||
          quote['is_scheduled_switch'] == true ||
          quote['is_already_scheduled'] == true;
    }).toList();
  }

  SubscriptionController();

  @override
  void onClose() {
    packagePageController.dispose();
    super.onClose();
  }

  @override
  void onInit() {
    super.onInit();
    final arguments = Get.arguments;
    isRegistrationFlow.value =
        arguments is Map &&
        (arguments['registration'] == true || arguments['required'] == true);
    statusUnavailable.value =
        arguments is Map && arguments['statusUnavailable'] == true;
    loadData();
  }

  Future<void> loadData() async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = '';

    try {
      if (isRegistrationFlow.value) {
        await loadPackages();
      } else {
        await loadCurrentSubscription();
        await loadHistory(refresh: true);
        if (_currentSubscriptionLookupSucceeded &&
            currentSubscription.value == null &&
            _historyLoaded) {
          currentSubscription.value = _historyFallbackSubscription;
        }
        await loadPackages();
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> retrySubscriptionCheck() async {
    final access = await Get.find<SubscriptionAccessController>()
        .checkSubscription();
    statusUnavailable.value = access == SubscriptionAccessState.unavailable;
    if (access == SubscriptionAccessState.active) {
      Get.offAllNamed(Routes.home);
    }
  }

  Future<void> loadCurrentSubscription() async {
    try {
      final response = await repository.getCurrentSubscription();
      _currentSubscriptionLookupSucceeded = true;
      currentSubscription.value = response;
    } catch (e) {
      _currentSubscriptionLookupSucceeded = false;
    }
  }

  SubscriptionModel? get _historyFallbackSubscription {
    for (final item in historyItems) {
      if (item.isPaymentSettled) return item;
    }
    for (final item in historyItems) {
      if (item.isPaymentPending) return item;
    }
    return null;
  }

  SubscriptionModel? get latestPendingSubscription {
    for (final item in historyItems) {
      if (item.isPaymentPending &&
          item.subscriptionStatus.toLowerCase() == 'pending') {
        return item;
      }
    }
    return null;
  }

  Future<void> loadHistory({bool refresh = false}) async {
    if (_historyFetching) return;
    if (!refresh && !historyHasMore.value) return;
    _historyFetching = true;
    if (refresh) {
      _historyPage = 0;
      historyHasMore.value = true;
    }
    try {
      final response = await repository.getSubscriptionHistory(
        page: _historyPage + 1,
        pageSize: historyPageSize,
      );
      _historyPage += 1;
      if (refresh) {
        historyItems.assignAll(response.results);
      } else {
        historyItems.addAll(response.results);
      }
      _historyLoaded = true;
      historyHasMore.value = historyItems.length < response.count;
    } catch (e) {
      if (!refresh) {
        errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      }
    } finally {
      _historyFetching = false;
      historyLoadingMore.value = false;
    }
  }

  void loadMoreHistory() {
    if (isLoading.value ||
        historyLoadingMore.value ||
        _historyFetching ||
        !historyHasMore.value) {
      return;
    }
    historyLoadingMore.value = true;
    loadHistory();
  }

  Future<void> loadPackages() async {
    try {
      final response = await repository.getPackages();
      final availablePackages = response.results
          .where((package) => package.isActive)
          .toList();
      packages.value = PackageListResponse(
        count: availablePackages.length,
        next: null,
        previous: null,
        results: availablePackages,
      );

      final subscription = currentSubscription.value;
      selectedBillingCycle.value = subscription?.billingCycle ?? 'monthly';
      Package? preferredPackage;
      if (subscription != null) {
        for (final package in availablePackages) {
          if (package.id == subscription.packageId) {
            preferredPackage = package;
            break;
          }
        }
      }
      preferredPackage ??= _firstPackageForCycle(
        availablePackages,
        selectedBillingCycle.value,
      );
      selectedPackage.value = preferredPackage;
      _alignPageToSelectedPackage();
    } catch (e) {
      throw Exception('Failed to load packages: ${e.toString()}');
    }
  }

  void selectPackage(Package package) {
    final quote = package.quoteForCycle(selectedBillingCycle.value);
    if (!package.isCycleActive(selectedBillingCycle.value) &&
        quote['is_current'] != true &&
        quote['is_scheduled_switch'] != true &&
        quote['is_already_scheduled'] != true) {
      return;
    }
    selectedPackage.value = package;
    _alignPageToSelectedPackage();
  }

  void selectBillingCycle(String cycle) {
    if (!const {'monthly', 'quarterly', 'yearly'}.contains(cycle)) return;
    selectedBillingCycle.value = cycle;
    final selected = selectedPackage.value;
    if (selected == null || !visiblePackages.any((p) => p.id == selected.id)) {
      selectedPackage.value = _firstPackageForCycle(visiblePackages, cycle);
    }
    _alignPageToSelectedPackage();
  }

  Package? _firstPackageForCycle(List<Package> available, String cycle) {
    for (final package in available) {
      final quote = package.quoteForCycle(cycle);
      if (package.isCycleActive(cycle) &&
          (quote['can_switch'] == true || quote['is_current'] == true)) {
        return package;
      }
    }
    return null;
  }

  void _alignPageToSelectedPackage() {
    final selectedId = selectedPackage.value?.id;
    if (selectedId == null) return;
    final index = visiblePackages.indexWhere(
      (package) => package.id == selectedId,
    );
    if (index < 0) return;
    currentPackagePage.value = index;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (packagePageController.hasClients &&
          packagePageController.page?.round() != index) {
        packagePageController.jumpToPage(index);
      }
    });
  }

  Map<String, dynamic> get selectedQuote =>
      selectedPackage.value?.quoteForCycle(selectedBillingCycle.value) ??
      const {};

  bool get canRenewSelectedPlan {
    final quote = selectedQuote;
    final remainingDays = quote['remaining_days'];
    return currentSubscription.value?.isActive == true &&
        quote['is_current'] == true &&
        remainingDays is num &&
        remainingDays >= 0 &&
        remainingDays <= 2 &&
        quote['is_target_free_trial'] != true;
  }

  bool get canReactivateSelectedPlan {
    final subscription = currentSubscription.value;
    return subscription?.isExpired == true &&
        selectedPackage.value?.id == subscription?.packageId &&
        selectedQuote['can_switch'] == true &&
        selectedQuote['is_target_free_trial'] != true;
  }

  Future<CreateOrderResponse?> switchPlan({
    bool isRenewal = false,
    List<int>? keepFarmIds,
    List<int>? keepCropIds,
  }) async {
    final package = selectedPackage.value;
    if (package == null) throw Exception('No package selected');
    if (isPayAmountLoading.value) {
      throw Exception('A subscription action is already in progress.');
    }
    isPayAmountLoading.value = true;
    try {
      final orderResponse = await repository.switchPlan(
        packageId: package.id,
        billingCycle: selectedBillingCycle.value,
        isRenewal: isRenewal,
        keepFarmIds: keepFarmIds,
        keepCropIds: keepCropIds,
      );
      if (orderResponse['requires_selection'] == true) {
        downgradeRequirements.value = orderResponse;
        return null;
      }
      if (orderResponse['success'] != true) {
        throw Exception(
          orderResponse['error']?.toString() ??
              'Could not initialize the subscription order.',
        );
      }
      final parsedOrder = CreateOrderResponse.fromJson(orderResponse);
      downgradeRequirements.value = null;
      _pendingOrder = parsedOrder;
      _pendingOrderIsRenewal = isRenewal;
      return parsedOrder;
    } catch (e) {
      throw Exception('Failed to initialize payment: ${e.toString()}');
    } finally {
      isPayAmountLoading.value = false;
    }
  }

  Future<void> handlePaymentSuccess(PaymentSuccessResponse response) async {
    isPayAmountLoading.value = true;
    try {
      final order = _pendingOrder;
      final packageId = order?.packageId ?? selectedPackage.value?.id;
      if (packageId == null || packageId <= 0) {
        throw Exception('Could not identify the selected subscription.');
      }
      await repository.verifyPayment(
        razorpayPaymentId: response.paymentId ?? '',
        razorpayOrderId: response.orderId ?? order?.orderId ?? '',
        razorpaySignature: response.signature ?? '',
        packageId: packageId,
        billingCycle: order?.billingCycle ?? selectedBillingCycle.value,
        isRenewal: _pendingOrderIsRenewal,
        selectionToken: order?.selectionToken ?? '',
      );

      _pendingOrder = null;
      _pendingOrderIsRenewal = false;
      if (isRegistrationFlow.value) {
        await Get.find<StorageService>().updateLoginState(true);
        Get.find<SubscriptionAccessController>().markActive();
        showSuccess('Package activated successfully.');
        Get.offAllNamed(Routes.home);
        return;
      }

      // Reload data after successful payment
      await loadData();

      Get.back(result: true);
    } catch (e) {
      errorMessage.value = 'Payment verification failed: ${e.toString()}';
      rethrow;
    } finally {
      isPayAmountLoading.value = false;
    }
  }

  Future<void> activateFreePackage() async {
    final package = selectedPackage.value;
    if (package == null) throw Exception('No package selected');
    isPayAmountLoading.value = true;
    try {
      final orderData = await repository.switchPlan(
        packageId: package.id,
        billingCycle: selectedBillingCycle.value,
      );
      if (orderData['success'] != true ||
          orderData['requires_selection'] == true) {
        throw Exception(
          orderData['error']?.toString() ??
              'Could not initialize the subscription order.',
        );
      }
      final order = CreateOrderResponse.fromJson(orderData);
      _pendingOrder = order;
      _pendingOrderIsRenewal = false;
      await repository.verifyPayment(
        razorpayPaymentId: 'pay_free_mock',
        razorpayOrderId: order.orderId,
        razorpaySignature: 'free_tier_bypass',
        packageId: order.packageId,
        billingCycle: order.billingCycle,
        selectionToken: order.selectionToken,
      );
      _pendingOrder = null;
      if (isRegistrationFlow.value) {
        await Get.find<StorageService>().updateLoginState(true);
        Get.find<SubscriptionAccessController>().markActive();
        showSuccess('Package activated successfully.');
        Get.offAllNamed(Routes.home);
      } else {
        await loadData();
        Get.back(result: true);
      }
    } finally {
      isPayAmountLoading.value = false;
    }
  }

  Future<void> activateOrderWithoutPayment(
    CreateOrderResponse order, {
    bool isRenewal = false,
  }) async {
    isPayAmountLoading.value = true;
    _pendingOrder = order;
    _pendingOrderIsRenewal = isRenewal;
    try {
      await repository.verifyPayment(
        razorpayPaymentId: 'pay_free_mock',
        razorpayOrderId: order.orderId,
        razorpaySignature: 'free_tier_bypass',
        packageId: order.packageId,
        billingCycle: order.billingCycle,
        isRenewal: isRenewal,
        selectionToken: order.selectionToken,
      );
      _pendingOrder = null;
      _pendingOrderIsRenewal = false;
      await _finishSuccessfulActivation();
    } catch (e) {
      errorMessage.value = 'Subscription activation failed: ${e.toString()}';
      rethrow;
    } finally {
      isPayAmountLoading.value = false;
    }
  }

  Future<void> scheduleSelectedPlanSwitch() async {
    final package = selectedPackage.value;
    if (package == null) throw Exception('No package selected');
    isPayAmountLoading.value = true;
    try {
      final result = await repository.schedulePlanSwitch(
        packageId: package.id,
        billingCycle: selectedBillingCycle.value,
      );
      showSuccess(result['message']?.toString() ?? 'Plan change scheduled.');
      await loadData();
    } catch (e) {
      showError(e.toString());
    } finally {
      isPayAmountLoading.value = false;
    }
  }

  Future<void> cancelScheduledPlanSwitch() async {
    isPayAmountLoading.value = true;
    try {
      final result = await repository.cancelScheduledSwitch();
      showSuccess(
        result['message']?.toString() ?? 'Scheduled plan change cancelled.',
      );
      await loadData();
    } catch (e) {
      showError(e.toString());
    } finally {
      isPayAmountLoading.value = false;
    }
  }

  Future<void> _finishSuccessfulActivation() async {
    if (isRegistrationFlow.value) {
      await Get.find<StorageService>().updateLoginState(true);
      Get.find<SubscriptionAccessController>().markActive();
      showSuccess('Package activated successfully.');
      Get.offAllNamed(Routes.home);
      return;
    }
    await loadData();
    Get.back(result: true);
  }

  Future<void> handlePaymentError(PaymentFailureResponse response) async {
    final order = _pendingOrder;
    final paymentError =
        'Payment failed: ${response.message ?? 'Unknown error'}';
    try {
      if (order != null && order.orderId.isNotEmpty) {
        await repository.reportPaymentStatus(
          razorpayOrderId: order.orderId,
          status: 'failed',
        );
      }
    } catch (e) {
      errorMessage.value = '$paymentError Payment status update failed: $e';
      showError(errorMessage.value);
    } finally {
      _pendingOrder = null;
      _pendingOrderIsRenewal = false;
      isPayAmountLoading.value = false;
    }
    errorMessage.value = paymentError;
    showError(paymentError);
  }

  void handleExternalWallet(ExternalWalletResponse response) {
    isPayAmountLoading.value = false;
    errorMessage.value =
        'External wallet selected: ${response.walletName ?? 'Unknown wallet'}';
  }

  Future<void> handleCheckoutOpenFailure(Object error) async {
    final order = _pendingOrder;
    var message = 'Could not open payment checkout: $error';
    try {
      if (order != null && order.orderId.isNotEmpty) {
        await repository.reportPaymentStatus(
          razorpayOrderId: order.orderId,
          status: 'failed',
        );
      }
    } catch (statusError) {
      message = '$message Payment status update failed: $statusError';
    } finally {
      _pendingOrder = null;
      _pendingOrderIsRenewal = false;
      isPayAmountLoading.value = false;
    }
    errorMessage.value = message;
    showError(message);
  }
}
