import 'package:argiot/src/core/app_style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:argiot/src/app/widgets/searchable_dropdown.dart';
import 'package:intl/intl.dart';
import '../../../../../core/app_colors.dart';
import '../../../../widgets/inputfiled_lable_text.dart';
import '../../../../widgets/page_loading.dart';
import '../../../forming/model/land.dart';
import '../../controller/add_sales_controller.dart';
import '../../model/sales_transaction_model.dart';

enum _SaleCustomItem { noInventory, other }

class AddSalesView extends GetView<AddSalesController> {
  const AddSalesView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: CustomAppBar(
      titleText: controller.isEditMode ? 'Edit Sale' : 'Add Sale',
      showBackButton: true,
    ),
    body: Form(
      key: controller.formKey,
      child: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const PageLoading();
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCustomerSection(),
                const SizedBox(height: 8),
                _buildFarmAndItemSection(),
 
                const SizedBox(height: 8),
                // _buildQuantityAndUnit(),
                // const SizedBox(height: 8),
                _buildAmountAndGst(),
                const SizedBox(height: 8),
                // _buildDiscountAndCommission(),
                // const SizedBox(height: 8),
                _buildPaymentAndDate(),
                const SizedBox(height: 8),
                _buildPaymentSettlement(),
                const SizedBox(height: 8),
                _buildSaleExpensesSection(),
                const SizedBox(height: 8),
                _buildSaleSummaryCard(),
                const SizedBox(height: 80),
              ],
            ),
          );
        }),
      ),
    ),
    bottomNavigationBar: _buildBottomButtons(),
  );

  InputDecoration _inputDecoration({
    String? hint,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? errorText,
  }) => InputDecoration(
    hintText: hint,
    errorText: errorText,
    hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
    ),
  );

  Widget _buildCustomerSection() => Container(
    padding: const EdgeInsets.all(10),
    decoration: AppStyle.decoration,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Customer Details',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildCustomerTypeDropdown()),
            const SizedBox(width: 12),
            Expanded(child: _buildCustomerDropdown()),
          ],
        ),
      ],
    ),
  );

  Widget _buildCustomerTypeDropdown() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const InputfiledLableText('Type', isRequired: true),
          GestureDetector(
            onTap: controller.showQuickAddCustomerTypeDialog,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: const Color(0xFF3B82F6).withValues(alpha: 0.3),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add, size: 12, color: Color(0xFF3B82F6)),
                  SizedBox(width: 2),
                  Text(
                    'Quick Add',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF3B82F6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      Obx(
        () => SearchableDropdown<int>(
          value: controller.selectedCustomerType.value,
          hint: const Text(
            'Select',
            style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
          ),
          decoration: _inputDecoration(),
          items: controller.customerTypes
              .map(
                (ct) => DropdownMenuItem(
                  value: ct.id,
                  child: Text(
                    ct.name,
                    style: const TextStyle(fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          displayItem: (v) =>
              controller.customerTypes
                  .firstWhereOrNull((ct) => ct.id == v)
                  ?.name ??
              '',
          onChanged: (val) => controller.selectedCustomerType.value = val,
          validator: (val) =>
              val == null ? 'Please select customer type' : null,
        ),
      ),
    ],
  );

  Widget _buildCustomerDropdown() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Expanded(
            child: InputfiledLableText('Customer', isRequired: true),
          ),
          GestureDetector(
            onTap: controller.showQuickAddCustomerDialog,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: const Color(0xFF3B82F6).withValues(alpha: 0.3),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add, size: 12, color: Color(0xFF3B82F6)),
                  SizedBox(width: 2),
                  Text(
                    'Quick Add',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF3B82F6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      Obx(
        () => SearchableDropdown<int>(
          value: controller.selectedCustomerId.value,
          hint: const Text(
            'Select',
            style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
          ),
          decoration: _inputDecoration(),
          items: controller.customers.map((c) {
            final name = c['name'] ?? '';
            final company = c['company_name'] ?? '';
            final display = company.isNotEmpty ? '$name - $company' : name;
            return DropdownMenuItem<int>(
              value: c['id'],
              child: Text(
                display,
                style: const TextStyle(fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          displayItem: (v) {
            final c = controller.customers.firstWhereOrNull(
              (e) => e['id'] == v,
            );
            if (c == null) return '';
            final name = c['name'] ?? '';
            final company = c['company_name'] ?? '';
            return company.isNotEmpty ? '$name - $company' : name;
          },
          onChanged: (val) => controller.selectedCustomerId.value = val,
          validator: (val) =>
              val == null ? 'Please select buyer/customer' : null,
        ),
      ),
    ],
  );

  Widget _buildFarmAndItemSection() => Container(
    padding: const EdgeInsets.all(10),
    decoration: AppStyle.decoration,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFarmDropdown(),
        const SizedBox(height: 6),
        _buildItemDropdown(),

        const SizedBox(height: 6),
        _buildCustomItemField(),
      ],
    ),
  );

  Widget _buildFarmDropdown() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const InputfiledLableText('Farm'),
      const SizedBox(height: 6),
      Obx(
        () => SearchableDropdown<Land>(
          value: controller.selectedFarm.value,
          hint: const Text(
            'All Farms',
            style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
          ),
          decoration: _inputDecoration(),
          items: controller.farms
              .map(
                (f) => DropdownMenuItem(
                  value: f,
                  child: Text(
                    f.name,
                    style: const TextStyle(fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          displayItem: (v) => v.name,
          onChanged: controller.onFarmChanged,
        ),
      ),
    ],
  );

  Widget _buildItemDropdown() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const InputfiledLableText('Items', isRequired: true),
      const SizedBox(height: 6),
      Obx(() {
        final selectedFarmId = controller.selectedFarm.value?.id;
        final items = controller.harvestedCrops
            .where(
              (crop) =>
                  selectedFarmId == null ||
                  crop.farmId == null ||
                  crop.farmId == selectedFarmId,
            )
            .toList();
        final Object? selectedItem =
            controller.selectedHarvestedCrop.value ??
            (controller.isCustomItemSelected.value
                ? _SaleCustomItem.other
                : null);
        return SearchableDropdown<Object>(
          value: selectedItem,
          hint: const Text(
            'Select Items',
            style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
          ),
          decoration: _inputDecoration(),
          items: [
            if (items.isEmpty)
              const DropdownMenuItem<Object>(
                value: _SaleCustomItem.noInventory,
                enabled: false,
                child: Text(
                  'No harvested crops found in inventory',
                  style: TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
                ),
              ),
            ...items.map(
              (crop) => DropdownMenuItem<Object>(
                value: crop,
                child: Text(
                  crop.displayName,
                  style: const TextStyle(fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const DropdownMenuItem<Object>(
              value: _SaleCustomItem.other,
              child: Text(
                'Other / Custom Item',
                style: TextStyle(fontSize: 12, color: AppColors.primary),
              ),
            ),
          ],
          displayItem: (item) {
            if (item is HarvestedCrop) return item.displayName;
            return item == _SaleCustomItem.noInventory
                ? 'No harvested crops found in inventory'
                : 'Other / Custom Item';
          },
          validator: (item) =>
              item == null ? 'Please select an item or choose Other.' : null,
          onChanged: (val) {
            if (val == _SaleCustomItem.other) {
              controller.onCustomItemSelected();
            } else if (val is HarvestedCrop) {
              controller.onHarvestedCropChanged(val);
            }
          },
        );
      }),
      // Web parity: cropHelpText — available stock + rate, or manual-entry note
      Obx(() {
        final crop = controller.selectedHarvestedCrop.value;
        if (crop != null) {
          return Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              crop.available > 0
                  ? '${crop.available} ${crop.unit} available. '
                        'Rate: ₹${crop.price}/${crop.unit}'
                  : 'Rate: ₹${crop.price}/${crop.unit}',
              style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
            ),
          );
        }
        if (controller.isCustomItemSelected.value) {
          return const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Manual item entry — no inventory limit restriction.',
              style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
            ),
          );
        }
        return const SizedBox();
      }),
    ],
  );

  Widget _buildCustomItemField() => Obx(() {
    if (!controller.isCustomItemSelected.value) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const InputfiledLableText('Custom Item Name', isRequired: true),
        const SizedBox(height: 6),
        TextFormField(
          initialValue: controller.customItemName.value,
          onChanged: (val) => controller.customItemName.value = val,
          decoration: _inputDecoration(
            hint: 'e.g. Organic Manure, Straw / Hay, Agri Service, Equipment',
          ),
          style: const TextStyle(fontSize: 12, color: Color(0xFF1F2937)),
          validator: (val) => (val == null || val.trim().isEmpty)
              ? 'Please enter custom item name'
              : null,
        ),
      ],
    );
  });

  Widget _buildAmountAndGst() => Container(
    padding: const EdgeInsets.all(10),
    decoration: AppStyle.decoration,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const InputfiledLableText(
                    'Quantity & Unit',
                    isRequired: true,
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: controller.quantityController,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration(hint: 'e.g. 2.50'),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF1F2937),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter quantity';
                      }
                      final qty = double.tryParse(val.trim()) ?? 0;
                      if (qty <= 0) {
                        return 'Please enter a valid quantity';
                      }
                      // Web parity: block save when weight exceeds harvested inventory
                      final crop = controller.selectedHarvestedCrop.value;
                      if (crop != null &&
                          crop.available > 0 &&
                          qty > crop.available) {
                        return 'Exceeds available crop inventory '
                            '(${crop.available} ${crop.unit} available)';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const InputfiledLableText('Unit'),
                  const SizedBox(height: 6),
                  Obx(
                    () => SearchableDropdown<String>(
                      value: controller.selectedUnit.value,
                      decoration: _inputDecoration(),
                      items: controller.units
                          .map(
                            (u) => DropdownMenuItem(
                              value: u,
                              child: Text(
                                u,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          )
                          .toList(),
                      displayItem: (v) => v,
                      onChanged: (val) =>
                          controller.selectedUnit.value = val ?? 'Tons',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(flex: 3, child: _buildTotalAmountField()),
            const SizedBox(width: 12),
            Expanded(flex: 2, child: _buildGstRateDropdown()),
          ],
        ),
        Obx(() {
          if (controller.gstRate.value != 'custom') {
            return const SizedBox.shrink();
          }
          return Column(
            children: [const SizedBox(height: 12), _buildCustomGstField()],
          );
        }),
      ],
    ),
  );

  Widget _buildTotalAmountField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const InputfiledLableText('Total Amount (₹)', isRequired: true),
      const SizedBox(height: 6),
      TextFormField(
        controller: controller.amountController,
        keyboardType: TextInputType.number,
        decoration: _inputDecoration(
          hint: 'e.g. 45000',
          // prefixIcon: Container(
          //   margin: const EdgeInsets.only(right: 4),
          //   padding: const EdgeInsets.symmetric(horizontal: 10),
          //   child: const Text(
          //     '₹',
          //     style: TextStyle(
          //       fontSize: 14,
          //       fontWeight: FontWeight.bold,
          //       color: Color(0xFF10B981),
          //     ),
          //   ),
          // ),
        ),
        style: const TextStyle(fontSize: 12, color: Color(0xFF1F2937)),
        validator: (val) {
          if (val == null || val.trim().isEmpty) {
            return 'Please enter total amount';
          }
          if ((double.tryParse(val.trim()) ?? 0) <= 0) {
            return 'Please enter a valid total amount';
          }
          return null;
        },
      ),
    ],
  );

  Widget _buildGstRateDropdown() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const InputfiledLableText('GST Rate (%)'),
      const SizedBox(height: 6),
      Obx(
        () => SearchableDropdown<String>(
          value: controller.gstRate.value,
          decoration: _inputDecoration(),
          items: const [
            DropdownMenuItem(
              value: '0',
              child: Text('0%', style: TextStyle(fontSize: 12)),
            ),
            DropdownMenuItem(
              value: '5',
              child: Text('5%', style: TextStyle(fontSize: 12)),
            ),
            DropdownMenuItem(
              value: '12',
              child: Text('12%', style: TextStyle(fontSize: 12)),
            ),
            DropdownMenuItem(
              value: '18',
              child: Text('18%', style: TextStyle(fontSize: 12)),
            ),
            DropdownMenuItem(
              value: '28',
              child: Text('28%', style: TextStyle(fontSize: 12)),
            ),
            DropdownMenuItem(
              value: 'custom',
              child: Text('Custom %', style: TextStyle(fontSize: 12)),
            ),
          ],
          displayItem: (v) => switch (v) {
            '0' => '0%',
            '5' => '5%',
            '12' => '12%',
            '18' => '18%',
            '28' => '28%',
            _ => 'Custom %',
          },
          onChanged: controller.onGstRateChanged,
        ),
      ),
    ],
  );

  Widget _buildCustomGstField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const InputfiledLableText('Custom GST Rate (%)'),
      const SizedBox(height: 6),
      TextField(
        controller: controller.customGstRateController,
        keyboardType: TextInputType.number,
        decoration: _inputDecoration(
          hint: 'e.g. 2.5 or 7',
          suffixIcon: const Padding(
            padding: EdgeInsets.only(right: 12),
            child: Text(
              '%',
              style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
            ),
          ),
        ),
        style: const TextStyle(fontSize: 12, color: Color(0xFF1F2937)),
      ),
    ],
  );

  // Widget _buildDiscountAndCommission() => Container(
  //   padding: const EdgeInsets.all(14),
  //   decoration: _cardDecoration(),
  //   child: Row(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Expanded(child: _buildDiscountField()),
  //       const SizedBox(width: 12),
  //       Expanded(child: _buildCommissionField()),
  //     ],
  //   ),
  // );

  Widget _buildDiscountField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const InputfiledLableText('Discount'),
          Obx(
            () => _buildTypeToggle(
              isPercent: controller.discountType.value == 'percent',
              onToggle: controller.onDiscountTypeChanged,
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      TextField(
        controller: controller.discountController,
        keyboardType: TextInputType.number,
        decoration: _inputDecoration(
          hint: '0.00',
          // prefixIcon: Padding(
          //   padding: const EdgeInsets.only(right: 4),
          //   child: Text(
          //     controller.discountType.value == 'percent' ? '%' : '₹',
          //     style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
          //   ),
          // ),
        ),
        style: const TextStyle(fontSize: 12, color: Color(0xFF1F2937)),
      ),
    ],
  );

  Widget _buildCommissionField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const InputfiledLableText('Commission'),
          Obx(
            () => _buildTypeToggle(
              isPercent: controller.commissionType.value == 'percent',
              onToggle: controller.onCommissionTypeChanged,
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      TextField(
        controller: controller.commissionController,
        keyboardType: TextInputType.number,
        decoration: _inputDecoration(
          hint: '0.00',
          // prefixIcon: Padding(
          //   padding: const EdgeInsets.only(right: 4),
          //   child: Text(
          //     controller.commissionType.value == 'percent' ? '%' : '₹',
          //     style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
          //   ),
          // ),
        ),
        style: const TextStyle(fontSize: 12, color: Color(0xFF1F2937)),
      ),
    ],
  );

  Widget _buildTypeToggle({
    required bool isPercent,
    required Function(String) onToggle,
  }) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: const Color(0xFFE5E7EB)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () => onToggle('amount'),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: !isPercent ? AppColors.primary : Colors.transparent,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(5),
                bottomLeft: Radius.circular(5),
              ),
            ),
            child: Text(
              '₹',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: !isPercent ? Colors.white : const Color(0xFF64748B),
              ),
            ),
          ),
        ),
        GestureDetector(
          onTap: () => onToggle('percent'),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isPercent ? AppColors.primary : Colors.transparent,
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(5),
                bottomRight: Radius.circular(5),
              ),
            ),
            child: Text(
              '%',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isPercent ? Colors.white : const Color(0xFF64748B),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildPaymentAndDate() => Container(
    padding: const EdgeInsets.all(10),
    decoration: AppStyle.decoration,
    child: Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildDiscountField()),
            const SizedBox(width: 12),
            Expanded(child: _buildCommissionField()),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(child: _buildPaymentMethodField()),
            const SizedBox(width: 12),
            Expanded(child: _buildDealDateField()),
          ],
        ),
      ],
    ),
  );

  Widget _buildPaymentMethodField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const InputfiledLableText('Payment Method'),
      const SizedBox(height: 6),
      TextField(
        controller: controller.paymentMethodController,
        decoration: _inputDecoration(hint: 'e.g. Cash, Bank Transfer, UPI'),
        style: const TextStyle(fontSize: 12, color: Color(0xFF1F2937)),
      ),

      // const SizedBox(height: 6),
      // // Web parity: suggestions from add_sale.html paymentMethodsList datalist
      // Wrap(
      //   spacing: 6,
      //   runSpacing: 4,
      //   children:
      //       [
      //             'Bank Transfer',
      //             'Cash',
      //             'UPI / QR',
      //             'GPay / PhonePe',
      //             'Cheque',
      //             'RTGS / NEFT',
      //             'Credit / Due',
      //           ]
      //           .map(
      //             (method) => GestureDetector(
      //               onTap: () =>
      //                   controller.paymentMethodController.text = method,
      //               child: Container(
      //                 padding: const EdgeInsets.symmetric(
      //                   horizontal: 8,
      //                   vertical: 4,
      //                 ),
      //                 decoration: BoxDecoration(
      //                   color: const Color(0xFFF8FAFC),
      //                   borderRadius: BorderRadius.circular(6),
      //                   border: Border.all(color: const Color(0xFFE5E7EB)),
      //                 ),
      //                 child: Text(
      //                   method,
      //                   style: const TextStyle(
      //                     fontSize: 10,
      //                     color: Color(0xFF64748B),
      //                   ),
      //                 ),
      //               ),
      //             ),
      //           )
      //           .toList(),
      // ),
    ],
  );

  Widget _buildDealDateField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const InputfiledLableText('Deal Date', isRequired: true),
      const SizedBox(height: 6),
      Obx(() {
        final closeDate = controller.closeDate.value;
        return FormField<DateTime>(
          validator: (_) =>
              closeDate == null ? 'Please select a deal date' : null,
          builder: (state) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () => controller.selectDate(Get.context!, true),
                borderRadius: BorderRadius.circular(8),
                child: InputDecorator(
                  decoration: _inputDecoration(
                    errorText: state.errorText,
                    suffixIcon: const Icon(
                      Icons.calendar_today,
                      size: 16,
                      color: Color(0xFF4B5563),
                    ),
                  ),
                  child: Text(
                    closeDate != null
                        ? DateFormat('dd-MM-yyyy').format(closeDate)
                        : 'dd-mm-yyyy',
                    style: TextStyle(
                      fontSize: 12,
                      color: closeDate != null
                          ? const Color(0xFF1F2937)
                          : const Color(0xFF9CA3AF),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    ],
  );

  Widget _buildPaymentSettlement() => Container(
    padding: const EdgeInsets.all(10),
    decoration: AppStyle.decoration,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const InputfiledLableText('Paid Amount (₹)', isRequired: true),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller.paidAmountController,
          keyboardType: TextInputType.number,
          decoration: _inputDecoration(hint: '0.00'),
          style: const TextStyle(fontSize: 12, color: Color(0xFF1F2937)),
          validator: (val) => (val == null || val.trim().isEmpty)
              ? 'Please enter paid amount'
              : null,
        ),
        const SizedBox(height: 4),
        const Text(
          'Amount received from buyer upfront',
          style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
        ),
        const SizedBox(height: 12),
        const InputfiledLableText('Balance Due (Outstanding Receivable)'),
        const SizedBox(height: 6),
        Obx(
          () => Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Row(
              children: [
                const Text(
                  '₹',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFEF4444),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  controller.balanceDue.value.toStringAsFixed(2),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFEF4444),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Obx(
          () => Text(
            controller.balanceDue.value > 0
                ? '₹${controller.balanceDue.value.toStringAsFixed(2)} will be recorded in Customer Outstanding'
                : 'Fully Settled (No Outstanding)',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: controller.balanceDue.value > 0
                  ? const Color(0xFFEF4444)
                  : const Color(0xFF10B981),
            ),
          ),
        ),
        Obx(() {
          if (controller.balanceDue.value <= 0) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              const InputfiledLableText('Payment Due Date', isRequired: true),
              const SizedBox(height: 6),
              InkWell(
                onTap: () => controller.selectDate(Get.context!, false),
                borderRadius: BorderRadius.circular(8),
                child: InputDecorator(
                  decoration: _inputDecoration(
                    suffixIcon: const Icon(
                      Icons.calendar_today,
                      size: 16,
                      color: Color(0xFFEF4444),
                    ),
                  ),
                  child: Text(
                    controller.paymentDueDate.value != null
                        ? DateFormat(
                            'dd-MM-yyyy',
                          ).format(controller.paymentDueDate.value!)
                        : 'Select due date',
                    style: TextStyle(
                      fontSize: 12,
                      color: controller.paymentDueDate.value != null
                          ? const Color(0xFF1F2937)
                          : const Color(0xFF9CA3AF),
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ],
    ),
  );

  Widget _buildSaleExpensesSection() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFFFFFBF5),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFFED7AA)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFFED7AA).withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.local_shipping_outlined,
                size: 18,
                color: Color(0xFFEA580C),
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add Sale Expenses',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  Text(
                    'Transport, Labor, Loading, Packaging linked to this sale',
                    style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                  ),
                ],
              ),
            ),
            Obx(
              () => Switch(
                value: controller.hasSaleExpenses.value,
                onChanged: controller.toggleSaleExpenses,
                activeThumbColor: AppColors.primary,
              ),
            ),
          ],
        ),
        Obx(() {
          if (!controller.hasSaleExpenses.value) return const SizedBox.shrink();
          return Column(
            children: [
              const SizedBox(height: 12),
              ...List.generate(
                controller.saleExpenses.length,
                (index) => _buildExpenseRow(index),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: controller.addExpenseRow,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFFE5E7EB),
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add, size: 16, color: AppColors.primary),
                      SizedBox(width: 4),
                      Text(
                        'Add Expense Item',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Sale Expenses:',
                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                  Obx(
                    () => Text(
                      '₹ ${controller.totalSaleExpenses.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFEF4444),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        }),
      ],
    ),
  );

  Widget _buildExpenseRow(int index) {
    final expense = controller.saleExpenses[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Category', style: TextStyle(fontSize: 9)),
                    const SizedBox(height: 4),
                    Obx(() {
                      final categories = controller.expenseCategories;
                      final selectedCategory =
                          categories.contains(expense.category)
                          ? expense.category
                          : categories.isNotEmpty
                          ? categories.first
                          : null;

                      return SearchableDropdown<String>(
                        value: selectedCategory,
                        decoration: _inputDecoration(
                          hint: categories.isEmpty ? 'No categories' : null,
                        ),
                        items: categories
                            .map(
                              (category) => DropdownMenuItem<String>(
                                value: category,
                                child: Text(
                                  category,
                                  style: const TextStyle(fontSize: 11),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        displayItem: (v) => v,
                        onChanged: categories.isEmpty
                            ? null
                            : (category) {
                                if (category != null) {
                                  expense.category = category;
                                  controller.saleExpenses.refresh();
                                }
                              },
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Amount (₹)', style: TextStyle(fontSize: 9)),
                    const SizedBox(height: 4),
                    TextField(
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration(hint: '0.00'),
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF1F2937),
                      ),
                      onChanged: (val) {
                        expense.amount = double.tryParse(val) ?? 0;
                        controller.saleExpenses.refresh();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: () => controller.removeExpenseRow(index),
                icon: const Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: Color(0xFFEF4444),
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Row(
          //   children: [
          //     Expanded(
          //       child: Column(
          //         crossAxisAlignment: CrossAxisAlignment.start,
          //         children: [
          //           const Text(
          //             'Vendor / Transporter',
          //             style: TextStyle(fontSize: 9, ),
          //           ),
          //           const SizedBox(height: 4),
          //           DropdownButtonFormField<int>(
          //             isDense: true,
          //             decoration: _inputDecoration(),
          //             style: const TextStyle(
          //               fontSize: 11,
          //               color: Color(0xFF1F2937),
          //             ),
          //             hint: const Text(
          //               'Direct / Unlinked',
          //               style: TextStyle(fontSize: 11),
          //             ),
          //             items: [
          //               const DropdownMenuItem<int>(
          //                 child: Text(
          //                   'Direct / Unlinked',
          //                   style: TextStyle(fontSize: 11),
          //                 ),
          //               ),
          //               ...controller.vendors.map(
          //                 (v) => DropdownMenuItem<int>(
          //                   value: v['id'] as int?,
          //                   child: Text(
          //                     v['vendor_name'] ?? '',
          //                     style: const TextStyle(fontSize: 11),
          //                   ),
          //                 ),
          //               ),
          //             ],
          //             onChanged: (val) {
          //               expense.vendorId = val;
          //               controller.saleExpenses.refresh();
          //             },
          //           ),
          //         ],
          //       ),
          //     ),
          //     // const SizedBox(width: 8),
          //     // Expanded(
          //     //   child: Column(
          //     //     crossAxisAlignment: CrossAxisAlignment.start,
          //     //     children: [
          //     //       const Text(
          //     //         'Remarks',
          //     //         style: TextStyle(fontSize: 9, ),
          //     //       ),
          //     //       const SizedBox(height: 4),
          //     //       TextField(
          //     //         decoration: _inputDecoration(
          //     //           hint: 'e.g. Freight to Mandi',
          //     //         ),
          //     //         style: const TextStyle(
          //     //           fontSize: 11,
          //     //           color: Color(0xFF1F2937),
          //     //         ),
          //     //         onChanged: (val) {
          //     //           expense.note = val;
          //     //         },
          //     //       ),
          //     //     ],
          //     //   ),
          //     // ),
          //   ],
          // ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Vendor / Transporter', style: TextStyle(fontSize: 9)),
              const SizedBox(height: 4),
              SearchableDropdown<int>(
                value: null,
                decoration: _inputDecoration(),
                hint: const Text(
                  'Direct / Unlinked',
                  style: TextStyle(fontSize: 11),
                ),
                items: [
                  const DropdownMenuItem<int>(
                    child: Text(
                      'Direct / Unlinked',
                      style: TextStyle(fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ...controller.vendors.map(
                    (v) => DropdownMenuItem<int>(
                      value: v['id'] as int?,
                      child: Text(
                        v['vendor_name'] ?? '',
                        style: const TextStyle(fontSize: 11),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                displayItem: (v) =>
                    '${controller.vendors.firstWhereOrNull((x) => x['id'] == v)?['vendor_name'] ?? ''}',
                onChanged: (val) {
                  expense.vendorId = val;
                  controller.saleExpenses.refresh();
                },
              ),
            ],
          ),
          const SizedBox(height: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Remarks', style: TextStyle(fontSize: 9)),
              const SizedBox(height: 4),
              TextField(
                decoration: _inputDecoration(hint: 'e.g. Freight to Mandi'),
                style: const TextStyle(fontSize: 11, color: Color(0xFF1F2937)),
                onChanged: (val) {
                  expense.note = val;
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSaleSummaryCard() => Obx(() {
    final buyerName = _getSelectedBuyerName();
    final itemName =
        controller.selectedHarvestedCrop.value?.cropName ??
        (controller.customItemName.value.isNotEmpty
            ? controller.customItemName.value
            : '--');
    final farmName = controller.selectedFarm.value?.name ?? 'All / Unspecified';
    final qty = controller.quantityController.text.isNotEmpty
        ? '${controller.quantityController.text} ${controller.selectedUnit.value}'
        : '0.00 ${controller.selectedUnit.value}';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
            ),
            child: const Row(
              children: [
                Icon(Icons.receipt_long, size: 18, color: AppColors.primary),
                SizedBox(width: 8),
                Text(
                  'Sale Summary',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                _summaryRow(
                  'Customer / Buyer',
                  buyerName.isNotEmpty ? buyerName : '--',
                ),
                const SizedBox(height: 8),
                _summaryRow('Item / Produce', itemName),
                const SizedBox(height: 8),
                _summaryRow('Farm Plot', farmName),
                const SizedBox(height: 8),
                _summaryRow('Quantity', qty),
                const Divider(height: 20),
                _summaryRow(
                  'Subtotal Valuation',
                  '₹ ${controller.subtotalValuation.value.toStringAsFixed(2)}',
                ),
                const SizedBox(height: 6),
                _summaryRow(
                  'GST (${controller.gstRate.value == 'custom' ? '${controller.customGstRateController.text}%' : '${controller.gstRate.value}%'})',
                  '+ ₹ ${controller.gstAmountValue.value.toStringAsFixed(2)}',
                ),
                if (controller.discountAmountValue.value > 0) ...[
                  const SizedBox(height: 6),
                  _summaryRow(
                    'Discount${controller.discountType.value == 'percent' ? ' (${controller.discountController.text}%)' : ''}',
                    '- ₹ ${controller.discountAmountValue.value.toStringAsFixed(2)}',
                    valueColor: const Color(0xFFEF4444),
                  ),
                ],
                if (controller.commissionAmountValue.value > 0) ...[
                  const SizedBox(height: 6),
                  _summaryRow(
                    'Commission${controller.commissionType.value == 'percent' ? ' (${controller.commissionController.text}%)' : ''}',
                    '- ₹ ${controller.commissionAmountValue.value.toStringAsFixed(2)}',
                    valueColor: AppColors.primary,
                  ),
                ],
                if (controller.hasSaleExpenses.value &&
                    controller.totalSaleExpenses > 0) ...[
                  const SizedBox(height: 6),
                  _summaryRow(
                    'Sale Expenses',
                    '- ₹ ${controller.totalSaleExpenses.toStringAsFixed(2)}',
                    valueColor: const Color(0xFFEF4444),
                  ),
                ],
                const Divider(height: 20),
                // Net Total Box
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFA7F3D0)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'NET TOTAL PAYABLE',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF64748B),
                                  letterSpacing: 0.5,
                                ),
                              ),
                              Text(
                                'Buyer Invoice Total',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Color(0xFF94A3B8),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '₹ ${controller.netAmount.value.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '✓ Paid Amount (Received):',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF10B981),
                            ),
                          ),
                          Text(
                            '₹ ${double.tryParse(controller.paidAmountController.text)?.toStringAsFixed(2) ?? '0.00'}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF10B981),
                            ),
                          ),
                        ],
                      ),
                      if (controller.balanceDue.value > 0) ...[
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              '✗ Balance Due (Outstanding):',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFEF4444),
                              ),
                            ),
                            Text(
                              '₹ ${controller.balanceDue.value.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFEF4444),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (controller.hasSaleExpenses.value &&
                          controller.totalSaleExpenses > 0) ...[
                        const Divider(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Farmer Realized Inflow',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                                Text(
                                  '(Paid Amount - Sale Expenses)',
                                  style: TextStyle(
                                    fontSize: 8,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '₹ ${controller.realizedInflow.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF3B82F6),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '📅 ${controller.closeDate.value != null ? DateFormat('dd-MM-yyyy').format(controller.closeDate.value!) : '--'}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    Text(
                      '💳 ${controller.paymentMethodController.text.isNotEmpty ? controller.paymentMethodController.text : 'Bank Transfer'}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  });

  String _getSelectedBuyerName() {
    if (controller.selectedCustomerId.value != null) {
      final customer = controller.customers.firstWhereOrNull(
        (c) => c['id'] == controller.selectedCustomerId.value,
      );
      if (customer != null) {
        final name = customer['name'] ?? '';
        final company = customer['company_name'] ?? '';
        return company.isNotEmpty ? '$name - $company' : name;
      }
    }
    return '';
  }

  Widget _summaryRow(String label, String value, {Color? valueColor}) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
      ),
      Text(
        value,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: valueColor ?? const Color(0xFF1F2937),
        ),
      ),
    ],
  );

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
              onPressed: controller.isSaving.value ? null : controller.save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.primary.withValues(
                  alpha: 0.5,
                ),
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
                          controller.isEditMode ? 'Update Sale' : 'Save Sale',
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
}
