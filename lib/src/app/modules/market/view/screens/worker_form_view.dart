import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/quick_add_utils.dart';
import '../../../../../core/app_colors.dart';
import '../../../../widgets/searchable_dropdown.dart';
import '../../../../widgets/custom_app_bar.dart';
import '../../controller/worker_form_controller.dart';

class WorkerFormView extends GetView<WorkerFormController> {
  const WorkerFormView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: Obx(
        () => CustomAppBar(
          titleText: controller.isEditMode.value
              ? 'Edit Operator Profile'
              : 'Add Labour / Worker',
          showBackButton: true,
        ),
      ),
    ),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        child: Obx(
          () => Form(
            key: controller.formKey,
            autovalidateMode: controller.submitted.value
                ? AutovalidateMode.onUserInteraction
                : AutovalidateMode.disabled,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionCard(
                  icon: Icons.person_rounded,
                  iconColor: AppColors.primary,
                  title: 'Basic Information',
                  subtitle: 'Name, designation and skill',
                  children: [
                    _buildLabel('Name *'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: controller.nameController,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Name is required'
                          : null,
                      decoration: _inputDecoration('Eg: Ramesh Kumar'),
                    ),
                    const SizedBox(height: 14),
                    Obx(
                      () => _buildDropdownRow(
                        label: 'Designation',
                        value: controller.designation.value.isEmpty
                            ? null
                            : controller.designation.value,
                        items: controller.designationOptions,
                        hint: 'Select Designation',
                        onChanged: (v) =>
                            controller.designation.value = v ?? '',
                        onAdd: () => _quickAdd(
                          'Designation',
                          controller.quickAddDesignation,
                          controller.designationOptions,
                          (v) => controller.designation.value = v,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Obx(
                      () => _buildDropdownRow(
                        label: 'Skill',
                        value: controller.skill.value.isEmpty
                            ? null
                            : controller.skill.value,
                        items: controller.skillOptions,
                        hint: 'Select Skill',
                        onChanged: (v) => controller.skill.value = v ?? '',
                        onAdd: () => _quickAdd(
                          'Skill',
                          controller.quickAddSkill,
                          controller.skillOptions,
                          (v) => controller.skill.value = v,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _buildSectionCard(
                  icon: Icons.payments_rounded,
                  iconColor: AppColors.success,
                  title: 'Wage & Contact',
                  subtitle: 'Daily wage rate and contact phone',
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Daily Wage Rate (₹) *'),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: controller.wageRateController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? 'Wage rate is required'
                                    : null,
                                decoration: _inputDecoration('120.00'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Obx(
                            () => _buildDropdownRow(
                              label: 'Unit',
                              value: controller.wageUnit.value,
                              items: controller.wageUnitOptions,
                              hint: 'Unit',
                              onChanged: (v) =>
                                  controller.wageUnit.value = v ?? 'Day',
                              onAdd: () => _quickAdd(
                                'Wage Unit',
                                controller.quickAddWageUnit,
                                controller.wageUnitOptions,
                                (v) => controller.wageUnit.value = v,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _buildLabel('Contact Phone'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: controller.phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: _inputDecoration('+91 98765 43210'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _buildSectionCard(
                  icon: Icons.location_on_rounded,
                  iconColor: AppColors.warning,
                  title: 'Location & Status',
                  subtitle: 'State, city, status and address',
                  children: [
                    _buildLabel('Worker State *'),
                    const SizedBox(height: 6),
                    Obx(
                      () => SearchableDropdown<String>(
                        value:
                            controller.states.any(
                              (s) => s.name == controller.stateName.value,
                            )
                            ? controller.stateName.value
                            : null,
                        displayItem: (v) => v,
                        decoration: _inputDecoration('Select State'),
                        items: [
                          const DropdownMenuItem(
                            value: '',
                            child: Text('Select State'),
                          ),
                          ...controller.states.map(
                            (s) => DropdownMenuItem(
                              value: s.name,
                              child: Text(s.name),
                            ),
                          ),
                        ],
                        onChanged: (v) {
                          controller.stateName.value = v ?? '';
                          controller.cityName.value = '';
                          if (v != null && v.isNotEmpty) {
                            controller.loadCities(v);
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildLabel('City'),
                    const SizedBox(height: 6),
                    Obx(
                      () => SearchableDropdown<String>(
                        value:
                            controller.cities.any(
                              (c) => c.name == controller.cityName.value,
                            )
                            ? controller.cityName.value
                            : (controller.cityName.value.isEmpty ? '' : null),
                        displayItem: (v) => v,
                        decoration: _inputDecoration('Select City'),
                        items: [
                          const DropdownMenuItem(
                            value: '',
                            child: Text('Select City'),
                          ),
                          ...controller.cities.map(
                            (c) => DropdownMenuItem(
                              value: c.name,
                              child: Text(c.name),
                            ),
                          ),
                        ],
                        onChanged: (v) => controller.cityName.value = v ?? '',
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildLabel('Worker State (Status) *'),
                    const SizedBox(height: 6),
                    Obx(
                      () => SearchableDropdown<String>(
                        value: controller.status.value,
                        displayItem: (v) => v,
                        decoration: _inputDecoration('Select status'),
                        items: WorkerFormController.statusOptions
                            .map(
                              (s) => DropdownMenuItem(value: s, child: Text(s)),
                            )
                            .toList(),
                        onChanged: (v) =>
                            controller.status.value = v ?? 'Available',
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildLabel('Address'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: controller.addressController,
                      maxLines: 2,
                      decoration: _inputDecoration(
                        'Enter complete worker address...',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _buildSectionCard(
                  icon: Icons.notes_rounded,
                  iconColor: AppColors.info,
                  title: 'Notes',
                  subtitle: 'Remarks, schedule or experience',
                  children: [
                    TextFormField(
                      controller: controller.notesController,
                      maxLines: 2,
                      decoration: _inputDecoration(
                        'Any specific remarks, availability schedule, or experience notes...',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildActionButtons(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _buildActionButtons() => Row(
    children: [
      Expanded(
        child: SizedBox(
          height: 50,
          child: OutlinedButton(
            onPressed: () => Get.back(),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFD0D5DD)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              foregroundColor: const Color(0xFF5A6B7C),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            child: const Text('Cancel'),
          ),
        ),
      ),
      const SizedBox(width: 16),
      Expanded(
        flex: 2,
        child: Obx(
          () => SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: controller.isSaving.value
                  ? null
                  : () => controller.submit(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.primary.withValues(
                  alpha: 0.5,
                ),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              child: controller.isSaving.value
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Save profile details'),
            ),
          ),
        ),
      ),
    ],
  );

  Future<void> _quickAdd(
    String title,
    Future<String> Function(String) onAdd,
    List<String> existingItems,
    void Function(String) onPicked,
  ) async {
    final ctrl = TextEditingController();
    var isSubmitting = false;
    String? existingMatch;
    final result = await Get.dialog<String>(
      StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text('Add $title'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: ctrl,
                enabled: !isSubmitting,
                autofocus: true,
                onChanged: (value) => setDialogState(
                  () => existingMatch = findQuickAddName(existingItems, value),
                ),
                decoration: InputDecoration(hintText: 'Enter $title name'),
              ),
              if (existingMatch != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Already available: "$existingMatch" — it will be selected',
                  style: const TextStyle(
                    color: Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: isSubmitting ? null : () => Get.back(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: isSubmitting
                  ? null
                  : () async {
                      final value = ctrl.text.trim();
                      if (value.isEmpty) return;
                      final existing = findQuickAddName(existingItems, value);
                      if (existing != null) {
                        if (dialogContext.mounted) {
                          Get.back(result: existing);
                        }
                        return;
                      }
                      setDialogState(() => isSubmitting = true);
                      try {
                        final saved = await onAdd(
                          value.replaceAll(RegExp(r'\s+'), ' '),
                        );
                        if (dialogContext.mounted && saved.isNotEmpty) {
                          Get.back(result: saved);
                        }
                      } catch (error) {
                        Get.snackbar('Error', error.toString());
                      } finally {
                        if (dialogContext.mounted) {
                          setDialogState(() => isSubmitting = false);
                        }
                      }
                    },
              child: isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(existingMatch == null ? 'Add' : 'Select Existing'),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
    if (result != null) {
      onPicked(result);
    }
  }

  Widget _buildLabel(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: Color(0xFF374151),
    ),
  );

  InputDecoration _inputDecoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF9CA3AF)),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFFDC2626)),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.5),
    ),
  );

  Widget _buildDropdownRow({
    required String label,
    required String? value,
    required List<String> items,
    required String hint,
    required ValueChanged<String?> onChanged,
    required VoidCallback onAdd,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildLabel(label),
          InkWell(
            onTap: onAdd,
            child: const Row(
              children: [
                Icon(Icons.add, size: 13, color: Color(0xFF2563EB)),
                SizedBox(width: 2),
                Text(
                  'Add',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2563EB),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      SearchableDropdown<String>(
        value: value != null && items.contains(value) ? value : null,
        displayItem: (v) => v,
        decoration: _inputDecoration(hint),
        items: [
          DropdownMenuItem(value: null, child: Text(hint)),
          ...items.map((i) => DropdownMenuItem(value: i, child: Text(i))),
        ],
        onChanged: onChanged,
      ),
    ],
  );

  Widget _buildSectionCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.border),
      boxShadow: [
        BoxShadow(
          color: AppColors.black.withValues(alpha: 0.02),
          blurRadius: 6,
          offset: const Offset(0, 1),
        ),
      ],
    ),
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
}
