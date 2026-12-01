import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:argiot/src/app/routes/app_routes.dart';
import 'package:argiot/src/app/widgets/searchable_dropdown.dart';
import '../../../../../core/app_colors.dart';
import '../../../../service/utils/utils.dart';
import '../../controller/labour_force_detail_controller.dart';
import '../../model/advance_model.dart';
import '../../model/payroll_model.dart';
import 'package:flutter_avif/flutter_avif.dart';

class LabourForceDetailScreen extends GetView<LabourForceDetailController> {
  const LabourForceDetailScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: const CustomAppBar(
      titleText: 'Worker Profile',
      showBackButton: true,
    ),
    body: Obx(() {
      if (controller.isLoadingStaff.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.staffLoadError.value.isNotEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  controller.staffLoadError.value,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: controller.loadStaffDetails,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        );
      }
      return Column(
        children: [
          _headerCard(),
          const SizedBox(height: 12),
          _tabBar(),
          Expanded(child: _tabContent()),
        ],
      );
    }),
    floatingActionButton: Obx(() {
      if (controller.isLoadingStaff.value ||
          controller.staffLoadError.value.isNotEmpty ||
          controller.selectedTab.value != 1 ||
          controller.staff.isSuspended) {
        return const SizedBox.shrink();
      }
      return FloatingActionButton.extended(
        onPressed: () => _showAddAdvanceSheet(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add, size: 20),
        label: const Text(
          'Add Advance',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      );
    }),
  );

  void _showAddAdvanceSheet(BuildContext context) {
    final amountCtrl = TextEditingController();
    final descriptionCtrl = TextEditingController();
    final paymentMethod = 'Bank Transfer Wire'.obs;
    final paymentDate = DateTime.now().obs;
    final selectedAttachmentPath = RxnString();
    final selectedAttachmentName = ''.obs;
    final methods = [
      'Bank Transfer Wire',
      'Hard Cash Handout',
      'Instant UPI / PhonePe',
      'Certified Paper Cheque',
    ];

    Future<void> pickAttachment() async {
      try {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: const [
            'pdf',
            'png',
            'jpg',
            'jpeg',
            'webp',
            'doc',
            'docx',
            'xls',
            'xlsx',
          ],
        );
        if (result == null || result.files.isEmpty) return;

        final file = result.files.single;
        if (file.size > 10 * 1024 * 1024) {
          Get.snackbar(
            'Attachment too large',
            'Choose a bill or receipt up to 10 MB.',
            snackPosition: SnackPosition.BOTTOM,
          );
          return;
        }
        final path = file.path;
        if (path == null || path.isEmpty) {
          Get.snackbar(
            'Attachment unavailable',
            'Choose a file that can be accessed by the app.',
            snackPosition: SnackPosition.BOTTOM,
          );
          return;
        }
        selectedAttachmentPath.value = path;
        selectedAttachmentName.value = file.name;
      } on PlatformException catch (error) {
        Get.snackbar(
          'Unable to select attachment',
          error.message ?? error.code,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }

    Future<void> pickPaymentDate() async {
      final selected = await showDatePicker(
        context: context,
        initialDate: paymentDate.value,
        firstDate: DateTime(1),
        lastDate: DateTime(9999),
      );
      if (selected != null) {
        paymentDate.value = DateTime(
          selected.year,
          selected.month,
          selected.day,
        );
      }
    }

    Get.bottomSheet(
      isScrollControlled: true,
      Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          20 + MediaQuery.of(context).padding.bottom,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      controller.staff.name.isNotEmpty
                          ? controller.staff.name[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          controller.staff.name.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          controller.staff.role,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Payment Date *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                () => OutlinedButton.icon(
                  onPressed: pickPaymentDate,
                  icon: const Icon(Icons.calendar_today_outlined, size: 16),
                  label: Text(
                    DateFormat('dd MMM yyyy').format(paymentDate.value),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    alignment: Alignment.centerLeft,
                    foregroundColor: AppColors.textPrimary,
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Advance Amount (₹) *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  TextInputFormatter.withFunction((oldValue, newValue) {
                    final value = newValue.text;
                    if (!RegExp(r'^\d{0,5}(\.\d{0,2})?$').hasMatch(value)) {
                      return oldValue;
                    }
                    final parsed = double.tryParse(value);
                    return parsed == null || parsed <= 99999
                        ? newValue
                        : oldValue;
                  }),
                ],
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.currency_rupee_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  hintText: '0',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Payment Method',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                () => SearchableDropdown<String>(
                  value: paymentMethod.value,
                  displayItem: (m) => m,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                  ),
                  items: methods
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) => paymentMethod.value = v!,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Description',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: descriptionCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Optional notes...',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Bill / Receipt Attachment',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Obx(() {
                final hasAttachment =
                    selectedAttachmentPath.value?.isNotEmpty == true;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.attach_file,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hasAttachment
                                  ? selectedAttachmentName.value
                                  : 'Choose a bill or receipt',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Text(
                              'PDF, image or Office document (max 10 MB)',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (hasAttachment)
                        IconButton(
                          onPressed: () {
                            selectedAttachmentPath.value = null;
                            selectedAttachmentName.value = '';
                          },
                          icon: const Icon(
                            Icons.close,
                            size: 18,
                            color: Color(0xFFEF4444),
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                        )
                      else
                        TextButton(
                          onPressed: pickAttachment,
                          child: const Text('Choose'),
                        ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: Obx(
                  () => ElevatedButton(
                    onPressed: controller.isSubmittingAdvance.value
                        ? null
                        : () => _submitAdvance(
                            context,
                            amountCtrl,
                            paymentMethod.value,
                            paymentDate.value,
                            descriptionCtrl.text.trim(),
                            selectedAttachmentPath.value,
                          ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: controller.isSubmittingAdvance.value
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Pay Advance',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitAdvance(
    BuildContext context,
    TextEditingController amountCtrl,
    String method,
    DateTime date,
    String description,
    String? documentFilePath,
  ) async {
    final amountStr = amountCtrl.text.trim();
    final amount = double.tryParse(amountStr);
    if (amount == null || !amount.isFinite || amount <= 0) {
      Get.snackbar(
        'Invalid Amount',
        'Please enter an advance amount greater than 0.',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      return;
    }
    if (amount > 99999) {
      Get.snackbar(
        'Invalid Amount',
        'Maximum advance amount allowed is ₹99,999.',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      return;
    }
    try {
      await controller.createAdvance(
        amount: amount.toString(),
        paymentMethod: method,
        date: date,
        description: description,
        documentFilePath: documentFilePath,
      );
      if (context.mounted) Get.back();
      Get.snackbar(
        'Success',
        'Advance of ₹$amount issued to ${controller.staff.name}.',
        backgroundColor: AppColors.primary,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    }
  }

  Widget _headerCard() => Obx(() {
    final s = controller.staff;
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.deepOrangeAccent.withAlpha(200),
            child: (s.profileImage != null && s.profileImage!.isNotEmpty)
                ? ClipOval(
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child:
                          s.profileImage!
                              .toLowerCase()
                              .split('?')
                              .first
                              .endsWith('.avif')
                          ? AvifImage.network(
                              s.profileImage!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Center(
                                    child: Text(
                                      _initials(s.name),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                            )
                          : Image.network(
                              s.profileImage!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Center(
                                    child: Text(
                                      _initials(s.name),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                            ),
                    ),
                  )
                : Text(
                    _initials(s.name),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.name.toUpperCase(),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                  letterSpacing: 0.5,
                ),
              ),

              if (s.designation != null) ...[
                const SizedBox(height: 4),
                Text(
                  s.role,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Active',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: s.isActive
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                    Transform.scale(
                      scale: 0.75,
                      child: Switch(
                        value: s.isActive,
                        onChanged: (_) => controller.toggleStatus(),
                        activeThumbColor: AppColors.primary,
                        activeTrackColor: AppColors.primary.withValues(
                          alpha: 0.3,
                        ),
                      ),
                    ),
                    Text(
                      'Suspended',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: !s.isActive
                            ? const Color(0xFFDC2626)
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  });

  Widget _tabBar() {
    final tabs = ['Details', 'Advances', 'Payouts', 'Pending Payouts'];
    return Container(
      color: Colors.white,
      child: Obx(
        () => Row(
          children: List.generate(tabs.length, (i) {
            final selected = controller.selectedTab.value == i;
            return Expanded(
              child: GestureDetector(
                onTap: () => controller.selectedTab.value = i,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: selected
                            ? AppColors.primary
                            : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                  ),
                  child: Text(
                    tabs[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: tabs.length > 3 ? 12 : 14,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _tabContent() => Obx(() {
    switch (controller.selectedTab.value) {
      case 0:
        return _detailsTab();
      case 1:
        return _advancesTab();
      case 2:
        return _payoutsTab();
      case 3:
        return _pendingPayoutsTab();
      default:
        return const SizedBox.shrink();
    }
  });

  Widget _detailsTab() {
    final s = controller.staff;
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 12),
          _section('WORK DETAILS', [
            if (s.designation != null)
              _buildDetailRow(
                Icons.work_outline,
                'Designation',
                s.designationName?.isNotEmpty == true
                    ? s.designationName!
                    : 'Designation #${s.designation}',
              ),
            if (s.salaryFrequency != null && s.salaryFrequency!.isNotEmpty)
              _buildDetailRow(
                Icons.schedule,
                'Salary Frequency',
                s.salaryFrequency!,
              ),
            if (s.salary != null && s.salary!.isNotEmpty)
              _buildDetailRow(
                Icons.account_balance_wallet_outlined,
                'Salary',
                '₹${s.salary}',
              ),
            _buildDetailRow(
              Icons.admin_panel_settings_outlined,
              'Manager Access',
              s.isManager ? 'Yes' : 'No',
            ),
          ]),
          const SizedBox(height: 12),
          _section('PERSONAL INFORMATION', [
            _buildDetailRow(
              Icons.person_outline_rounded,
              'Gender',
              s.gender ?? 'N/A',
            ),
            _buildDetailRow(
              Icons.calendar_today_outlined,
              'Date of Birth',
              s.dateOfBirth ?? 'N/A',
            ),
            _buildDetailRow(Icons.phone_outlined, 'Mobile', s.mobileNumber),
            if (s.address != null && s.address!.isNotEmpty)
              _buildDetailRow(
                Icons.location_on_outlined,
                'Address',
                s.address!,
              ),
          ]),
          const SizedBox(height: 12),
          _section('DOCUMENTS', [
            if (s.documentType != null)
              _buildDetailRow(
                Icons.description_outlined,
                'Document Type',
                s.documentType!,
              ),
            if (s.documentFile != null && s.documentFile!.isNotEmpty)
              _buildDetailRow(
                Icons.attach_file,
                'Document File',
                'Uploaded',
                onView: () => openDocument(s.documentFile!),
              ),
          ]),
          if (s.isRoleManager && s.permissions.isNotEmpty) ...[
            const SizedBox(height: 12),
            _section('MODULE PERMISSIONS', [
              _buildPermissionsRow(s.permissions),
            ]),
          ],
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _advancesTab() => Obx(() {
    if (controller.isLoadingAdvances.value) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.advances.isEmpty) {
      return const Center(
        child: Text(
          'No advances found',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: controller.advances.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) => _advanceCard(controller.advances[i]),
    );
  });

  Widget _advanceCard(AdvanceRecord a) {
    final isPaid = a.isPaid;
    final isPartiallyPaid = a.paymentStatus == 'Partially Paid';
    final statusColor = isPaid
        ? AppColors.primary
        : isPartiallyPaid
        ? const Color(0xFF2563EB)
        : const Color(0xFFD97706);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        await Get.toNamed(Routes.advanceDetail, arguments: a);
        await controller.fetchAdvances();
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                isPaid
                    ? Icons.check_circle_outline
                    : isPartiallyPaid
                    ? Icons.timelapse_outlined
                    : Icons.pending_outlined,
                color: statusColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '₹${a.amount}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    a.date,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${a.paymentStatus} · Balance ₹${a.remainingBalance}',
                    style: TextStyle(
                      fontSize: 11,
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (a.paymentMethod.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      a.paymentMethod,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return '?';
  }

  Widget _payoutsTab() => Obx(() {
    if (controller.isLoadingPayouts.value) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.payouts.isEmpty) {
      return const Center(
        child: Text(
          'No payouts found',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: controller.payouts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) => _payoutCard(controller.payouts[i]),
    );
  });

  Widget _pendingPayoutsTab() => Obx(() {
    if (controller.isLoadingPendingPayouts.value) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.pendingPayoutError.value.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                controller.pendingPayoutError.value,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: controller.fetchPendingPayouts,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    if (controller.pendingPayouts.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle_outline,
              color: AppColors.primary,
              size: 44,
            ),
            SizedBox(height: 10),
            Text(
              'No unpaid attendance records',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: controller.fetchPendingPayouts,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE)],
              ),
              border: Border.all(color: const Color(0xFFBFDBFE)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TOTAL PENDING PAYOUT',
                        style: TextStyle(
                          color: Color(0xFF1E40AF),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        NumberFormat.currency(
                          locale: 'en_IN',
                          symbol: '₹',
                          decimalDigits: 2,
                        ).format(controller.pendingPayoutAmount.value),
                        style: const TextStyle(
                          color: Color(0xFF1D4ED8),
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${controller.pendingPayouts.length} unpaid attendance days',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.payments_outlined,
                    color: Color(0xFF2563EB),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ...controller.pendingPayouts.map(_pendingPayoutCard),
        ],
      ),
    );
  });

  Widget _pendingPayoutCard(PendingPayoutRecord record) {
    final isFullDay = record.status == 'P';
    final statusColor = isFullDay
        ? const Color(0xFF16A34A)
        : const Color(0xFFD97706);
    final statusBackground = isFullDay
        ? const Color(0xFFECFDF5)
        : const Color(0xFFFFFBEB);
    final parsedDate = DateTime.tryParse(record.date);
    final dateLabel = parsedDate == null
        ? record.date
        : DateFormat('d MMM, yyyy').format(parsedDate);

    return Container(
      key: ValueKey(record.id),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: statusBackground,
            child: Icon(Icons.calendar_today_rounded, color: statusColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dateLabel,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 7,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: statusBackground,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isFullDay ? 'Present' : 'Half Day',
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      isFullDay ? 'Full Day' : 'Half Day (0.5)',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                NumberFormat.currency(
                  locale: 'en_IN',
                  symbol: '₹',
                  decimalDigits: 2,
                ).format(record.earned),
                style: const TextStyle(
                  color: Color(0xFF1D4ED8),
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'UNPAID',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _payoutCard(PayrollRecord p) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFDCFCE7),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.payments_outlined,
            color: AppColors.primary,
            size: 22,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.month,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  _labelChip('₹${p.netPay}', AppColors.primary),
                  const SizedBox(width: 8),
                  _labelChip(
                    p.paymentMethod,
                    AppColors.textSecondary.withValues(alpha: 0.3),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              if (p.advanceDeductionDouble > 0)
                Text(
                  'Advance: -₹${p.advanceDeduction}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFFDC2626),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              if (p.incentivesDouble > 0)
                Text(
                  'Incentive: +₹${p.incentives}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              // const SizedBox(height: 2),
              // Text(
              //   p.paidOn,
              //   style: const TextStyle(
              //     fontSize: 12,
              //     color: AppColors.textSecondary,
              //   ),
              // ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _labelChip(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
    ),
  );

  Widget _section(String title, List<Widget> rows) => Container(
    width: double.infinity,
    color: Colors.white,
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 16),
        ...rows
            .expand(
              (row) => [
                const Divider(height: 24, color: AppColors.border),
                row,
              ],
            )
            .skip(1),
      ],
    ),
  );

  Widget _buildDetailRow(
    IconData icon,
    String title,
    String value, {
    VoidCallback? onView,
  }) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 20, color: AppColors.textSecondary),
      const SizedBox(width: 16),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      if (onView != null) ...[const SizedBox(width: 8), _viewAction(onView)],
    ],
  );

  Widget _viewAction(VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(26),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primary.withAlpha(77)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.visibility_outlined, size: 14, color: AppColors.primary),
          SizedBox(width: 6),
          Text(
            'View',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildPermissionsRow(List<dynamic> permissions) {
    if (permissions.contains('ALL')) {
      return _buildDetailRow(
        Icons.vpn_key_outlined,
        'Module Access',
        'All Modules',
      );
    }
    final perms = permissions.map((p) => p.toString()).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: perms
          .map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      p,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
