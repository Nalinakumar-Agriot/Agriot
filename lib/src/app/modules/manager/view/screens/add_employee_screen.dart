import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:argiot/src/app/widgets/profile_avathar.dart';
import 'package:argiot/src/app/widgets/searchable_dropdown.dart';
import 'package:argiot/src/core/app_style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/app_colors.dart';
import '../../../../service/utils/utils.dart';
import '../../../../widgets/inputfiled_lable_text.dart';
import '../../controller/add_employee_controller.dart';

class AddEmployeeScreen extends GetView<AddEmployeeController> {
  const AddEmployeeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: CustomAppBar(
      title: Obx(
        () => Text(
          controller.existing.value == null
              ? 'Add Manager / Staff Member'
              : 'Edit Staff / Manager Details',
          style: const TextStyle(
            color: Color(0xFF475569),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ),
    body: Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),

            child: Form(
              key: controller.formKey,
              child: Obx(
                () => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: ProfileAvatar(
                        radius: 35,
                        localFile: controller.profileImage.value,
                        networkImageUrl: controller.resolveMediaUrl(
                          controller.existing.value?.profileImage,
                        ),
                        onTap: controller.pickProfileImage,
                        showEditBadge: true,
                      ),
                    ),
                    const SizedBox(height: 10),

                    _buildSectionCard(
                      icon: Icons.person_rounded,
                      iconColor: AppColors.primary,
                      title: 'Personal Details',
                      subtitle: 'Name, contact and date of birth',
                      children: [
                        const InputfiledLableText(
                          'Full Name ',
                          isRequired: true,
                        ),
                        const SizedBox(height: 6),
                        _buildTextField(
                          hint: 'e.g. Ramalingam',
                          controller: controller.nameController,
                          maxLength: 100,
                          validator: controller.validateName,
                        ),
                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const InputfiledLableText(
                                    'Mobile Number ',
                                    isRequired: true,
                                  ),
                                  const SizedBox(height: 6),
                                  _buildTextField(
                                    hint: '9876543210',
                                    maxLength: 10,
                                    controller: controller.phoneController,
                                    validator: controller.validateMobile,
                                    keyboardType: TextInputType.phone,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const InputfiledLableText('Date of Birth'),
                                  const SizedBox(height: 6),
                                  _buildDateField(),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const InputfiledLableText('Gender'),
                        const SizedBox(height: 6),
                        _buildDropdown(
                          value: controller.selectedGender.value,
                          items: ['', ...AddEmployeeController.genders],
                          placeholder: 'Select Gender',
                          onChanged: (value) {
                            controller.selectedGender.value = value ?? '';
                          },
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                    const SizedBox(height: 8),

                    _buildSectionCard(
                      icon: Icons.badge_rounded,
                      iconColor: AppColors.info,
                      title: 'Work Details',
                      subtitle: 'Designation and identity document',
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const InputfiledLableText('Designation'),
                                      GestureDetector(
                                        onTap:
                                            controller.showQuickAddDesignation,
                                        child: const Text(
                                          'Quick Add',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  _buildDesignationDropdown(),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const InputfiledLableText(
                                        'Document Type',
                                      ),
                                      GestureDetector(
                                        onTap:
                                            controller.showQuickAddDocumentType,
                                        child: const Text(
                                          'Quick Add',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  _buildDropdown(
                                    value:
                                        controller.selectedDocumentType.value,
                                    items: ['', ...controller.documentTypes],
                                    placeholder: 'Select Document',
                                    onChanged: (v) =>
                                        controller.selectedDocumentType.value =
                                            v == null || v.isEmpty ? null : v,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        const InputfiledLableText('Document File'),
                        const SizedBox(height: 6),
                        GestureDetector(
                          onTap: controller.pickDocumentFile,
                          child: Container(
                            height: 48,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: const Color(0xFFCBD5E1),
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              children: [
                                const SizedBox(width: 12),
                                const Icon(
                                  Icons.attach_file,
                                  size: 18,
                                  color: Color(0xFF94A3B8),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          controller.documentFile.value != null
                                              ? controller.fileNameFromPath(
                                                  controller
                                                      .documentFile
                                                      .value!
                                                      .path,
                                                )
                                              : (controller
                                                        .fileNameFromPath(
                                                          controller
                                                              .existing
                                                              .value
                                                              ?.documentFile,
                                                        )
                                                        .isNotEmpty
                                                    ? controller
                                                          .fileNameFromPath(
                                                            controller
                                                                .existing
                                                                .value!
                                                                .documentFile,
                                                          )
                                                    : 'Tap to upload document'),
                                          style: TextStyle(
                                            fontSize: 14,
                                            color:
                                                controller.documentFile.value !=
                                                        null ||
                                                    (controller
                                                                .existing
                                                                .value
                                                                ?.documentFile !=
                                                            null &&
                                                        controller
                                                            .existing
                                                            .value!
                                                            .documentFile!
                                                            .isNotEmpty)
                                                ? const Color(0xFF0F172A)
                                                : const Color(0xFF94A3B8),
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),

                                      if (controller.documentFile.value !=
                                              null ||
                                          (controller
                                                      .existing
                                                      .value
                                                      ?.documentFile !=
                                                  null &&
                                              controller
                                                  .existing
                                                  .value!
                                                  .documentFile!
                                                  .isNotEmpty))
                                        IconButton(
                                          onPressed: () async {
                                            if (controller.documentFile.value !=
                                                null) {
                                              openDocument(
                                                controller
                                                    .documentFile
                                                    .value!
                                                    .path,
                                              );
                                            } else if (controller
                                                        .existing
                                                        .value
                                                        ?.documentFile !=
                                                    null &&
                                                controller
                                                    .existing
                                                    .value!
                                                    .documentFile!
                                                    .isNotEmpty) {
                                              // Existing document may be a relative media path

                                              openDocument(
                                                controller
                                                    .existing
                                                    .value!
                                                    .documentFile!,
                                              );
                                            }
                                          },
                                          icon: const Icon(
                                            Icons.visibility_outlined,
                                            size: 20,
                                            color: Color.fromARGB(
                                              255,
                                              104,
                                              30,
                                              71,
                                            ),
                                          ),
                                          tooltip: 'View document',
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                    const SizedBox(height: 8),

                    _buildSectionCard(
                      icon: Icons.payments_rounded,
                      iconColor: AppColors.success,
                      title: 'Salary & Joining',
                      subtitle: 'Pay rate, frequency and joining date',
                      children: [
                        const InputfiledLableText('Salary Frequency'),
                        const SizedBox(height: 6),
                        _buildDropdown(
                          value: controller.selectedSalaryFrequency.value,
                          items: [
                            '',
                            ...AddEmployeeController.salaryFrequencies,
                          ],
                          placeholder: 'Select Salary Frequency',
                          onChanged: (v) =>
                              controller.selectedSalaryFrequency.value =
                                  v ?? '',
                        ),
                        const SizedBox(height: 8),

                        const InputfiledLableText(
                          'Salary (₹) ',
                          isRequired: true,
                        ),
                        const SizedBox(height: 6),
                        _buildTextField(
                          hint: 'Monthly/Weekly salary amount',
                          controller: controller.salaryController,
                          validator: controller.validateSalary,
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 8),

                        const InputfiledLableText(
                          'Joining Date ',
                          isRequired: true,
                        ),
                        const SizedBox(height: 6),
                        _buildJoiningDateField(),
                        const SizedBox(height: 8),
                      ],
                    ),
                    const SizedBox(height: 8),

                    _buildSectionCard(
                      icon: Icons.location_on_rounded,
                      iconColor: AppColors.warning,
                      title: 'Address & Role Status',
                      subtitle: 'Address, employment status and manager access',
                      children: [
                        const InputfiledLableText('Address'),
                        const SizedBox(height: 6),
                        _buildTextField(
                          hint: 'Enter full address',
                          controller: controller.addressController,
                          maxLines: 2,
                        ),
                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const InputfiledLableText('Status'),
                                  const SizedBox(height: 6),
                                  _buildDropdown(
                                    value: controller.selectedStatus.value,
                                    items: AddEmployeeController.statuses,
                                    onChanged: (v) =>
                                        controller.selectedStatus.value = v!,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: controller.isActingAsManager.value
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const InputfiledLableText(
                                          'Manager Access',
                                        ),
                                        const SizedBox(height: 6),
                                        Container(
                                          height: 48,
                                          alignment: Alignment.centerLeft,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: const Color(0xFFCBD5E1),
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: const Text(
                                            'Assigned by farm owner',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF64748B),
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  : Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const InputfiledLableText(
                                          'Manager Access',
                                        ),
                                        const SizedBox(height: 6),
                                        Container(
                                          height: 48,
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: const Color(0xFFCBD5E1),
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              const SizedBox(width: 12),
                                              Text(
                                                controller.isManagerRole.value
                                                    ? 'Yes'
                                                    : 'No',
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: Color(0xFF0F172A),
                                                ),
                                              ),
                                              const Spacer(),
                                              Switch(
                                                value: controller
                                                    .isManagerRole
                                                    .value,
                                                onChanged:
                                                    controller.setManagerRole,
                                                activeThumbColor:
                                                    AppColors.primary,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ],
                        ),
                        if (!controller.isManagerRole.value) ...[
                          const SizedBox(height: 8),
                          const InputfiledLableText('Under Manager'),
                          const SizedBox(height: 6),
                          _buildReportingManagerDropdown(),
                        ],
                      ],
                    ),

                    if (controller.isManagerRole.value &&
                        !controller.isActingAsManager.value) ...[
                      const SizedBox(height: 8),
                      _buildSectionCard(
                        icon: Icons.vpn_key_outlined,
                        iconColor: AppColors.primary,
                        title: 'Module Access Permissions',
                        subtitle: 'Grant manager access to specific modules',
                        children: [
                          // All Modules toggle
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'All Modules',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                              Switch(
                                value: controller.allModules.value,
                                onChanged: controller.setAllModules,
                                activeThumbColor: AppColors.primary,
                                activeTrackColor: AppColors.primary.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                            ],
                          ),

                          if (!controller.allModules.value) ...[
                            const SizedBox(height: 5),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: controller.availablePermissions.map((
                                perm,
                              ) {
                                final isSelected = controller
                                    .selectedPermissions
                                    .contains(perm);
                                return InkWell(
                                  onTap: () =>
                                      controller.togglePermission(perm),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(0xFFFEF3C7)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.primary
                                            : const Color(0xFFE2E8F0),
                                        width: isSelected ? 1.5 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          isSelected
                                              ? Icons.check_circle
                                              : Icons.circle_outlined,
                                          size: 16,
                                          color: isSelected
                                              ? AppColors.primary
                                              : const Color(0xFF94A3B8),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          perm,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: isSelected
                                                ? FontWeight.w600
                                                : FontWeight.w500,
                                            color: isSelected
                                                ? AppColors.primary
                                                : const Color(0xFF475569),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    ],

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: [
            Expanded(
              flex: 1,
              child: ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE2E4E8),
                  foregroundColor: const Color(0xFF475569),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Cancel',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: controller.submit,
                icon: const Icon(Icons.check, size: 18),
                label: Text(
                  controller.existing.value == null
                      ? 'Confirm Registration'
                      : 'Save Changes',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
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

  Widget _buildTextField({
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    int maxLength = 225,
    String? Function(String?)? validator,
  }) => TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    maxLines: maxLines,
    validator: validator,
    obscureText: false,
    maxLength: maxLength,
    style: const TextStyle(fontSize: 14, color: Color(0xFF0F172A)),
    decoration: InputDecoration(
      hintText: hint,
      counter: const SizedBox.shrink(),
      hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
      fillColor: Colors.white,
      filled: true,
    ),
  );

  Widget _buildDateField() => GestureDetector(
    onTap: () => controller.selectDate(joiningDate: false),
    child: AbsorbPointer(
      child: TextField(
        controller: controller.dateOfBirthController,
        style: const TextStyle(fontSize: 14, color: Color(0xFF0F172A)),
        decoration: InputDecoration(
          hintText: 'yyyy-mm-dd',
          hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
          suffixIcon: const Icon(
            Icons.calendar_today,
            size: 16,
            color: Color(0xFF94A3B8),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
          fillColor: Colors.white,
          filled: true,
        ),
      ),
    ),
  );

  Widget _buildJoiningDateField() => GestureDetector(
    onTap: () => controller.selectDate(joiningDate: true),
    child: AbsorbPointer(
      child: TextField(
        controller: controller.joiningDateController,
        style: const TextStyle(fontSize: 14, color: Color(0xFF0F172A)),
        decoration: InputDecoration(
          hintText: 'yyyy-mm-dd',
          hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
          suffixIcon: const Icon(
            Icons.calendar_today,
            size: 16,
            color: Color(0xFF94A3B8),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
          fillColor: Colors.white,
          filled: true,
        ),
      ),
    ),
  );

  Widget _buildDropdown({
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    String? placeholder,
  }) => SearchableDropdown<String>(
    value: (value != null && items.contains(value)) ? value : null,
    displayItem: (e) => e.isEmpty ? (placeholder ?? 'Select option') : e,
    hint: placeholder == null ? null : Text(placeholder),
    decoration: InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
      fillColor: Colors.white,
      filled: true,
    ),
    items: items
        .map(
          (e) => DropdownMenuItem(
            value: e,
            child: Text(
              e.isEmpty ? (placeholder ?? 'Select option') : e,
              style: const TextStyle(fontSize: 14, color: Color(0xFF0F172A)),
            ),
          ),
        )
        .toList(),
    onChanged: onChanged,
  );

  Widget _buildReportingManagerDropdown() {
    if (controller.isLoadingFormOptions.value) {
      return Container(
        height: 48,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFCBD5E1)),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    final managers = controller.reportingManagers;
    final selectedId = controller.selectedReportingManagerId.value;
    final selectedIsAvailable = managers.any(
      (manager) => manager.id == selectedId,
    );
    return SearchableDropdown<int>(
      value: selectedIsAvailable ? selectedId : 0,
      displayItem: (id) => id == 0
          ? 'None'
          : managers.firstWhere((manager) => manager.id == id).name,
      hint: const Text('None (Optional)'),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
        fillColor: Colors.white,
        filled: true,
      ),
      items: [
        const DropdownMenuItem<int>(value: 0, child: Text('None')),
        ...managers.map(
          (manager) => DropdownMenuItem<int>(
            value: manager.id,
            child: Text(
              manager.name,
              style: const TextStyle(fontSize: 14, color: Color(0xFF0F172A)),
            ),
          ),
        ),
      ],
      onChanged: (id) => controller.selectedReportingManagerId.value =
          id == null || id == 0 ? null : id,
    );
  }

  Widget _buildDesignationDropdown() {
    if (controller.isLoadingDesignations.value) {
      return Container(
        height: 48,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFCBD5E1)),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    if (controller.designationsError.value || controller.designations.isEmpty) {
      return Container(
        height: 48,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFEF4444)),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Center(
          child: Text(
            'Failed to load designations',
            style: TextStyle(fontSize: 14, color: Color(0xFFEF4444)),
          ),
        ),
      );
    }
    final designationInList = controller.designations.any(
      (designation) => designation.id == controller.selectedDesignationId.value,
    );
    return SearchableDropdown<int>(
      value: designationInList ? controller.selectedDesignationId.value : null,
      displayItem: (id) => controller.designations
          .firstWhere((designation) => designation.id == id)
          .name,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
        fillColor: Colors.white,
        filled: true,
      ),
      items: controller.designations
          .map(
            (designation) => DropdownMenuItem(
              value: designation.id,
              child: Text(
                designation.name,
                style: const TextStyle(fontSize: 14, color: Color(0xFF0F172A)),
              ),
            ),
          )
          .toList(),
      onChanged: (v) => controller.selectedDesignationId.value = v,
    );
  }
}
