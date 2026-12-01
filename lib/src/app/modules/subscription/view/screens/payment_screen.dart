import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:argiot/src/app/modules/subscription/controller/subscription_controller.dart';
import 'package:argiot/src/app/modules/subscription/model/package.dart';
import 'package:argiot/src/app/service/utils/pop_messages.dart';
import 'package:argiot/src/app/modules/subscription/view/widgets/downgrade_selection_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../../../../widgets/page_loading.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SubscriptionController>();

    return Scaffold(
      appBar: const CustomAppBar(titleText: 'payment'),
      body: Obx(() {
        final selectedPackage = controller.selectedPackage.value;
        if (selectedPackage == null) {
          return const Center(child: Text('no_package_selected'));
        }
        final quote = controller.selectedQuote;
        final canRenew = controller.canRenewSelectedPlan;
        final payable = canRenew
            ? selectedPackage.priceForCycle(controller.selectedBillingCycle.value)
            : double.tryParse(quote['net_payable']?.toString() ?? '') ??
                  selectedPackage.priceForCycle(
                    controller.selectedBillingCycle.value,
                  );
        final canReactivate = controller.canReactivateSelectedPlan;
        final canPay =
            !controller.isManager &&
            (canRenew ||
            canReactivate ||
            (quote['can_switch'] == true &&
                selectedPackage.isCycleActive(
                  controller.selectedBillingCycle.value,
                )));

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (controller.isManager)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Subscription changes are managed by the farm owner.',
                    textAlign: TextAlign.center,
                  ),
                ),
              Card(
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('selected_plan', style: Get.textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            selectedPackage.name,
                            style: Get.textTheme.titleMedium,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${selectedPackage.formattedPriceForCycle(controller.selectedBillingCycle.value)} / ${quote['target_billing_cycle_label'] ?? controller.selectedBillingCycle.value}',
                            style: Get.textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('payment_summary', style: Get.textTheme.titleLarge),
                      const SizedBox(height: 16),
                      _buildPaymentRow(
                        'plan_price',
                        selectedPackage.formattedPriceForCycle(
                          controller.selectedBillingCycle.value,
                        ),
                      ),
                      if (!canRenew &&
                          (double.tryParse(
                                quote['deduction_credit']?.toString() ?? '',
                              ) ??
                              0) >
                              0)
                        _buildPaymentRow(
                          'unused_plan_credit',
                          'Credit applied: ${NumberFormat.currency(
                            symbol: '₹',
                            decimalDigits: 0,
                          ).format(quote['deduction_credit'])}',
                        ),
                      const Divider(),
                      _buildPaymentRow(
                        'total_amount',
                        NumberFormat.currency(
                          symbol: '₹',
                          decimalDigits: 0,
                        ).format(
                          payable,
                        ),
                        isTotal: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              if (controller.isLoading.value ||
                  controller.isPayAmountLoading.value)
                const PageLoading()
              else
                ElevatedButton(
                  onPressed: canPay
                      ? () => _initiatePayment(
                          context,
                          controller,
                          selectedPackage,
                        )
                      : null,
                  child: Text(
                    payable <= 0
                        ? 'Continue'
                        : 'proceed_to_payment',
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildPaymentRow(
    String label,
    String value, {
    bool isTotal = false,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal ? Get.textTheme.titleMedium : Get.textTheme.bodyLarge,
        ),
        Text(
          value,
          style: isTotal ? Get.textTheme.titleMedium : Get.textTheme.bodyLarge,
        ),
      ],
    ),
  );

  Future<void> _initiatePayment(
    BuildContext context,
    SubscriptionController controller,
    Package package,
  ) async {
    try {
      final isRenewal = controller.canRenewSelectedPlan;
      var order = await controller.switchPlan(isRenewal: isRenewal);
      if (order == null) {
        final requirements = controller.downgradeRequirements.value;
        if (requirements == null) return;
        final selection = await showDowngradeSelectionDialog(
          context,
          requirements,
        );
        if (selection == null) return;
        order = await controller.switchPlan(
          isRenewal: isRenewal,
          keepFarmIds: selection['farms'],
          keepCropIds: selection['crops'],
        );
      }
      if (order == null) return;
      if (order.amount <= 0) {
        await controller.activateOrderWithoutPayment(
          order,
          isRenewal: isRenewal,
        );
        return;
      }

      final razorpay = Razorpay();
      razorpay.on(
        Razorpay.EVENT_PAYMENT_SUCCESS,
        controller.handlePaymentSuccess,
      );
      razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, controller.handlePaymentError);
      razorpay.on(
        Razorpay.EVENT_EXTERNAL_WALLET,
        controller.handleExternalWallet,
      );

      final options = {
        'key': order.keyId,
        'name': 'app_name',
        'description':
            '${package.name} (${order.billingCycleLabel} Subscription)',
        'order_id': order.orderId,
        'amount': order.amount,
        'currency': 'INR',
        'prefill': {
          'contact': order.mobileNumber,
          'name': order.fullName,
        },
        'theme': {
          'color': Get.theme.colorScheme.primary.toARGB32().toRadixString(16),
        },
      };

      controller.isPayAmountLoading.value = true;
      try {
        razorpay.open(options);
      } catch (e) {
        await controller.handleCheckoutOpenFailure(e);
      }
    } catch (e) {
      controller.isPayAmountLoading.value = false;
      showError(e.toString());
    }
  }
}
