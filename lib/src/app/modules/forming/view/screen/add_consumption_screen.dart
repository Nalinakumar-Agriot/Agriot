import 'package:argiot/src/app/widgets/searchable_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../../../../core/app_style.dart';
import '../../../../widgets/custom_app_bar.dart';
import '../../../../widgets/inputfiled_lable_text.dart';
import '../../../registration/model/dropdown_item.dart';
import '../../controller/consumption_controller.dart';
import '../../model/consumption_utility_model.dart';
import '../../model/land.dart';

class AddConsumptionScreen extends GetView<ConsumptionController> {
  final int farmId;
  const AddConsumptionScreen({super.key, required this.farmId});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: const CustomAppBar(
      titleText: 'Log Resource Usage',
      showBackButton: true,
    ),
    body: Column(
      children: [
        // _buildHeader(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Form(
              key: controller.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLocationCard(),
                  const SizedBox(height: 10),
                  _buildResourceTabSelector(),
                  const SizedBox(height: 10),
                  _buildResourceForm(),
                  const SizedBox(height: 10),
                  _buildExpenseCalculation(),
                  // const SizedBox(height: 20),
                  // _buildFooter(),
                  // const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
    bottomNavigationBar: _buildFooter(),
  );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 1: TARGET LOCATION
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildLocationCard() => _buildSectionCard(
    icon: Icons.location_on_rounded,
    iconColor: AppColors.primary,
    title: 'Target Land & Field Sector',
    subtitle: 'Assign consumption to a specific farm and active crop sector',
    children: [
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const InputfiledLableText('Target Farm Land', isRequired: true),
                const SizedBox(height: 5),
                Obx(
                  () => _buildDropdown<Land>(
                    items: controller.farms,
                    value: controller.selectedFarm.value,
                    hint: controller.isLoadingFarms.value
                        ? 'Loading farms...'
                        : 'Select Farm',
                    displayItem: (land) =>
                        '${land.name} (${land.measurementValue.toStringAsFixed(0)} Ac)',
                    onChanged: (v) {
                      controller.selectedFarm.value = v;
                      if (v != null) controller.loadCropSplits(v.id);
                    },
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
                    items: controller.cropSplits,
                    value: controller.selectedCropSplit.value,
                    hint: controller.isLoadingCropSplits.value
                        ? 'Loading fields...'
                        : 'Select Crop',
                    displayItem: (split) => split.name,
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
  // RESOURCE CATEGORY TABS
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildResourceTabSelector() => Obx(
    () => Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _buildTab(0, Icons.warehouse_rounded, 'Warehouse'),
          _buildTab(1, Icons.directions_car_rounded, 'Vehicles'),
          _buildTab(2, Icons.build_rounded, 'Tools'),
        ],
      ),
    ),
  );

  Widget _buildTab(int index, IconData icon, String label) {
    final isActive = controller.selectedTabIndex.value == index;
    Color activeColor;
    switch (index) {
      case 1:
        activeColor = AppColors.info;
        break;
      case 2:
        activeColor = AppColors.purple;
        break;
      default:
        activeColor = AppColors.primary;
    }
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.selectedTabIndex.value = index,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isActive ? activeColor : AppColors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: activeColor.withValues(alpha: 0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 15,
                color: isActive ? AppColors.white : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isActive ? AppColors.white : AppColors.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 2: RESOURCE FORM
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildResourceForm() => Obx(() {
    switch (controller.selectedTabIndex.value) {
      case 0:
        return _buildWarehouseForm();
      case 1:
        return _buildFleetForm();
      case 2:
        return _buildToolsForm();
      default:
        return _buildWarehouseForm();
    }
  });

  Widget _buildWarehouseForm() => _buildSectionCard(
    icon: Icons.inventory_2_rounded,
    iconColor: AppColors.indigo,
    title: 'Warehouse Stock Consumption',
    subtitle: 'Deduct seeds, fertilizers, pesticides, or consumable supplies',
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const InputfiledLableText('Select Warehouse Item *'),
          const SizedBox(height: 5),
          Obx(
            () => _buildDropdown<ConsumptionUtility>(
              items: controller.warehouseUtilities,
              value: controller.selectedUtility.value,
              hint: controller.isLoadingUtilities.value
                  ? 'Loading items...'
                  : 'Choose warehouse item',
              displayItem: (u) =>
                  '${u.itemName} (${u.category} - Available: ${u.quantity} ${u.unit})',
              onChanged: (v) => controller.onUtilityChanged(v),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: Obx(() {
              final unit = controller.selectedUtility.value?.unit ?? 'units';
              return _buildTextField(
                label: 'Quantity ($unit) *',
                controller: controller.quantityController,
                hint: 'e.g. 10',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              );
            }),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildTextField(
              label: 'Unit Price (₹ / unit)',
              controller: controller.unitPriceController,
              hint: '0.00',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
          ),
        ],
      ),
    ],
  );

  Widget _buildFleetForm() => _buildSectionCard(
    icon: Icons.local_shipping_rounded,
    iconColor: AppColors.warning,
    title: 'Fleet & Vehicle Log',
    subtitle: 'Operating hours, diesel/fuel usage and machinery dispatch',
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const InputfiledLableText('Select Fleet Vehicle'),
          const SizedBox(height: 5),
          Obx(
            () => _buildDropdown<ConsumptionUtility>(
              items: controller.vehicleUtilities,
              value: controller.selectedVehicle.value,
              hint: controller.isLoadingUtilities.value
                  ? 'Loading vehicles...'
                  : 'Custom / Other Fleet Vehicle',
              displayItem: (u) => '${u.itemName} (${u.category})',
              onChanged: (v) => controller.onVehicleChanged(v),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      _buildTextField(
        label: 'Vehicle / Machine Name',
        controller: controller.vehicleNameController,
        hint: 'e.g. TATA AC / Tractor',
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _buildTextField(
              label: 'Fuel Quantity (Liters)',
              isrqueste: true,
              controller: controller.quantityController,
              hint: 'e.g. 15.0',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildTextField(
              label: 'Fuel Rate (₹ / Liter)',
              controller: controller.unitPriceController,
              hint: 'e.g. 96.50',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
          ),
        ],
      ),
    ],
  );

  Widget _buildToolsForm() => _buildSectionCard(
    icon: Icons.handyman_rounded,
    iconColor: AppColors.info,
    title: 'Machinery & Tools Usage',
    subtitle: 'Sprayers, tillers, harvesters or power equipment runtime',
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const InputfiledLableText('Select Tool / Equipment'),
          const SizedBox(height: 5),
          Obx(
            () => _buildDropdown<ConsumptionUtility>(
              items: controller.toolUtilities,
              value: controller.selectedTool.value,
              hint: controller.isLoadingUtilities.value
                  ? 'Loading tools...'
                  : 'Custom / Other Tool',
              displayItem: (u) => '${u.itemName} (${u.category})',
              onChanged: (v) => controller.onToolChanged(v),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      _buildTextField(
        label: 'Tool / Machine Name',
        controller: controller.toolNameController,
        hint: 'e.g. Screw Driver / Rotavator',
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _buildTextField(
              label: 'Operating Duration (Hours / Days)',
              isrqueste: true,
              controller: controller.quantityController,
              hint: 'e.g. 4.0',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildTextField(
              label: 'Hourly Usage Rate (₹ / Hour) - Optional',
              controller: controller.unitPriceController,
              hint: '0.00',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
          ),
        ],
      ),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════
  // LIVE EXPENSE CALCULATION CARD
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildExpenseCalculation() => ListenableBuilder(
    listenable: Listenable.merge([
      controller.quantityController,
      controller.unitPriceController,
    ]),
    builder: (context, _) {
      final qty = double.tryParse(controller.quantityController.text) ?? 0;
      final rate = double.tryParse(controller.unitPriceController.text) ?? 0;
      final total = qty * rate;
      String unit;
      switch (controller.selectedTabIndex.value) {
        case 1:
          unit = 'Liters';
          break;
        case 2:
          unit = 'Hours';
          break;
        default:
          unit = controller.selectedUtility.value?.unit ?? 'Units';
      }

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 12,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'Calculated Expense Amount',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹ ${total.toStringAsFixed(2)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      '$qty $unit × ₹${rate.toStringAsFixed(2)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
      );
    },
  );

  // ═══════════════════════════════════════════════════════════════════
  // ACTION FOOTER
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildFooter() => SafeArea(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 48,
              child: OutlinedButton(
                onPressed: () => Get.back(),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  foregroundColor: AppColors.textSecondary,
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
                  onPressed: isBusy ? null : () => controller.submit(farmId),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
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
                            color: AppColors.white,
                          ),
                        )
                      : const Icon(Icons.check_circle_outline, size: 18),
                  label: Text(
                    isBusy ? 'Logging...' : 'Record Consumption & Log Expense',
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
      ),
    ),
  );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION SHELL & BUILDERS
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildSectionCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) => Container(
    padding: const EdgeInsets.all(14),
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
              // child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 5),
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
                  // const SizedBox(height: 1),
                  // Text(
                  //   subtitle,
                  //   style: const TextStyle(fontSize: 10, color: _subtitleColor),
                  // ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...children,
      ],
    ),
  );

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    bool isrqueste = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      InputfiledLableText(label, isRequired: isrqueste),
      const SizedBox(height: 5),
      TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.disable, fontSize: 13),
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
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.danger),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.danger),
          ),
        ),
      ),
    ],
  );

  Widget _buildDropdown<T>({
    required List<T> items,
    required T? value,
    required String hint,
    required String Function(T) displayItem,
    required ValueChanged<T?> onChanged,
  }) {
    final T? safeValue = (value != null && items.contains(value))
        ? value
        : null;
    return SearchableDropdown<T>(
      value: safeValue,
      displayItem: displayItem,
      hint: Text(
        hint,
        style: const TextStyle(fontSize: 13, color: AppColors.disable),
      ),
      items: items
          .map(
            (item) => DropdownMenuItem<T>(
              value: item,
              child: Text(
                displayItem(item),
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.background,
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
