import 'package:argiot/src/core/app_style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../../../../core/quick_add_utils.dart';
import '../../../../widgets/searchable_dropdown.dart';
import '../../controller/create_agri_location_controller.dart';

/// The "Create New Agri Location" form body (fields only — the screen owns
/// the Scaffold, app bar and submit bar).
class AgriLocationFormFields extends StatelessWidget {
  final CreateAgriLocationController controller;

  const AgriLocationFormFields({super.key, required this.controller});

  @override
  Widget build(BuildContext context) => Form(
    key: controller.formKey,
    autovalidateMode: AutovalidateMode.onUserInteraction,
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionCard(
          icon: Icons.person_rounded,
          iconColor: AppColors.primary,
          title: 'Basic Information',
          subtitle: 'Name, type and contact person',
          children: [
            _label('Name *'),
            TextFormField(
              controller: controller.nameController,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              decoration: _decoration(
                'Eg: North Valley Agro-Marketing Authority',
              ),
            ),
            const SizedBox(height: 12),
            _buildLocationTypeField(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Contact Person Name'),
                      TextFormField(
                        controller: controller.contactPersonController,
                        decoration: _decoration('Eg: Rajesh Kumar'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Designation'),
                      TextFormField(
                        controller: controller.designationController,
                        decoration: _decoration(
                          'Eg: Branch Officer, Field Manager',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        _buildSectionCard(
          icon: Icons.call_rounded,
          iconColor: AppColors.info,
          title: 'Contact Details',
          subtitle: 'Phone, email and website',
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Contact Number'),
                      TextFormField(
                        controller: controller.phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: _decoration('+91 98765 43210'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Mail ID'),
                      TextFormField(
                        controller: controller.emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _decoration('contact@agrihub.com'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _label('Website Link'),
            TextFormField(
              controller: controller.websiteController,
              decoration: _decoration('Eg: https://agrihub.com'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _buildSectionCard(
          icon: Icons.location_on_rounded,
          iconColor: AppColors.warning,
          title: 'Address & Notes',
          subtitle: 'Full address and additional details',
          children: [
            _label('Full Address'),
            TextFormField(
              controller: controller.addressController,
              maxLines: 3,
              decoration: _decoration('Enter complete location address...'),
            ),
            const SizedBox(height: 12),
            _label('Notes'),
            TextFormField(
              controller: controller.notesController,
              maxLines: 2,
              decoration: _decoration(
                'Enter any additional details, operating hours, etc...',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    ),
  );

  Widget _buildLocationTypeField() => Obx(() {
    final options = controller.classOptions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _label('Location Type *'),
            InkWell(
              onTap: _quickAddClass,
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
        SearchableDropdown<String>(
          value: options.contains(controller.serviceClass.value)
              ? controller.serviceClass.value
              : null,
          displayItem: (v) => v,
          decoration: _decoration('Select Location Type'),
          items: [
            const DropdownMenuItem(
              value: '',
              child: Text('Select Location Type'),
            ),
            ...options.map((c) => DropdownMenuItem(value: c, child: Text(c))),
          ],
          validator: (v) =>
              (v == null || v.isEmpty) ? 'Location Type is required' : null,
          onChanged: (v) => controller.serviceClass.value = v ?? '',
        ),
      ],
    );
  });

  Future<void> _quickAddClass() async {
    final ctrl = TextEditingController();
    var isSubmitting = false;
    String? existingMatch;
    await Get.dialog<void>(
      StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Add Location Type'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: ctrl,
                enabled: !isSubmitting,
                autofocus: true,
                onChanged: (value) => setDialogState(
                  () => existingMatch = findQuickAddName(
                    controller.classOptions,
                    value,
                  ),
                ),
                decoration: const InputDecoration(
                  hintText: 'e.g. Soil Lab, Seed Center',
                ),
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
                      final existing = findQuickAddName(
                        controller.classOptions,
                        value,
                      );
                      if (existing != null) {
                        controller.serviceClass.value = existing;
                        if (dialogContext.mounted) Get.back();
                        Get.snackbar(
                          'Success',
                          'Location type "$existing" already available. Selected it.',
                          snackPosition: SnackPosition.BOTTOM,
                        );
                        return;
                      }
                      setDialogState(() => isSubmitting = true);
                      try {
                        final saved = await controller.quickAddServiceClass(
                          value.replaceAll(RegExp(r'\s+'), ' '),
                        );
                        controller.serviceClass.value = saved;
                        if (dialogContext.mounted) Get.back();
                      } catch (error) {
                        Get.snackbar(
                          'Error',
                          error.toString(),
                          snackPosition: SnackPosition.BOTTOM,
                        );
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
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Color(0xFF374151),
      ),
    ),
  );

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

  InputDecoration _decoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(fontSize: 13, color: AppColors.disable),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
}
