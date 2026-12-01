import 'package:argiot/src/app/modules/manager/controller/advance_controller.dart';
import 'package:argiot/src/app/modules/manager/model/advance_model.dart';
import 'package:argiot/src/app/routes/app_routes.dart';
import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:argiot/src/core/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class AdvanceDetailView extends StatefulWidget {
  const AdvanceDetailView({super.key});

  @override
  State<AdvanceDetailView> createState() => _AdvanceDetailViewState();
}

class _AdvanceDetailViewState extends State<AdvanceDetailView> {
  late AdvanceRecord _advance;

  AdvanceController get _controller => Get.find<AdvanceController>();

  @override
  void initState() {
    super.initState();
    _advance = Get.arguments as AdvanceRecord;
  }

  @override
  Widget build(BuildContext context) => Obx(() {
    final advance = _controller.advances.firstWhere(
      (item) => item.id == _advance.id,
      orElse: () => _advance,
    );
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(titleText: 'Advance Details'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE9EEF2)),
              ),
              child: Column(
                children: [
                  _statusBadge(advance.paymentStatus),
                  const SizedBox(height: 12),
                  Text(
                    '₹${advance.amount}',
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Advance #${advance.id}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _detailsCard(advance),
            const SizedBox(height: 12),
            _balanceCard(advance),
            const SizedBox(height: 12),
            _paymentHistoryCard(advance.paymentHistory),
            if (advance.description.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              _descriptionCard(advance.description),
            ],
            if (advance.documentFile?.isNotEmpty == true) ...[
              const SizedBox(height: 12),
              _attachmentCard(advance),
            ],
            const SizedBox(height: 16),
            if (advance.isPaid)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lock_outline, color: AppColors.textSecondary),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'This advance is settled via payroll and can no longer be edited.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final updated = await Get.toNamed<AdvanceRecord>(
                      Routes.advanceEdit,
                      arguments: advance,
                    );
                    if (updated != null && mounted) {
                      setState(() => _advance = updated);
                    }
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit Advance'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  });

  Widget _detailsCard(AdvanceRecord advance) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFE9EEF2)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ADVANCE INFORMATION',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 14),
        _detailRow(Icons.person_outline, 'Staff Member', advance.staffLabel),
        const Divider(height: 20),
        _detailRow(Icons.calendar_today_outlined, 'Payment Date', advance.date),
        const Divider(height: 20),
        _detailRow(
          Icons.account_balance_wallet_outlined,
          'Payment Type',
          advance.paymentMethod,
        ),
      ],
    ),
  );

  Widget _balanceCard(AdvanceRecord advance) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFE9EEF2)),
    ),
    child: Column(
      children: [
        _detailRow(
          Icons.account_balance_wallet_outlined,
          'Total Advance',
          '₹${advance.amount}',
        ),
        const Divider(height: 20),
        _detailRow(
          Icons.payments_outlined,
          'Amount Recovered',
          '₹${advance.totalPaidAmount}',
        ),
        const Divider(height: 20),
        _detailRow(
          Icons.account_balance_outlined,
          'Remaining Balance',
          '₹${advance.remainingBalance}',
        ),
      ],
    ),
  );

  Widget _paymentHistoryCard(List<AdvancePaymentRecord> history) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFE9EEF2)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PAYMENT HISTORY',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        if (history.isEmpty)
          const Text(
            'No payroll recovery recorded.',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          )
        else
          ...history.map(
            (payment) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFEFF6FF),
                child: Icon(
                  Icons.payments_outlined,
                  color: AppColors.primary,
                  size: 19,
                ),
              ),
              title: Text(
                '₹${payment.amount}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              subtitle: Text(
                [
                  payment.paymentDate,
                  if (payment.paymentMethod.isNotEmpty)
                    payment.paymentMethod,
                  if (payment.payrollId != null)
                    'Payroll #${payment.payrollId}',
                ].join(' · '),
              ),
              trailing: Text(
                payment.status == 'completed' ? 'Recovered' : payment.status,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF16A34A),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _descriptionCard(String description) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFE9EEF2)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'DESCRIPTION',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          description,
          style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
        ),
      ],
    ),
  );

  Widget _attachmentCard(AdvanceRecord advance) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFE9EEF2)),
    ),
    child: Row(
      children: [
        const Icon(Icons.receipt_long_outlined, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            advance.documentFileName.isEmpty
                ? 'Bill / Receipt'
                : advance.documentFileName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        TextButton(
          onPressed: () => _openAttachment(advance.documentFile!),
          child: const Text('View'),
        ),
      ],
    ),
  );

  Widget _detailRow(IconData icon, String label, String value) => Row(
    children: [
      Icon(icon, size: 19, color: AppColors.primary),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ),
      Flexible(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    ],
  );

  Widget _statusBadge(String status) {
    final isFullyPaid = status == 'Fully Paid';
    final isPartiallyPaid = status == 'Partially Paid';
    final color = isFullyPaid
        ? const Color(0xFF16A34A)
        : isPartiallyPaid
        ? const Color(0xFF2563EB)
        : const Color(0xFFD97706);
    return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      status,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    ),
  );
  }

  Future<void> _openAttachment(String fileUrl) async {
    final uri = Uri.tryParse(fileUrl);
    if (uri == null || !uri.hasScheme) {
      Get.snackbar(
        'Unable to open attachment',
        'The saved attachment URL is invalid.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        Get.snackbar(
          'Unable to open attachment',
          'No app could open this bill or receipt.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } on PlatformException catch (error) {
      Get.snackbar(
        'Unable to open attachment',
        error.message ?? error.code,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
