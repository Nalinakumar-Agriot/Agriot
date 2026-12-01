import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:argiot/src/app/widgets/searchable_dropdown.dart';
import '../../../../../core/app_colors.dart';
import '../../../../../core/app_style.dart';
import '../../../../../core/quick_add_bottom_sheet.dart';
import '../../../../../core/quick_add_utils.dart';
import '../../../../widgets/inputfiled_lable_text.dart';
import '../../../../widgets/page_loading.dart';
import '../../../expense/model/vendor_model.dart';
import '../../controller/add_expense_controller.dart';

class AddExpenseView extends GetView<AddExpenseController> {
  AddExpenseView({super.key});

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: CustomAppBar(
      titleText: controller.isEditMode ? 'Edit Expense' : 'Add Expense',
      showBackButton: true,
    ),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Form(
                key: _formKey,
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 60),
                        child: PageLoading(),
                      ),
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionCard(
                        icon: Icons.category_rounded,
                        iconColor: AppColors.primary,
                        title: 'Category & Vendor Source',
                        subtitle:
                            'Classify transaction type and associate vendor',
                        children: [
                          Row(
                            children: [
                              Expanded(child: _buildCategoryDropdown()),
                              const SizedBox(width: 12),
                              Expanded(child: _buildVendorDropdown()),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildSectionCard(
                        icon: Icons.agriculture_rounded,
                        iconColor: AppColors.success,
                        title: 'Farm & Crop',
                        subtitle: 'Associate this expense with a farm and crop',
                        children: [
                          Row(
                            children: [
                              Expanded(child: _buildFarmDropdown()),
                              const SizedBox(width: 12),
                              Expanded(child: _buildCropSplitDropdown()),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildSectionCard(
                        icon: Icons.inventory_2_rounded,
                        iconColor: AppColors.info,
                        title: 'Item Details & Inventory',
                        subtitle: 'Description, quantity and stock tracking',
                        children: [
                          _buildInventoryCheckbox(),
                          const SizedBox(height: 8),
                          _buildTextField(
                            label: 'Description',
                            hint: 'Search inventory...',
                            controller: controller.descriptionController,
                            isRequired: true,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Description is required';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: _buildTextField(
                                  label: 'Qty',
                                  hint: '1',
                                  controller: controller.quantityController,
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(flex: 2, child: _buildUnitDropdown()),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildSectionCard(
                        icon: Icons.event_note_rounded,
                        iconColor: AppColors.indigo,
                        title: 'Payment Terms & Schedule',
                        subtitle: 'Amount, payment mode and recurring billing',
                        children: [
                          Row(
                            children: [
                              Expanded(child: _buildAmountField()),
                              const SizedBox(width: 8),
                              Expanded(child: _buildPaidAmountField()),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _buildBalanceField(),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(child: _buildDateField(context)),
                              const SizedBox(width: 12),
                              Expanded(child: _buildPaymentMethodField()),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _buildRecurringToggle(),
                          Obx(() {
                            if (!controller.isRecurring.value) {
                              return const SizedBox.shrink();
                            }
                            return Column(
                              children: [
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildRepeatCycleDropdown(),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(child: _buildReminderDropdown()),
                                  ],
                                ),
                              ],
                            );
                          }),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildSectionCard(
                        icon: Icons.attach_file_rounded,
                        iconColor: AppColors.warning,
                        title: 'Attach Bill / Receipt (Optional)',
                        subtitle: 'Bill, receipt or invoice document',
                        children: [
                          _buildDocumentTypeDropdown(),
                          const SizedBox(height: 8),
                          _buildFileUploadField(context),
                        ],
                      ),
                      const SizedBox(height: 80),
                    ],
                  );
                }),
              ),
            ),
          ),
          // Bottom Buttons
        ],
      ),
    ),
    bottomNavigationBar: _buildBottomButtons(),
  );

  // --- Section Card ---
  Widget _buildSectionCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) => Container(
    padding: const EdgeInsets.all(10),
    decoration: AppStyle.decoration,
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
            const SizedBox(width: 8),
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
        const SizedBox(height: 8),
        ...children,
      ],
    ),
  );

  // --- Row 1: Expense Type + Vendor ---
  Widget _buildCategoryDropdown() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const Expanded(
            child: InputfiledLableText('Expense Type', isRequired: true),
          ),
          GestureDetector(
            onTap: () => _showQuickAddCategoryDialog(Get.context!),
            child: const Text(
              '+Quick Add',
              style: TextStyle(
                fontSize: 10,
                color: Color(0xFFF59E0B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      SearchableDropdown<String>(
        value: controller.selectedCategory.value,
        validator: (v) {
          if (v == null || v.isEmpty) {
            return 'Expense type is required';
          }
          return null;
        },
        hint: const Text(
          'Select',
          style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
        ),
        decoration: _inputDecoration(),
        items: controller.categories
            .map(
              (e) => DropdownMenuItem(
                value: e['name'] as String,
                child: Text(
                  e['name'] as String,
                  style: const TextStyle(fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
            .toList(),
        displayItem: (v) => v,
        onChanged: (val) => controller.selectedCategory.value = val,
      ),
    ],
  );

  Widget _buildVendorDropdown() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const Expanded(child: InputfiledLableText('Vendor')),
          GestureDetector(
            onTap: () => _showQuickAddVendorDialog(Get.context!),
            child: const Text(
              '+Quick Add',
              style: TextStyle(
                fontSize: 10,
                color: Color(0xFFF59E0B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      Obx(
        () => SearchableDropdown<Vendor>(
          value: controller.selectedVendor.value,
          hint: Text(
            controller.vendors.isEmpty ? 'No vendors yet' : 'Select',
            style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
          ),
          decoration: _inputDecoration(),
          items: controller.vendors
              .map(
                (v) => DropdownMenuItem<Vendor>(
                  value: v,
                  child: Text(
                    v.vendorName,
                    style: const TextStyle(fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          displayItem: (v) => v.vendorName,
          onChanged: (val) => controller.selectedVendor.value = val,
        ),
      ),
    ],
  );

  // --- Row 2: Farm + Crop ---
  Widget _buildFarmDropdown() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const InputfiledLableText('Farm', isRequired: true),
      const SizedBox(height: 6),
      SearchableDropdown<String>(
        value: controller.selectedFarm.value,
        validator: (v) {
          if (v == null || v.isEmpty) {
            return 'Farm is required';
          }
          return null;
        },
        hint: const Text(
          'Select',
          style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
        ),
        decoration: _inputDecoration(),
        items: controller.farms
            .map(
              (f) => DropdownMenuItem(
                value: f.name,
                child: Text(
                  f.name,
                  style: const TextStyle(fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
            .toList(),
        displayItem: (v) => v,
        onChanged: controller.onFarmChanged,
      ),
    ],
  );

  Widget _buildCropSplitDropdown() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const InputfiledLableText('Crop'),
      const SizedBox(height: 6),
      SearchableDropdown<String>(
        value: controller.selectedCropSplit.value,
        hint: const Text(
          'Select',
          style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
        ),
        decoration: _inputDecoration(),
        items: [
          const DropdownMenuItem(
            value: null,
            child: Text('Select', style: TextStyle(fontSize: 12)),
          ),
          ...controller.cropSplits.map(
            (cs) => DropdownMenuItem(
              value: cs.id.toString(),
              child: Text(
                cs.cropName,
                style: const TextStyle(fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
        displayItem: (v) =>
            controller.cropSplits
                .firstWhereOrNull((cs) => cs.id.toString() == v)
                ?.cropName ??
            v,
        onChanged: (val) => controller.selectedCropSplit.value = val,
      ),
    ],
  );

  // --- Add to Inventory Checkbox ---
  Widget _buildInventoryCheckbox() => Obx(
    () => Row(
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: Checkbox(
            value: controller.addToInventory.value,
            onChanged: (val) => controller.addToInventory.value = val ?? false,
            activeColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        const SizedBox(width: 8),
        const Text(
          'Add this item to Inventory stock',
          style: TextStyle(fontSize: 13, color: Color(0xFF374151)),
        ),
      ],
    ),
  );

  // --- Row 3: Description + Quantity + Unit ---
  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    int maxLines = 1,
    TextInputType? keyboardType,
    Widget? prefixIcon,
    Widget? suffixIcon,
    bool isRequired = false,
    String? Function(String?)? validator,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      InputfiledLableText(label, isRequired: isRequired),
      const SizedBox(height: 6),
      TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        decoration: _inputDecoration(
          hint: hint,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
        ),
        style: const TextStyle(fontSize: 12, color: Color(0xFF1F2937)),
      ),
    ],
  );

  Widget _buildUnitDropdown() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const Expanded(child: InputfiledLableText('Unit')),
          GestureDetector(
            onTap: () => _showQuickAddUnitDialog(Get.context!),
            child: const Text(
              '+Quick Add',
              style: TextStyle(
                fontSize: 10,
                color: Color(0xFFF59E0B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      SearchableDropdown<String>(
        value: controller.selectedUnit.value,
        hint: const Text(
          '-- Unit --',
          style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
        ),
        decoration: _inputDecoration(),
        items: controller.units
            .map(
              (e) => DropdownMenuItem(
                value: e['name'] as String,
                child: Text(
                  e['name'] as String,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            )
            .toList(),
        displayItem: (v) => v,
        onChanged: (val) => controller.selectedUnit.value = val,
      ),
    ],
  );

  // --- Row 4: Actual Price + Paid Amount + Balance ---
  Widget _buildAmountField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const InputfiledLableText('Actual Price (₹)', isRequired: true),
      const SizedBox(height: 6),
      TextFormField(
        controller: controller.amountController,
        keyboardType: TextInputType.number,
        onChanged: (_) => controller.onAmountChanged(),
        validator: (v) {
          if (v == null || v.trim().isEmpty) {
            return 'Amount is required';
          }
          final val = double.tryParse(v.trim());
          if (val == null || val <= 0) {
            return 'Enter valid amount';
          }
          return null;
        },
        decoration: _inputDecoration(hint: 'e.g. 1500'),
        style: const TextStyle(fontSize: 12, color: Color(0xFF1F2937)),
      ),
    ],
  );

  Widget _buildPaidAmountField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const InputfiledLableText('Paid Amount'),
      const SizedBox(height: 6),
      TextField(
        controller: controller.paidAmountController,
        keyboardType: TextInputType.number,
        onChanged: (_) => controller.onPaidAmountChanged(),
        decoration: _inputDecoration(hint: 'e.g. 1000'),
        style: const TextStyle(fontSize: 12, color: Color(0xFF1F2937)),
      ),
    ],
  );

  Widget _buildBalanceField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const InputfiledLableText('Balance'),
      const SizedBox(height: 6),
      TextField(
        controller: controller.balanceController,
        readOnly: true,
        decoration: _inputDecoration(hint: '0'),
        style: const TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
      ),
    ],
  );

  // --- Row 5: Date + Payment Mode ---
  Widget _buildDateField(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const InputfiledLableText('Date', isRequired: true),
      const SizedBox(height: 6),
      Obx(
        () => InkWell(
          onTap: () => controller.selectDate(context, true),
          borderRadius: BorderRadius.circular(10),
          child: InputDecorator(
            decoration: _inputDecoration(
              suffixIcon: const Icon(
                Icons.calendar_today,
                size: 16,
                color: Color(0xFF4B5563),
              ),
            ),
            child: Text(
              controller.closeDate.value != null
                  ? DateFormat('dd-MM-yyyy').format(controller.closeDate.value!)
                  : 'dd-mm-yyyy',
              style: TextStyle(
                fontSize: 13,
                color: controller.closeDate.value != null
                    ? const Color(0xFF1F2937)
                    : const Color(0xFF9CA3AF),
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _buildPaymentMethodField() => _buildTextField(
    label: 'Payment Mode',
    hint: 'UPI / NetBanking / Cash',
    controller: controller.channelController,
  );

  // --- Recurring Toggle ---
  Widget _buildRecurringToggle() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0xFFE5E7EB)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Row(
          children: [
            Icon(Icons.repeat_rounded, size: 20, color: Color(0xFFF59E0B)),
            SizedBox(width: 8),
            Text(
              'Recurring Expense',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF1F2937),
              ),
            ),
          ],
        ),
        Obx(
          () => Switch(
            value: controller.isRecurring.value,
            onChanged: (val) => controller.isRecurring.value = val,
            activeThumbColor: AppColors.primary,
          ),
        ),
      ],
    ),
  );

  // --- Attach Bill / Receipt Section ---
  Widget _buildDocumentTypeDropdown() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const InputfiledLableText('Document Type'),
      const SizedBox(height: 6),
      SearchableDropdown<String>(
        value: controller.selectedDocumentType.value,
        hint: const Text(
          'My Expenses (Default)',
          style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
        ),
        decoration: _inputDecoration(),
        items: const [
          DropdownMenuItem(
            value: 'My Expenses',
            child: Text(
              'My Expenses (Default)',
              style: TextStyle(fontSize: 12),
            ),
          ),
          DropdownMenuItem(
            value: 'Bill',
            child: Text('Bill', style: TextStyle(fontSize: 12)),
          ),
          DropdownMenuItem(
            value: 'Receipt',
            child: Text('Receipt', style: TextStyle(fontSize: 12)),
          ),
          DropdownMenuItem(
            value: 'Invoice',
            child: Text('Invoice', style: TextStyle(fontSize: 12)),
          ),
        ],
        displayItem: (v) => v == 'My Expenses' ? 'My Expenses (Default)' : v,
        onChanged: (val) => controller.selectedDocumentType.value = val,
      ),
    ],
  );

  Widget _buildFileUploadField(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const InputfiledLableText('Upload File'),
      const SizedBox(height: 6),
      Obx(() {
        final file = controller.selectedFile.value;
        return InkWell(
          onTap: () => _showFilePickerOptions(context),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.attach_file,
                  size: 18,
                  color: Color(0xFF6B7280),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        file != null ? 'File selected' : 'Choose File',
                        style: TextStyle(
                          fontSize: 13,
                          color: file != null
                              ? AppColors.primary
                              : const Color(0xFF374151),
                          fontWeight: file != null
                              ? FontWeight.w500
                              : FontWeight.normal,
                        ),
                      ),
                      Text(
                        file != null
                            ? file.path.split('/').last
                            : 'No file chosen',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF94A3B8),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (file != null)
                  IconButton(
                    onPressed: () => controller.selectedFile.value = null,
                    icon: const Icon(
                      Icons.close,
                      size: 16,
                      color: Color(0xFFEF4444),
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
          ),
        );
      }),
      // const SizedBox(height: 4),
      // const Text('PDF, Image, or Office document (Max 10MB)', style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
    ],
  );

  void _showFilePickerOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Select',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFF10B981)),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(ctx);
                controller.pickFile(fromCamera: true);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library,
                color: Color(0xFF3B82F6),
              ),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(ctx);
                controller.pickFile(fromCamera: false);
              },
            ),
            ListTile(
              leading: const Icon(Icons.folder, color: Color(0xFFF59E0B)),
              title: const Text('Documents'),
              onTap: () {
                Navigator.pop(ctx);
                controller.pickFileFromDocuments();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // --- Recurring Dropdowns ---
  Widget _buildRepeatCycleDropdown() => _buildLabeledDropdown(
    label: 'Repeat Cycle',
    value: controller.repeatCycle.value,
    hint: 'Select',
    items: const ['Weekly', 'Monthly', 'Yearly'],
    onChanged: (val) => controller.repeatCycle.value = val ?? 'Monthly',
  );

  Widget _buildReminderDropdown() => _buildLabeledDropdown(
    label: 'Reminder',
    value: controller.reminderType.value,
    hint: 'Select',
    items: const [
      'On Due Date',
      '1 Day Before',
      '3 Days Before',
      '1 Week Before',
      'Custom',
    ],
    onChanged: (val) => controller.reminderType.value = val ?? 'On Due Date',
  );

  Widget _buildLabeledDropdown({
    required String label,
    required String? value,
    required String hint,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      InputfiledLableText(label),
      const SizedBox(height: 6),
      SearchableDropdown<String>(
        value: items.contains(value) ? value : null,
        hint: Text(
          hint,
          style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
        ),
        decoration: _inputDecoration(),
        items: items
            .map(
              (e) => DropdownMenuItem(
                value: e,
                child: Text(e, style: const TextStyle(fontSize: 12)),
              ),
            )
            .toList(),
        displayItem: (v) => v,
        onChanged: onChanged,
      ),
    ],
  );

  // --- Bottom Buttons ---
  Widget _buildBottomButtons() => SafeArea(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: AppColors.background,
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: controller.cancel,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFD1D5DB)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: controller.isSaving.value
                  ? null
                  : () {
                      final formValid =
                          _formKey.currentState?.validate() ?? false;
                      final dateValid = controller.closeDate.value != null;
                      if (!dateValid) {
                        Get.snackbar('Error', 'Please select a date');
                      }
                      if (formValid && dateValid) {
                        controller.save();
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF59E0B),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(
                  0xFFF59E0B,
                ).withValues(alpha: 0.5),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: controller.isSaving.value
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          controller.isEditMode
                              ? 'Update Expense'
                              : 'Save Expense',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    ),
  );

  InputDecoration _inputDecoration({
    String? hint,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
    ),
  );

  // --- Quick Add Dialogs ---
  void _showQuickAddCategoryDialog(BuildContext context) {
    showQuickAddBottomSheet(
      title: 'Expense Type',
      hint: 'e.g. Irrigation Fuel, Seeds',
      existingItems: controller.categories
          .map((c) => (c['name'] ?? '').toString())
          .where((s) => s.isNotEmpty)
          .toList(),
      onSubmit: (name) async {
        final result = await controller.quickAddExpenseType(name);
        if (result['success'] != true) {
          throw StateError(result['error']?.toString() ?? 'Unable to add type');
        }
        final savedName = result['name']?.toString() ?? name;
        final existing = findQuickAddName(
          controller.categories.map((item) => item['name']?.toString() ?? ''),
          savedName,
        );
        final canonical = existing ?? savedName;
        if (existing == null) {
          controller.categories.add({'id': result['id'], 'name': canonical});
        }
        controller.selectedCategory.value = canonical;
        return canonical;
      },
      onSelect: (name) async {
        final existing = findQuickAddName(
          controller.categories.map((item) => item['name']?.toString() ?? ''),
          name,
        );
        if (existing == null) return null;
        controller.selectedCategory.value = existing;
        return existing;
      },
    );
  }

  void _showQuickAddVendorDialog(BuildContext context) {
    showQuickAddBottomSheet(
      title: 'Vendor',
      hint: 'Vendor name',
      existingItems: controller.vendors
          .map((v) => v.vendorName)
          .where((s) => s.isNotEmpty)
          .toList(),
      onSubmit: (name) async {
        final result = await controller.quickAddVendor(
          vendorName: name,
          businessName: name,
          mobileNumber: '',
        );
        if (result['success'] != true) {
          throw StateError(
            result['error']?.toString() ?? 'Unable to add vendor',
          );
        }
        final savedName = result['vendor_name']?.toString() ?? name;
        final existing = controller.vendors.firstWhereOrNull(
          (vendor) =>
              normalizeQuickAddName(vendor.vendorName) ==
              normalizeQuickAddName(savedName),
        );
        final selected =
            existing ??
            Vendor(
              id: result['id'],
              vendorName: savedName,
              businessName: name,
              mobileNumber: '',
              state: '',
              district: '',
              pincode: '',
              createdAt: DateTime.now().toIso8601String(),
              farmer: 0,
            );
        if (existing == null) controller.vendors.add(selected);
        controller.selectedVendor.value = selected;
        return selected.vendorName;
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

  void _showQuickAddUnitDialog(BuildContext context) {
    showQuickAddBottomSheet(
      title: 'Unit',
      hint: 'e.g. Kg, Litre, Box',
      existingItems: controller.units
          .map((u) => (u['name'] ?? '').toString())
          .where((s) => s.isNotEmpty)
          .toList(),
      onSubmit: (name) async {
        final result = await controller.quickAddUnit(name);
        if (result['success'] != true) {
          throw StateError(result['error']?.toString() ?? 'Unable to add unit');
        }
        final savedName = result['name']?.toString() ?? name;
        final existing = findQuickAddName(
          controller.units.map((item) => item['name']?.toString() ?? ''),
          savedName,
        );
        final canonical = existing ?? savedName;
        if (existing == null) {
          controller.units.add({'id': result['id'], 'name': canonical});
        }
        controller.selectedUnit.value = canonical;
        return canonical;
      },
      onSelect: (name) async {
        final existing = findQuickAddName(
          controller.units.map((item) => item['name']?.toString() ?? ''),
          name,
        );
        if (existing == null) return null;
        controller.selectedUnit.value = existing;
        return existing;
      },
    );
  }
}
