import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import '../../../../../core/app_colors.dart';
import '../../../../service/utils/utils.dart';
import '../../controller/customer_detail_controller.dart';
import '../../model/trade_customer_model.dart';
import '../../model/trade_sales_transaction_model.dart';
import '../../model/trade_outstanding_model.dart';

class CustomerDetailView extends GetView<CustomerDetailController> {
  const CustomerDetailView({super.key});

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isNotEmpty && parts[0].isNotEmpty) {
      if (parts.length > 1 && parts[1].isNotEmpty) {
        return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      }
      return parts[0][0].toUpperCase();
    }
    return '?';
  }

  Color _avatarColor(String name) {
    const colors = [
      Color(0xFF3B82F6),
      Color(0xFF6366F1),
      Color(0xFF8B5CF6),
      Color(0xFFEC4899),
      Color(0xFF10B981),
      Color(0xFFF59E0B),
    ];
    return colors[name.hashCode.abs() % colors.length];
  }

  Future<void> _callCustomer(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _sendEmail(String email) async {
    final uri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: CustomAppBar(
      titleText: 'Customer Detail',
      showBackButton: true,
      actions: [
        Obx(() {
          final c = controller.customer.value;
          if (c == null) return const SizedBox.shrink();
          return IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Get.toNamed('/trade-customer-add', arguments: c);
            },
          );
        }),
        Obx(() {
          final c = controller.customer.value;
          if (c == null) return const SizedBox.shrink();
          return IconButton(
            icon: const Icon(Icons.delete_outline, color: Color(0xFFEF4444)),
            onPressed: () => _confirmDelete(c),
          );
        }),
      ],
    ),
    body: Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.error.value.isNotEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: Color(0xFFEF4444),
              ),
              const SizedBox(height: 12),
              Text(controller.error.value),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: controller.fetchCustomer,
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      }
      final customer = controller.customer.value;
      if (customer == null) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Customer not found',
                style: TextStyle(color: AppColors.slate),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => Get.back(),
                child: const Text('Go Back'),
              ),
            ],
          ),
        );
      }
      return Column(
        children: [
          _buildHeader(customer),
          _buildTabs(),
          Expanded(child: _buildTabContent(customer)),
        ],
      );
    }),
  );

  Widget _buildHeader(TradeCustomer customer) {
    final isActive = customer.status == 'Active';
    final statusColor = isActive
        ? const Color(0xFF10B981)
        : const Color(0xFFEF4444);
    final statusBg = isActive
        ? const Color(0xFFD1FAE5)
        : const Color(0xFFFEE2E2);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      color: Colors.white,
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: _avatarColor(customer.name),
            child: Text(
              _initials(customer.name),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.heading,
                  ),
                ),
                if (customer.companyName.isNotEmpty)
                  Text(
                    customer.companyName,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.slate,
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: BorderRadius.circular(100),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(radius: 3, backgroundColor: statusColor),
                const SizedBox(width: 4),
                Text(
                  customer.status.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    final tabs = ['Contact Details', 'Sales History', 'Outstanding'];
    return Container(
      color: Colors.white,
      child: Row(
        children: tabs.asMap().entries.map((entry) {
          final i = entry.key;
          final label = entry.value;
          final isActive = controller.selectedTab.value == i;
          return Expanded(
            child: GestureDetector(
              onTap: () => controller.selectedTab.value = i,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isActive ? AppColors.primary : Colors.transparent,
                      width: 2.5,
                    ),
                  ),
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isActive ? AppColors.primary : AppColors.slate,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTabContent(TradeCustomer customer) {
    switch (controller.selectedTab.value) {
      case 1:
        return _buildSalesHistory();
      case 2:
        return _buildOutstanding();
      case 0:
      default:
        return _buildContactDetails(customer);
    }
  }

  Widget _buildContactDetails(TradeCustomer customer) => SingleChildScrollView(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Column(
      children: [
        _buildSectionHeader('CONTACT INFORMATION'),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppColors.heading.withValues(alpha: 0.03),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              InkWell(
                onTap: () => _callCustomer(customer.contactNumber),
                borderRadius: BorderRadius.circular(8),
                child: _buildModernRow(
                  icon: Icons.phone_outlined,
                  iconColor: const Color(0xFF10B981),
                  label: 'Contact Number',
                  value: customer.contactNumber,
                  trailing: const Icon(
                    Icons.call,
                    size: 18,
                    color: Color(0xFF10B981),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(height: 1, color: Color(0xFFF1F5F9)),
              ),
              if (customer.email != null && customer.email!.isNotEmpty)
                InkWell(
                  onTap: () => _sendEmail(customer.email!),
                  borderRadius: BorderRadius.circular(8),
                  child: _buildModernRow(
                    icon: Icons.email_outlined,
                    iconColor: const Color(0xFF3B82F6),
                    label: 'Email',
                    value: customer.email!,
                    trailing: const Icon(
                      Icons.mail_outline,
                      size: 18,
                      color: Color(0xFF3B82F6),
                    ),
                  ),
                ),
              if (customer.email != null && customer.email!.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                ),
              _buildModernRow(
                icon: Icons.location_on_outlined,
                iconColor: const Color(0xFFF59E0B),
                label: 'Address',
                value:
                    customer.address.isNotEmpty &&
                        !customer.address.contains('|')
                    ? customer.address
                    : (customer.formattedAddress.isNotEmpty
                          ? customer.formattedAddress
                          : 'Not provided'),
              ),
              if (customer.state.isNotEmpty ||
                  customer.stateName.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                ),
                _buildModernRow(
                  icon: Icons.map_outlined,
                  iconColor: const Color(0xFF8B5CF6),
                  label: 'State / District',
                  value:
                      '${customer.stateName.isNotEmpty ? customer.stateName : customer.state}${customer.districtName.isNotEmpty ? ', ${customer.districtName}' : (customer.district.isNotEmpty ? ', ${customer.district}' : '')}',
                ),
              ],
              if (customer.pincode.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                ),
                _buildModernRow(
                  icon: Icons.pin_drop_outlined,
                  iconColor: const Color(0xFFEC4899),
                  label: 'Pincode',
                  value: customer.pincode,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (customer.gstNumber.isNotEmpty ||
            customer.documentType.isNotEmpty) ...[
          _buildSectionHeader('BUSINESS DETAILS'),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.heading.withValues(alpha: 0.03),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                if (customer.gstNumber.isNotEmpty) ...[
                  _buildModernRow(
                    icon: Icons.receipt_long_outlined,
                    iconColor: const Color(0xFF0F9D6C),
                    label: 'GST Number',
                    value: customer.gstNumber,
                  ),
                  if (customer.documentType.isNotEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                    ),
                ],
                if (customer.documentType.isNotEmpty)
                  _buildModernRow(
                    icon: Icons.description_outlined,
                    iconColor: const Color(0xFF6366F1),
                    label: 'Document Type',
                    value: customer.documentType,
                    trailing: InkWell(
                      onTap: () {
                        if (customer.documentFile?.isNotEmpty ?? false) {
                          openDocument(
                            customer.documentFile!,
                            type: customer.documentType,
                          );
                        } else {
                          Get.snackbar(
                            'No Document',
                            'No document available for this customer.',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.white,
                            colorText: const Color(0xFFEF4444),
                          );
                        }
                      },
                      child: const Icon(
                        Icons.open_in_new,
                        size: 18,
                        color: Color(0xFFF97316),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (customer.outstanding > 0) ...[
          _buildSectionHeader('FINANCIAL'),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.heading.withValues(alpha: 0.03),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: _buildModernRow(
              icon: Icons.monetization_on_outlined,
              iconColor: const Color(0xFFF97316),
              label: 'Outstanding Amount',
              value: '₹${customer.outstanding}',
            ),
          ),
          const SizedBox(height: 16),
        ],
      ],
    ),
  );

  Widget _buildSalesHistory() => Obx(() {
    if (controller.isLoadingTransactions.value) {
      return const Center(child: CircularProgressIndicator());
    }
    final items = controller.transactions.value.results;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'SALES (${controller.transactions.value.count})',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.slate,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            _buildEmptyState(
              icon: Icons.receipt_long_outlined,
              message: 'No sales history yet',
              subtitle: 'Completed sales will appear here',
            )
          else
            ...items.map(
              (t) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _buildTransactionCard(t),
              ),
            ),
        ],
      ),
    );
  });

  Widget _buildOutstanding() => Obx(() {
    if (controller.isLoadingOutstandings.value) {
      return const Center(child: CircularProgressIndicator());
    }
    final items = controller.outstandings.value.results;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'OUTSTANDING (${controller.outstandings.value.count})',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.slate,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            _buildEmptyState(
              icon: Icons.check_circle_outline,
              message: 'No outstanding invoices',
              subtitle: 'All invoices are paid',
            )
          else
            ...items.map(
              (o) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _buildOutstandingCard(o),
              ),
            ),
        ],
      ),
    );
  });

  Widget _buildEmptyState({
    required IconData icon,
    required String message,
    required String subtitle,
  }) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(32),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      children: [
        Icon(icon, size: 40, color: const Color(0xFFCCCCCC)),
        const SizedBox(height: 8),
        Text(
          message,
          style: const TextStyle(fontSize: 14, color: AppColors.slate),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 11, color: Color(0xFFCCCCCC)),
        ),
      ],
    ),
  );

  Widget _buildTransactionCard(TradeSalesTransaction tx) {
    final isIncome = !tx.isOutflow;
    final date = tx.closeDate.length >= 10
        ? tx.closeDate.substring(0, 10)
        : tx.closeDate;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Row(
        children: [
          Container(
            height: 40,
            width: 4,
            decoration: BoxDecoration(
              color: isIncome
                  ? const Color(0xFF10B981)
                  : const Color(0xFFEF4444),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.description,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.heading,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        tx.category,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.slate,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      date,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.slate,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(
            '₹${tx.amountValue.abs().toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isIncome
                  ? const Color(0xFF10B981)
                  : const Color(0xFFEF4444),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutstandingCard(TradeOutstanding o) {
    Color statusColor;
    switch (o.status.toLowerCase()) {
      case 'paid':
        statusColor = const Color(0xFF10B981);
        break;
      case 'partial':
        statusColor = const Color(0xFFF59E0B);
        break;
      case 'overdue':
        statusColor = const Color(0xFFEF4444);
        break;
      default:
        statusColor = const Color(0xFF6B7280);
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  o.invoiceNo,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.heading,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  o.status.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(fontSize: 10, color: AppColors.slate),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '₹${o.amountTotal.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.heading,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 24),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Paid',
                    style: TextStyle(fontSize: 10, color: AppColors.slate),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '₹${o.amountPaid.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF10B981),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 24),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Balance',
                    style: TextStyle(fontSize: 10, color: AppColors.slate),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '₹${o.balanceDue.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: o.balanceDue > 0
                          ? const Color(0xFFF59E0B)
                          : const Color(0xFF10B981),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (o.dueDate.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  size: 12,
                  color: Color(0xFF9CA3AF),
                ),
                const SizedBox(width: 4),
                Text(
                  'Due: ${o.dueDate}',
                  style: const TextStyle(fontSize: 11, color: AppColors.slate),
                ),
              ],
            ),
          ],
          if (o.balanceDue > 0) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: Obx(
                () => ElevatedButton.icon(
                  onPressed: controller.settlingIds.contains(o.id)
                      ? null
                      : () => _showSettleSheet(o),
                  icon: controller.settlingIds.contains(o.id)
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.payments_outlined, size: 18),
                  label: Text(
                    controller.settlingIds.contains(o.id)
                        ? 'Settling...'
                        : 'Settle Now',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(
                      0xFF10B981,
                    ).withValues(alpha: 0.6),
                    disabledForegroundColor: Colors.white70,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showSettleSheet(TradeOutstanding o) {
    String paymentType = 'full';
    String paymentMethod = 'Cash';
    final amountController = TextEditingController(
      text: o.balanceDue.toStringAsFixed(2),
    );
    final notesController = TextEditingController();

    showModalBottomSheet(
      context: Get.context!,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setState) => Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Settle Payment',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close, color: Color(0xFF6B7280)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                o.invoiceNo,
                style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
              ),
              Text(
                'Balance Due: ₹${o.balanceDue.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFEF4444),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Payment Type',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          paymentType = 'full';
                          amountController.text = o.balanceDue.toStringAsFixed(
                            2,
                          );
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: paymentType == 'full'
                              ? const Color(0xFFECFDF5)
                              : const Color(0xFFF9FAFB),
                          border: Border.all(
                            color: paymentType == 'full'
                                ? const Color(0xFF10B981)
                                : const Color(0xFFE5E7EB),
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: paymentType == 'full'
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFF9CA3AF),
                              size: 24,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Full Payment',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: paymentType == 'full'
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          paymentType = 'partial';
                          amountController.text = '';
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: paymentType == 'partial'
                              ? const Color(0xFFFFFBEB)
                              : const Color(0xFFF9FAFB),
                          border: Border.all(
                            color: paymentType == 'partial'
                                ? const Color(0xFFF59E0B)
                                : const Color(0xFFE5E7EB),
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.edit_note_rounded,
                              color: paymentType == 'partial'
                                  ? const Color(0xFFF59E0B)
                                  : const Color(0xFF9CA3AF),
                              size: 24,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Partial Payment',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: paymentType == 'partial'
                                    ? const Color(0xFFF59E0B)
                                    : const Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (paymentType == 'partial') ...[
                const SizedBox(height: 12),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Amount',
                    prefixText: '₹ ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFF59E0B)),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              const Text(
                'Payment Method',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['Cash', 'UPI', 'Bank Transfer', 'Cheque', 'Other']
                    .map((method) {
                      final isSelected = paymentMethod == method;
                      return GestureDetector(
                        onTap: () => setState(() => paymentMethod = method),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFF79D4E).withValues(alpha: 0.1)
                                : const Color(0xFFF9FAFB),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFFF79D4E)
                                  : const Color(0xFFE5E7EB),
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            method,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? const Color(0xFFF79D4E)
                                  : const Color(0xFF6B7280),
                            ),
                          ),
                        ),
                      );
                    })
                    .toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesController,
                decoration: InputDecoration(
                  labelText: 'Notes (optional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFF79D4E)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: controller.settlingIds.contains(o.id)
                      ? null
                      : () {
                          final amt =
                              double.tryParse(amountController.text) ?? 0;
                          if (amt <= 0) {
                            Get.snackbar(
                              'Error',
                              'Please enter a valid amount',
                            );
                            return;
                          }
                          controller.settleOutstanding(
                            outstandingId: o.id,
                            paymentType: paymentType,
                            amountPaid: amt,
                            paymentMethod: paymentMethod,
                            notes: notesController.text,
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF79D4E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: controller.settlingIds.contains(o.id)
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Pay ${paymentType == 'full' ? '₹${o.balanceDue.toStringAsFixed(2)}' : '₹${amountController.text}'}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              SizedBox(height: MediaQuery.of(ctx).viewInsets.bottom),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(TradeCustomer customer) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Customer'),
        content: Text(
          'Are you sure you want to delete ${customer.name}?\n\nThis action cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.deleteCustomer();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) => Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: AppColors.slate,
          letterSpacing: 1.2,
        ),
      ),
    ),
  );

  Widget _buildModernRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    Widget? trailing,
  }) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: iconColor),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.slate,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.heading,
              ),
            ),
          ],
        ),
      ),
      if (trailing != null)
        Padding(padding: const EdgeInsets.only(top: 10), child: trailing),
    ],
  );
}
