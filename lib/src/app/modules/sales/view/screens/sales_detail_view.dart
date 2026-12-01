import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:argiot/src/app/modules/sales/controller/sales_detail_controller.dart';
import 'package:argiot/src/app/modules/sales/model/sales_transaction_model.dart';

import '../../../../../core/app_colors.dart';
import '../../../../../core/app_style.dart';

class SalesDetailView extends GetView<SalesDetailController> {
  const SalesDetailView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: const CustomAppBar(titleText: 'Sale Details', showBackButton: true),
    body: SafeArea(
      child: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF10B981)),
          );
        }
        if (controller.error.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Color(0xFF94A3B8),
                ),
                const SizedBox(height: 12),
                Text(
                  controller.error.value,
                  style: const TextStyle(color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => controller.fetchTransactionDetail(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        final tx = controller.transaction.value;
        if (tx == null) {
          return const Center(child: Text('Transaction not found'));
        }
        return _buildContent(tx, context);
      }),
    ),
  );

  Widget _buildContent(SalesTransaction tx, BuildContext context) {
    final color = _parseColor(tx.categoryColor);
    final date = tx.closeDate.length >= 10
        ? tx.closeDate.substring(0, 10)
        : tx.closeDate;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      child: Column(
        children: [
          // Hero Amount Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: AppStyle.decoration,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        tx.category,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          date,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  tx.formattedAmount,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                if (tx.description.isNotEmpty)
                  Text(
                    tx.description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Sale Summary (like website)
          if (tx.subtotalValuation != tx.amountValue ||
              tx.gstAmount > 0 ||
              tx.discountAmount > 0 ||
              tx.commissionAmount > 0) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: AppStyle.decoration,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SALE SUMMARY',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF94A3B8),
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildAmountRow(
                    'Subtotal Valuation',
                    '₹${tx.subtotalValuation.toStringAsFixed(2)}',
                    const Color(0xFF374151),
                  ),
                  if (tx.gstAmount > 0) ...[
                    const SizedBox(height: 8),
                    _buildAmountRow(
                      'GST',
                      '+ ₹${tx.gstAmount.toStringAsFixed(2)}',
                      const Color(0xFF374151),
                    ),
                  ],
                  if (tx.discountAmount > 0) ...[
                    const SizedBox(height: 8),
                    _buildAmountRow(
                      'Discount',
                      '- ₹${tx.discountAmount.toStringAsFixed(2)}',
                      const Color(0xFFEF4444),
                    ),
                  ],
                  if (tx.commissionAmount > 0) ...[
                    const SizedBox(height: 8),
                    _buildAmountRow(
                      'Commission',
                      '- ₹${tx.commissionAmount.toStringAsFixed(2)}',
                      const Color(0xFFF59E0B),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],

          // Amount Breakdown
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: AppStyle.decoration,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AMOUNT BREAKDOWN',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF94A3B8),
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 12),
                _buildAmountRow(
                  'Net Total',
                  '₹${tx.amountValue.abs().toStringAsFixed(2)}',
                  const Color(0xFF374151),
                ),
                if (tx.balanceDue != null && tx.balanceDue! > 0) ...[
                  const SizedBox(height: 8),
                  _buildAmountRow(
                    'Outstanding Balance',
                    '₹${tx.balanceDue!.toStringAsFixed(2)}',
                    const Color(0xFFEF4444),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Transaction Details
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: AppStyle.decoration,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TRANSACTION DETAILS',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF94A3B8),
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 12),
                _buildDetailTile(
                  icon: Icons.category_rounded,
                  label: 'Category',
                  value: tx.category,
                  iconColor: const Color(0xFFF59E0B),
                ),
                if (tx.farmName != null && tx.farmName!.isNotEmpty)
                  _buildDetailTile(
                    icon: Icons.landscape_rounded,
                    label: 'Farm Land',
                    value: tx.farmName!,
                    iconColor: const Color(0xFF10B981),
                  ),
                if (tx.buyerName != null && tx.buyerName!.isNotEmpty)
                  _buildDetailTile(
                    icon: Icons.store_rounded,
                    label: 'Buyer',
                    value: tx.buyerName!,
                    iconColor: const Color(0xFF6366F1),
                  ),
                _buildDetailTile(
                  icon: Icons.payment_rounded,
                  label: 'Payment Method',
                  value: tx.paymentMethod.isNotEmpty ? tx.paymentMethod : '—',
                  iconColor: const Color(0xFF8B5CF6),
                ),
                if (tx.quantity != null && tx.quantity!.isNotEmpty)
                  _buildDetailTile(
                    icon: Icons.straighten_rounded,
                    label: 'Quantity & Unit',
                    value: '${tx.quantity} ${tx.unit ?? ''}',
                    iconColor: const Color(0xFF0D9488),
                  ),
                if (tx.status.isNotEmpty)
                  _buildDetailTile(
                    icon: Icons.info_outline_rounded,
                    label: 'Status',
                    value: tx.status,
                    iconColor: const Color(0xFF64748B),
                  ),
              ],
            ),
          ),

          // Recurring Section
          if (tx.isRecurring) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: AppStyle.decoration.copyWith(
                color: const Color(0xFFFEF3C7),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.repeat_rounded,
                        size: 18,
                        color: AppColors.warning,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'RECURRING SALE',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFD97706),
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (tx.repeatCycle != null)
                    _buildDetailRow('Repeat Cycle', tx.repeatCycle!),
                  if (tx.reminderType != null)
                    _buildDetailRow('Reminder', tx.reminderType!),
                  if (tx.reminderCustomDate != null &&
                      tx.reminderCustomDate!.isNotEmpty)
                    _buildDetailRow('Custom Date', tx.reminderCustomDate!),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildAmountRow(String label, String value, Color valueColor) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
      ),
      Text(
        value,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: valueColor,
        ),
      ),
    ],
  );

  Widget _buildDetailTile({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildDetailRow(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF92400E)),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF92400E),
          ),
        ),
      ],
    ),
  );

  Color _parseColor(String hex) {
    hex = hex.replaceFirst('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }
}
