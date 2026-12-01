import 'package:argiot/src/app/modules/subscription/controller/subscription_controller.dart';
import 'package:argiot/src/app/modules/subscription/model/package.dart';
import 'package:argiot/src/app/modules/subscription/model/subscription_model.dart';
import 'package:argiot/src/app/modules/subscription/model/create_order_response.dart';
import 'package:argiot/src/app/modules/subscription/view/widgets/downgrade_selection_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:argiot/src/app/widgets/custom_app_bar.dart';

import '../../../../../core/app_colors.dart';
import '../../../../widgets/page_loading.dart';

class SubscriptionPlansScreen extends StatelessWidget {
  const SubscriptionPlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SubscriptionController>();

    return PopScope(
      canPop: !controller.isRegistrationFlow.value,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: CustomAppBar(
          titleText: controller.isRegistrationFlow.value
              ? 'Choose a Package'
              : 'Package List',
          showBackButton: !controller.isRegistrationFlow.value,
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const PageLoading();
          }

          final allPackages = controller.visiblePackages;

          if (allPackages.isEmpty) {
            return Column(
              children: [
                _buildBillingCycleSelector(controller),
                if (!controller.isRegistrationFlow.value &&
                    controller.isManager)
                  _buildManagerNotice(),
                if (!controller.isRegistrationFlow.value &&
                    controller.currentSubscription.value != null)
                  _buildSubscriptionBanner(
                    controller.currentSubscription.value!,
                  ),
                if (!controller.isRegistrationFlow.value &&
                    controller.latestPendingSubscription != null &&
                    controller.latestPendingSubscription!.id !=
                        controller.currentSubscription.value?.id)
                  _buildPendingPaymentBanner(
                    controller.latestPendingSubscription!,
                  ),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            controller.errorMessage.value.isEmpty
                                ? 'No packages are available for this billing cycle.'
                                : controller.errorMessage.value,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: controller.loadData,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          final selectedPkgId = controller.selectedPackage.value?.id;

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildBillingCycleSelector(controller),
                if (!controller.isRegistrationFlow.value &&
                    controller.isManager)
                  _buildManagerNotice(),
                if (!controller.isRegistrationFlow.value &&
                    controller.currentSubscription.value != null)
                  _buildSubscriptionBanner(
                    controller.currentSubscription.value!,
                  ),
                if (!controller.isRegistrationFlow.value &&
                    controller.latestPendingSubscription != null &&
                    controller.latestPendingSubscription!.id !=
                        controller.currentSubscription.value?.id)
                  _buildPendingPaymentBanner(
                    controller.latestPendingSubscription!,
                  ),
                if (controller.statusUnavailable.value) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const Text(
                          'Could not verify your subscription. Your account is still signed in.',
                          textAlign: TextAlign.center,
                        ),
                        TextButton(
                          onPressed: controller.retrySubscriptionCheck,
                          child: const Text('Retry subscription check'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                SizedBox(
                  height: Get.mediaQuery.size.height * 0.81,
                  child: PageView.builder(
                    controller: controller.packagePageController,
                    itemCount: allPackages.length,
                    onPageChanged: (index) {
                      controller.currentPackagePage.value = index;
                      controller.selectPackage(allPackages[index]);
                    },
                    clipBehavior: Clip.none,
                    itemBuilder: (context, index) {
                      final pkg = allPackages[index];
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                        child: Center(
                          child: _buildPackageCard(
                            pkg,
                            billingCycle: controller.selectedBillingCycle.value,
                            quote: pkg.quoteForCycle(
                              controller.selectedBillingCycle.value,
                            ),
                            isSelected: pkg.id == selectedPkgId,
                            onTap: () {
                              controller.selectPackage(pkg);
                              controller.packagePageController.animateToPage(
                                index,
                                duration: const Duration(milliseconds: 350),
                                curve: Curves.easeOutCubic,
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 60),
              ],
            ),
          );
        }),
        bottomNavigationBar: SafeArea(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Obx(() {
              final package = controller.selectedPackage.value;
              final quote = controller.selectedQuote;
              final isCurrent = quote['is_current'] == true;
              final isScheduled = quote['is_scheduled_switch'] == true;
              final isAlreadyScheduled = quote['is_already_scheduled'] == true;
              final canRenew = controller.canRenewSelectedPlan;
              final canReactivate = controller.canReactivateSelectedPlan;
              final canAct =
                  !controller.isManager &&
                  package != null &&
                  (isAlreadyScheduled ||
                      isScheduled ||
                      canRenew ||
                      canReactivate ||
                      (quote['can_switch'] == true &&
                          package.isCycleActive(
                            controller.selectedBillingCycle.value,
                          )));
              return ElevatedButton(
                onPressed: canAct && !controller.isPayAmountLoading.value
                    ? () => _handleSelectedPlanAction(
                        context,
                        controller,
                        isScheduled: isScheduled,
                        isAlreadyScheduled: isAlreadyScheduled,
                        isRenewal: canRenew,
                        isReactivation: canReactivate,
                      )
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  disabledBackgroundColor: AppColors.disable,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: controller.isPayAmountLoading.value
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.white,
                          ),
                        ),
                      )
                    : Text(
                        _actionLabel(
                          controller,
                          isCurrent: isCurrent,
                          isScheduled: isScheduled,
                          isAlreadyScheduled: isAlreadyScheduled,
                          canRenew: canRenew,
                          canReactivate: canReactivate,
                        ),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Future<void> _handleSwitchPlan(
    BuildContext context,
    SubscriptionController controller, {
    bool isRenewal = false,
  }) async {
    try {
      final package = controller.selectedPackage.value;
      if (package == null) {
        throw Exception('No package selected');
      }
      var orderResponse = await controller.switchPlan(isRenewal: isRenewal);
      if (orderResponse == null) {
        final requirements = controller.downgradeRequirements.value;
        if (requirements == null) return;
        final selection = await _showDowngradeSelectionDialog(
          context,
          requirements,
        );
        if (selection == null) return;
        orderResponse = await controller.switchPlan(
          isRenewal: isRenewal,
          keepFarmIds: selection['farms'],
          keepCropIds: selection['crops'],
        );
        if (orderResponse == null) {
          throw Exception('Farm and crop selection is required.');
        }
      }
      if (orderResponse.amount <= 0) {
        await controller.activateOrderWithoutPayment(
          orderResponse,
          isRenewal: isRenewal,
        );
        return;
      }
      controller.isPayAmountLoading.value = true;
      _openRazorpayCheckout(controller, orderResponse);
    } catch (e) {
      controller.isPayAmountLoading.value = false;
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
      );
    }
  }

  Widget _buildBillingCycleSelector(SubscriptionController controller) {
    const cycles = {
      'monthly': 'Monthly',
      'quarterly': 'Quarterly',
      'yearly': 'Annual',
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: cycles.entries.map((entry) {
          final isSelected = controller.selectedBillingCycle.value == entry.key;
          return ChoiceChip(
            label: Text(entry.value),
            selected: isSelected,
            onSelected: (_) => controller.selectBillingCycle(entry.key),
            selectedColor: AppColors.primary,
            iconTheme: const IconThemeData(color: Colors.white),
            labelStyle: TextStyle(
              color: isSelected ? AppColors.white : AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          );
        }).toList(),
      ),
    );
  }

  Future<Map<String, List<int>>?> _showDowngradeSelectionDialog(
    BuildContext context,
    Map<String, dynamic> requirements,
  ) => showDowngradeSelectionDialog(context, requirements);

  Widget _buildSubscriptionBanner(SubscriptionModel subscription) {
    final isActive = subscription.isActive;
    final isPending = subscription.isPaymentPending;
    final color = isPending
        ? AppColors.warning
        : isActive
        ? AppColors.darkGreen
        : AppColors.textSecondary;
    final title = isActive
        ? 'Active subscription'
        : isPending
        ? 'Payment pending'
        : subscription.isExpired
        ? 'Subscription expired'
        : subscription.displayStatus;
    final details = <String>[
      '${subscription.packageName} (${subscription.billingCycleLabel})',
      if (subscription.endDate.isNotEmpty)
        'Valid until ${subscription.endDate}',
      if (isActive)
        subscription.autoRenew ? 'Auto-renew is on' : 'Auto-renew is off',
      if (subscription.scheduledPackageName?.isNotEmpty == true)
        'Scheduled: ${subscription.scheduledPackageName} '
            '(${subscription.scheduledBillingCycle ?? 'monthly'}) at renewal',
      if (isPending)
        'Complete checkout to activate this package. No payment is recorded yet.',
      if (subscription.isExpired)
        'Choose this package to reactivate it, or select another package.',
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.24)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isActive
                ? Icons.workspace_premium
                : isPending
                ? Icons.pending_actions
                : Icons.info_outline,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  details.join(' · '),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManagerNotice() => Container(
    margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.warning.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.warning.withValues(alpha: 0.25)),
    ),
    child: const Row(
      children: [
        Icon(Icons.info_outline, color: AppColors.warning),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            'Subscription changes are managed by the farm owner.',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildPendingPaymentBanner(SubscriptionModel subscription) =>
      Container(
        margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.warning.withValues(alpha: 0.24),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.pending_actions, color: AppColors.warning),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Payment for ${subscription.packageName} (${subscription.billingCycleLabel}) is pending. If checkout was cancelled, choose a package to try again.',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );

  String _actionLabel(
    SubscriptionController controller, {
    required bool isCurrent,
    required bool isScheduled,
    required bool isAlreadyScheduled,
    required bool canRenew,
    required bool canReactivate,
  }) {
    final package = controller.selectedPackage.value;
    final cycleLabel =
        controller.selectedQuote['target_billing_cycle_label'] ??
        switch (controller.selectedBillingCycle.value) {
          'quarterly' => 'Quarterly',
          'yearly' => 'Annual',
          _ => 'Monthly',
        };
    if (isAlreadyScheduled) return 'Cancel Scheduled Change';
    if (isScheduled) return 'Schedule Plan Change';
    if (controller.isManager) return 'Managed by Farm Owner';
    if (canReactivate) return 'Reactivate ${package?.name ?? 'Package'}';
    if (isCurrent) {
      return canRenew
          ? 'Renew $cycleLabel Subscription'
          : 'Current Plan ($cycleLabel)';
    }
    if (controller.selectedQuote['can_switch'] != true) {
      return 'Plan unavailable';
    }
    if (controller.selectedQuote['action_type'] == 'upgrade') {
      return 'Switch & Upgrade';
    }
    if (controller.isRegistrationFlow.value) return 'Continue';
    return 'Buy ${package?.name ?? 'Plan'} ($cycleLabel)';
  }

  Future<void> _handleSelectedPlanAction(
    BuildContext context,
    SubscriptionController controller, {
    required bool isScheduled,
    required bool isAlreadyScheduled,
    required bool isRenewal,
    required bool isReactivation,
  }) async {
    if (isAlreadyScheduled) {
      final confirmed = await _confirmAction(
        context,
        title: 'Cancel scheduled change?',
        message:
            'Your current plan and billing cycle will remain unchanged at renewal.',
        confirmLabel: 'Cancel scheduled change',
      );
      if (confirmed) await controller.cancelScheduledPlanSwitch();
      return;
    }

    if (isScheduled) {
      final quote = controller.selectedQuote;
      final confirmed = await _confirmAction(
        context,
        title: 'Schedule plan change?',
        message:
            'Your current paid plan remains active through ${quote['end_date_formatted'] ?? 'the end of the billing cycle'}. No payment is charged today.',
        confirmLabel: 'Schedule',
      );
      if (confirmed) await controller.scheduleSelectedPlanSwitch();
      return;
    }

    final package = controller.selectedPackage.value;
    if (package == null) return;
    final quote = controller.selectedQuote;
    final payable = isRenewal
        ? package.priceForCycle(controller.selectedBillingCycle.value)
        : double.tryParse(quote['net_payable']?.toString() ?? '') ??
              package.priceForCycle(controller.selectedBillingCycle.value);
    final credit = isRenewal
        ? 0.0
        : double.tryParse(quote['deduction_credit']?.toString() ?? '') ?? 0;
    final cycleLabel =
        quote['target_billing_cycle_label']?.toString() ??
        controller.selectedBillingCycle.value;
    final confirmed = await _confirmAction(
      context,
      title: isRenewal
          ? 'Renew $cycleLabel subscription?'
          : isReactivation
          ? 'Reactivate ${package.name}?'
          : 'Continue with ${package.name}?',
      message:
          '${package.name} · $cycleLabel\nAmount due today: ₹${payable.toStringAsFixed(0)}'
          '${credit > 0 ? '\nUnused-plan credit applied: ₹${credit.toStringAsFixed(0)}' : ''}',
      confirmLabel: payable > 0 ? 'Proceed to payment' : 'Continue',
    );
    if (confirmed) {
      await _handleSwitchPlan(context, controller, isRenewal: isRenewal);
    }
  }

  Future<bool> _confirmAction(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(confirmLabel),
            ),
          ],
        ),
      ) ??
      false;

  Widget _buildPackageDetailSection(String title, List<String> details) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.heading,
            ),
          ),
          const SizedBox(height: 10),
          if (details.isEmpty)
            const Text(
              'No details listed.',
              style: TextStyle(color: AppColors.textSecondary),
            )
          else
            ...details.map(
              (detail) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      size: 18,
                      color: AppColors.tertiary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        detail,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.4,
                          color: AppColors.slateMid,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      );

  void _openRazorpayCheckout(
    SubscriptionController controller,
    CreateOrderResponse orderResponse,
  ) {
    try {
      var options = {
        'key': orderResponse.keyId,
        'amount': orderResponse.amount,
        'name': 'AgriOT Subscription',
        'order_id': orderResponse.orderId,
        'description':
            '${orderResponse.packageName} (${orderResponse.billingCycleLabel} Subscription)',
        'currency': 'INR',
        'timeout': 300,
        'prefill': {
          'contact': orderResponse.mobileNumber,
          'name': orderResponse.fullName,
        },
      };

      Razorpay razorpay = Razorpay();
      razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (
        PaymentSuccessResponse response,
      ) {
        controller.handlePaymentSuccess(response).catchError((Object error) {
          Get.snackbar(
            'Payment verification failed',
            error.toString(),
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppColors.error,
            colorText: AppColors.white,
          );
        });
      });
      razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (
        PaymentFailureResponse response,
      ) {
        controller.handlePaymentError(response);
      });
      razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (
        ExternalWalletResponse response,
      ) {
        controller.handleExternalWallet(response);
      });

      razorpay.open(options);
    } catch (e) {
      controller.handleCheckoutOpenFailure(e);
    }
  }

  Widget _buildPackageCard(
    Package pkg, {
    required String billingCycle,
    required Map<String, dynamic> quote,
    bool isSelected = false,
    VoidCallback? onTap,
  }) {
    const accentGreen = Color(0xFF10B981);
    const accentAmber = Color(0xFFF59E0B);
    const accentIndigo = Color(0xFF6366F1);

    return AnimatedScale(
      scale: isSelected ? 1.06 : 0.96,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          width: double.infinity,
          height: 560,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? AppColors.darkGreen
                  : AppColors.border.withValues(alpha: 0.5),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? AppColors.darkGreen.withValues(alpha: 0.28)
                    : AppColors.black.withValues(alpha: 0.06),
                blurRadius: isSelected ? 30 : 14,
                spreadRadius: isSelected ? 2 : 0,
                offset: isSelected ? const Offset(0, 14) : const Offset(0, 5),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 20,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                      gradient: LinearGradient(
                        colors: isSelected
                            ? [
                                AppColors.darkGreen,
                                AppColors.darkGreen.withValues(alpha: 0.85),
                              ]
                            : [
                                const Color(0xFF0F172A),
                                const Color(0xFF1E293B),
                              ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.white.withValues(
                                        alpha: 0.18,
                                      ),
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                    child: Text(
                                      pkg.name.toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,

                                        color: AppColors.tertiary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    pkg.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  if (quote['is_current'] == true ||
                                      quote['is_scheduled_switch'] == true ||
                                      quote['is_already_scheduled'] == true)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 5),
                                      child: Text(
                                        quote['is_already_scheduled'] == true
                                            ? 'SCHEDULED CHANGE'
                                            : quote['is_scheduled_switch'] ==
                                                  true
                                            ? 'AVAILABLE AT RENEWAL'
                                            : 'CURRENT PLAN',
                                        style: const TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.tertiary,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  pkg.formattedPriceForCycle(billingCycle),
                                  style: const TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.tertiary,
                                  ),
                                ),
                                Text(
                                  '/ ${quote['unit_label'] ?? billingCycle}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Card Body
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (quote['is_current'] != true &&
                                quote['is_scheduled_switch'] != true &&
                                quote['is_already_scheduled'] != true &&
                                quote['can_switch'] != true &&
                                (quote['block_reason']?.toString().isNotEmpty ??
                                    false)) ...[
                              Text(
                                quote['block_reason'].toString(),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.error,
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                            if (quote['is_scheduled_switch'] == true) ...[
                              Text(
                                'Starts ${quote['effective_date_formatted'] ?? 'at renewal'}; no payment is due today.',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkGreen,
                                ),
                              ),
                              const SizedBox(height: 10),
                            ] else if (quote['can_switch'] == true &&
                                quote['is_current'] != true) ...[
                              Text(
                                'Due today: ₹${(double.tryParse(quote['net_payable']?.toString() ?? '') ?? pkg.priceForCycle(billingCycle)).toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.darkGreen,
                                ),
                              ),
                              if ((double.tryParse(
                                        quote['deduction_credit']?.toString() ??
                                            '',
                                      ) ??
                                      0) >
                                  0)
                                Text(
                                  'Includes ₹${(double.tryParse(quote['deduction_credit']?.toString() ?? '') ?? 0).toStringAsFixed(0)} unused-plan credit.',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              const SizedBox(height: 10),
                            ],
                            if (pkg.description.trim().isNotEmpty) ...[
                              Text(
                                pkg.description.trim(),
                                textAlign: TextAlign.justify,
                                style: const TextStyle(
                                  fontSize: 13,
                                  height: 1.4,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                            Row(
                              children: [
                                Expanded(
                                  child: _buildColorfulMetricTile(
                                    title: 'Land',
                                    value: pkg.myLand.isEmpty
                                        ? 'N/A'
                                        : pkg.myLand,
                                    icon: Icons.landscape_rounded,
                                    accentColor: accentGreen,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildColorfulMetricTile(
                                    title: 'Crop',
                                    value: pkg.myCrop.isEmpty
                                        ? 'N/A'
                                        : pkg.myCrop,
                                    icon: Icons.eco_rounded,
                                    accentColor: accentAmber,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildColorfulMetricTile(
                                    title: 'User',
                                    value: pkg.myUsers.isEmpty
                                        ? 'N/A'
                                        : pkg.myUsers,
                                    icon: Icons.group_rounded,
                                    accentColor: accentIndigo,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    const Color(
                                      0xFF0284C7,
                                    ).withValues(alpha: 0.08),
                                    const Color(
                                      0xFF06B6D4,
                                    ).withValues(alpha: 0.12),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(
                                    0xFF0284C7,
                                  ).withValues(alpha: 0.2),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.verified_rounded,
                                    size: 18,
                                    color: Color(0xFF0284C7),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Acre support: ${pkg.maxAcreSupport.isEmpty ? 'Not specified' : pkg.maxAcreSupport}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF0369A1),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            _buildPackageDetailSection('Modules', pkg.modules),
                            const SizedBox(height: 10),
                            _buildPackageDetailSection(
                              'Package Features',
                              pkg.features,
                            ),
                            const SizedBox(height: 10),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              Positioned(
                left: -70,
                bottom: 10,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        accentAmber.withAlpha(30),
                        accentGreen.withAlpha(30),
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                right: -70,
                bottom: 230,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        accentGreen.withAlpha(30),
                        accentAmber.withAlpha(30),
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Custom Helper for Vibrant Color-Coded Limit Badges
  Widget _buildColorfulMetricTile({
    required String title,
    required String value,
    required IconData icon,
    required Color accentColor,
  }) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
    decoration: BoxDecoration(
      color: accentColor.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: accentColor.withValues(alpha: 0.2), width: 1),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: accentColor),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: accentColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: accentColor,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );
}
