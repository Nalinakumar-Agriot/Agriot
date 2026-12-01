import 'package:argiot/src/app/modules/expense/model/vendor_model.dart';
import 'package:argiot/src/app/widgets/searchable_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../../../../core/quick_add_bottom_sheet.dart';
import '../../../../../core/quick_add_utils.dart';
import '../../../../widgets/custom_app_bar.dart';
import '../../../../widgets/inputfiled_lable_text.dart';
import '../../../registration/model/dropdown_item.dart';
import '../../controller/manager_add_expense_controller.dart';
import '../../model/land.dart';

class ManagerAddExpenseScreen extends GetView<ManagerAddExpenseController> {
  ManagerAddExpenseScreen({super.key});

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: const CustomAppBar(
      titleText: 'Add Farm Expense',
      showBackButton: true,
    ),
    body: Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildExpenseTypeAndVendorSection(context),
                  const SizedBox(height: 8),
                  _buildFarmAndSectorSection(),
                  const SizedBox(height: 8),
                  _buildDescriptionAndInventorySection(),
                  const SizedBox(height: 8),
                  _buildPricingAndFinancialSection(context),
                  const SizedBox(height: 8),
                  _buildDateAndPaymentSection(),
                  const SizedBox(height: 8),
                  _buildRecurringSection(),
                  const SizedBox(height: 8),
                  _buildAttachBillSection(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
    bottomNavigationBar: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: _buildFooter(),
    ),
  );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 1: EXPENSE CATEGORY & VENDOR
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildExpenseTypeAndVendorSection(BuildContext context) =>
      _buildSectionCard(
        icon: Icons.category_rounded,
        iconColor: AppColors.primary,
        title: 'Category & Vendor Source',
        subtitle: 'Classify transaction type and associate vendor supplier',
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLabelWithQuickAdd(
                'Expense Type ',
                isRequired: true,
                onQuickAdd: () => _showQuickAddExpenseType(context),
              ),
              const SizedBox(height: 5),
              Obx(() {
                final items = controller.expenseTypes
                    .map((t) => t['name'] as String)
                    .toList();
                return _buildDropdown<String>(
                  value: controller.selectedExpenseType.value.isEmpty
                      ? null
                      : controller.selectedExpenseType.value,
                  hint: controller.isLoadingExpenseTypes.value
                      ? 'Loading types...'
                      : 'Select Expense Type',
                  items: items,
                  onChanged: (v) {
                    if (v != null) controller.selectedExpenseType.value = v;
                  },
                );
              }),
            ],
          ),
          const SizedBox(height: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLabelWithQuickAdd(
                'Select Vendor',
                onQuickAdd: () => _showQuickAddVendor(context),
              ),
              const SizedBox(height: 5),
              Obx(
                () => _buildDropdown<Vendor>(
                  value: controller.selectedVendor.value,
                  hint: controller.vendors.isEmpty
                      ? 'No vendors yet (Quick Add above)'
                      : 'Choose Vendor',
                  items: controller.vendors,
                  itemLabel: (v) => v.vendorName,
                  onChanged: (v) => controller.selectedVendor.value = v,
                ),
              ),
            ],
          ),
        ],
      );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 2: FARM & FIELD SECTOR
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildFarmAndSectorSection() => _buildSectionCard(
    icon: Icons.agriculture_rounded,
    iconColor: AppColors.primary,
    title: 'Land Allocation & Sector',
    subtitle: 'Assign expense to target farm and associated crop split',
    children: [
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const InputfiledLableText('Target Farm ', isRequired: true),
                const SizedBox(height: 5),
                Obx(
                  () => _buildDropdown<Land>(
                    value: controller.selectedFarm.value,
                    hint: controller.isLoadingFarms.value
                        ? 'Loading farms...'
                        : 'Select Farm',
                    items: controller.farms,
                    isLoading: controller.isLoadingFarms.value,
                    itemLabel: (f) =>
                        '${f.name} (${f.measurementValue.toStringAsFixed(0)} Ac)',
                    onChanged: (v) => controller.onFarmChanged(v),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const InputfiledLableText('Associated Crop Field'),
                const SizedBox(height: 5),
                Obx(
                  () => _buildDropdown<AppDropdownItem>(
                    value: controller.selectedCropSplit.value,
                    hint: controller.isLoadingCropSplits.value
                        ? 'Loading fields...'
                        : 'Select Crop Split',
                    items: controller.cropSplits,
                    isLoading: controller.isLoadingCropSplits.value,
                    itemLabel: (s) => s.name,
                    onChanged: (v) => controller.selectedCropSplit.value = v,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 3: DESCRIPTION & INVENTORY
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildDescriptionAndInventorySection() => _buildSectionCard(
    icon: Icons.description_rounded,
    iconColor: const Color(0xFF6366F1),
    title: 'Item Details',
    subtitle: 'Enter description and optional inventory stock',
    children: [
      Obx(
        () => CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          controlAffinity: ListTileControlAffinity.leading,
          value: controller.addToInventory.value,
          onChanged: controller.toggleAddToInventory,
          title: const Text(
            'Add this item to Inventory stock',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      const SizedBox(height: 2),
      _buildTextField(
        label: 'Description ',
        isRequired: true,
        controller: controller.descriptionController,
        maxLines: 2,
        hint: 'e.g. Urea fertilizer batch purchase',
        validator: (v) {
          if (v == null || v.trim().isEmpty) return 'Description is required';
          return null;
        },
      ),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 4: PRICING & FINANCIALS
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildPricingAndFinancialSection(
    BuildContext context,
  ) => _buildSectionCard(
    icon: Icons.payments_rounded,
    iconColor: AppColors.warning,
    title: 'Item Specs & Price Breakdown',
    subtitle:
        'Enter item description, quantity, actual cost, paid amount & balance',
    children: [
      Row(
        children: [
          Expanded(
            child: _buildTextField(
              label: 'Quantity',
              controller: controller.quantityController,
              hint: 'e.g. 10',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabelWithQuickAdd(
                  'Unit',
                  onQuickAdd: () => _showQuickAddUnit(context),
                ),
                const SizedBox(height: 5),
                Obx(() {
                  final items = controller.expenseUnits
                      .map((u) => u['name'] as String)
                      .toList();
                  return _buildDropdown<String>(
                    value: controller.unitController.value.isEmpty
                        ? null
                        : controller.unitController.value,
                    hint: controller.isLoadingUnits.value
                        ? 'Loading units...'
                        : 'Select Unit',
                    items: items,
                    onChanged: (v) {
                      if (v != null) controller.unitController.value = v;
                    },
                  );
                }),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _buildTextField(
              label: 'Actual Price(₹) ',
              isRequired: true,
              controller: controller.amountController,
              hint: '0.00',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Amount is required';
                final val = double.tryParse(v.trim());
                if (val == null || val <= 0) return 'Enter valid amount';
                return null;
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildTextField(
              label: 'Paid Amount (₹)',
              controller: controller.paidAmountController,
              hint: '0.00',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const InputfiledLableText('Balance Due (₹)'),
                const SizedBox(height: 5),
                TextField(
                  controller: controller.balanceAmountController,
                  readOnly: true,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color:
                        (double.tryParse(
                                  controller.balanceAmountController.text,
                                ) ??
                                0) >
                            0
                        ? AppColors.danger
                        : AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    fillColor: AppColors.background,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 5: DATE & PAYMENT
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildDateAndPaymentSection() => _buildSectionCard(
    icon: Icons.event_note_rounded,
    iconColor: const Color(0xFF6366F1),
    title: 'Payment Terms & Schedule',
    subtitle: 'Invoice date, payment method and recurring billing',
    children: [
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const InputfiledLableText('Expense Date ', isRequired: true),
                const SizedBox(height: 5),
                TextField(
                  controller: controller.dateController,
                  readOnly: true,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'yyyy-mm-dd',
                    hintStyle: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    fillColor: AppColors.background,
                    filled: true,
                    suffixIcon: const Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: AppColors.textPrimary,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: Get.context!,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (date != null) {
                      controller.dateController.text =
                          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildTextField(
              label: 'Payment Mode',
              controller: controller.paymentMethodController,
              hint: 'UPI / NetBanking / Cash',
            ),
          ),
        ],
      ),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 6: RECURRING EXPENSE
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildRecurringSection() => _buildSectionCard(
    icon: Icons.repeat_rounded,
    iconColor: const Color(0xFFF59E0B),
    title: 'Recurring Expense',
    subtitle: 'Set repeat cycle and payment reminders',
    children: [
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Obx(
              () => Switch.adaptive(
                value: controller.isRecurring.value,
                onChanged: (v) => controller.isRecurring.value = v,
                activeTrackColor: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recurring Expense',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 1),
                  Text(
                    'Repeat this expense entry on recurring operational cycles',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      Obx(() {
        if (!controller.isRecurring.value) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            const InputfiledLableText('Repeat Cycle'),
            const SizedBox(height: 6),
            Obx(
              () => Row(
                children: ['Weekly', 'Monthly', 'Yearly'].map((option) {
                  final isSelected = controller.repeatCycle.value == option;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        option,
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isSelected
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.background,
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                      onSelected: (_) => controller.repeatCycle.value = option,
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            const InputfiledLableText('Outstanding Expense Reminders'),
            const SizedBox(height: 6),
            Obx(
              () => Wrap(
                spacing: 4,
                runSpacing: 4,
                children:
                    [
                      'On Due Date',
                      '1 Day Before',
                      '3 Days Before',
                      '1 Week Before',
                    ].map((option) {
                      final isSelected =
                          controller.reminderType.value == option;
                      return ChoiceChip(
                        label: Text(
                          option,
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                        iconTheme: const IconThemeData(size: 5),
                        selected: isSelected,
                        selectedColor: AppColors.warning,
                        backgroundColor: AppColors.background,
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.warning
                              : AppColors.border,
                        ),
                        onSelected: (_) =>
                            controller.reminderType.value = option,
                      );
                    }).toList(),
              ),
            ),
          ],
        );
      }),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 7: ATTACH BILL / RECEIPT
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildAttachBillSection() => _buildSectionCard(
    icon: Icons.receipt_long_rounded,
    iconColor: const Color(0xFF8B5CF6),
    title: 'Bill & Invoice Attachment',
    subtitle:
        'Upload bill receipt, tax invoice or delivery challan (PDF / Image)',
    children: [
      Obx(() {
        final file = controller.attachedFile.value;
        if (file != null) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.4),
              ),
              borderRadius: BorderRadius.circular(8),
              color: AppColors.primary.withValues(alpha: 0.05),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.insert_drive_file_rounded,
                  size: 20,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    file.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: controller.removeFile,
                  child: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.danger,
                  ),
                ),
              ],
            ),
          );
        }
        return GestureDetector(
          onTap: controller.pickFile,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(8),
              color: AppColors.background,
            ),
            child: Row(
              children: [
                ElevatedButton.icon(
                  onPressed: controller.pickFile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.textPrimary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                      side: const BorderSide(color: AppColors.border),
                    ),
                  ),
                  icon: const Icon(
                    Icons.upload_file_rounded,
                    size: 14,
                    color: AppColors.textPrimary,
                  ),
                  label: const Text(
                    'Choose File',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'No invoice attached (PDF/JPG, Max 10MB)',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════
  // ACTION FOOTER
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildFooter() => Row(
    children: [
      Expanded(
        child: SizedBox(
          height: 48,
          child: OutlinedButton(
            onPressed: () => Get.back(),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFD0D5DD)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              foregroundColor: AppColors.textPrimary,
            ),
            child: const Text(
              'Cancel',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        flex: 2,
        child: Obx(() {
          final isBusy = controller.isSubmitting.value;
          return SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: isBusy
                  ? null
                  : () {
                      if (_formKey.currentState?.validate() ?? false) {
                        controller.submitExpense();
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.warning,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: isBusy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check_circle_outline, size: 18),
              label: Text(
                isBusy ? 'Saving...' : 'Save Expense',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          );
        }),
      ),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════
  // QUICK ADD DIALOGS
  // ═══════════════════════════════════════════════════════════════════
  void _showQuickAddExpenseType(BuildContext context) {
    showQuickAddBottomSheet(
      title: 'Expense Type',
      hint: 'Irrigation Fuel, Seeds, Fertilizer',
      existingItems: controller.expenseTypes
          .map((e) => (e['name'] ?? '').toString())
          .where((s) => s.isNotEmpty)
          .toList(),
      onSubmit: (name) async {
        return controller.quickAddExpenseType(name);
      },
      onSelect: (name) async {
        final existing = findQuickAddName(
          controller.expenseTypes.map((item) => item['name']?.toString() ?? ''),
          name,
        );
        if (existing == null) return null;
        controller.selectedExpenseType.value = existing;
        return existing;
      },
    );
  }

  void _showQuickAddVendor(BuildContext context) {
    showQuickAddBottomSheet(
      title: 'Vendor',
      hint: 'Vendor supplier name',
      existingItems: controller.vendors
          .map((v) => v.vendorName)
          .where((s) => s.isNotEmpty)
          .toList(),
      onSubmit: (name) async {
        return controller.quickAddExpenseVendor(
          vendorName: name,
          businessName: '',
          mobileNumber: '',
        );
      },
      onSelect: (name) async {
        final vendor = controller.vendors.firstWhereOrNull(
          (v) =>
              normalizeQuickAddName(v.vendorName) ==
              normalizeQuickAddName(name),
        );
        if (vendor == null) return null;
        controller.selectedVendor.value = vendor;
        return vendor.vendorName;
      },
    );
  }

  void _showQuickAddUnit(BuildContext context) {
    showQuickAddBottomSheet(
      title: 'Unit',
      hint: 'Quintals, Packets, Litres',
      existingItems: controller.expenseUnits
          .map((e) => (e['name'] ?? '').toString())
          .where((s) => s.isNotEmpty)
          .toList(),
      onSubmit: (name) async {
        return controller.quickAddExpenseUnit(name);
      },
      onSelect: (name) async {
        final existing = findQuickAddName(
          controller.expenseUnits.map((item) => item['name']?.toString() ?? ''),
          name,
        );
        if (existing == null) return null;
        controller.unitController.value = existing;
        return existing;
      },
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // SECTION SHELL & WIDGET BUILDERS
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildSectionCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color.fromRGBO(232, 236, 242, 1)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.02),
          blurRadius: 6,
          offset: const Offset(0, 1),
        ),
      ],
    ),
    child: Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                height: 16,
                width: 4,
                decoration: BoxDecoration(
                  color: iconColor,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    ),
  );

  Widget _buildLabelWithQuickAdd(
    String text, {
    VoidCallback? onQuickAdd,
    bool isRequired = false,
  }) => Row(
    children: [
      Expanded(child: InputfiledLableText(text, isRequired: isRequired)),
      if (onQuickAdd != null)
        GestureDetector(
          onTap: onQuickAdd,
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.add_circle_outline,
                size: 12,
                color: AppColors.primary,
              ),
              SizedBox(width: 3),
              Text(
                'Quick Add',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
    ],
  );

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    int? maxLines = 1,
    bool isRequired = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      InputfiledLableText(label, isRequired: isRequired),
      const SizedBox(height: 2),
      TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        maxLines: maxLines,
        style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 11,
          ),
          fillColor: AppColors.background,
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
        ),
      ),
    ],
  );

  Widget _buildDropdown<T>({
    T? value,
    required String hint,
    required List<T> items,
    bool isLoading = false,
    bool enabled = true,
    String Function(T)? itemLabel,
    ValueChanged<T?>? onChanged,
  }) {
    final T? safeValue = (value != null && items.contains(value))
        ? value
        : null;
    return SearchableDropdown<T>(
      value: safeValue,
      displayItem: (item) =>
          itemLabel != null ? itemLabel(item) : item.toString(),
      hint: Text(
        isLoading ? 'Loading...' : hint,
        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
      ),
      items: items
          .map(
            (item) => DropdownMenuItem<T>(
              value: item,
              child: Text(
                itemLabel != null ? itemLabel(item) : item.toString(),
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: enabled ? onChanged : null,
      decoration: InputDecoration(
        filled: true,
        fillColor: enabled ? AppColors.border : const Color(0xFFF1F5F9),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
      ),
    );
  }
}
