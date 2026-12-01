import 'dart:io';

import 'package:argiot/src/app/widgets/searchable_dropdown.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/app_colors.dart';
import '../../../../service/utils/utils.dart';
import '../../../../widgets/custom_app_bar.dart';
import '../../../../widgets/inputfiled_lable_text.dart';
import '../../controller/vendor_form_controller.dart';

class VendorFormView extends GetView<VendorFormController> {
  const VendorFormView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: Obx(
        () => CustomAppBar(
          titleText: controller.isEditMode.value ? 'Edit Vendor' : 'Add Vendor',
          showBackButton: true,
        ),
      ),
    ),
    body: Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 300),
            child: Form(
              key: controller.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionCard(
                    icon: Icons.store_rounded,
                    iconColor: AppColors.primary,
                    title: 'Vendor Identity',
                    subtitle: 'Basic vendor details',
                    children: [
                      const InputfiledLableText(
                        'Vendor Name ',
                        isRequired: true,
                      ),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: controller.vendorNameController,
                        hint: 'e.g. Kumar',
                        validator: (value) =>
                            value!.isEmpty ? 'Required field' : null,
                      ),
                      const SizedBox(height: 8),
                      const InputfiledLableText('Business Name'),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: controller.businessNameController,
                        hint: 'e.g. Kumar Agencies',
                      ),
                      const SizedBox(height: 8),
                      const InputfiledLableText('Mobile Number'),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: controller.mobileController,
                        hint: 'e.g. 9876543210',
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(12),
                        ],
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return null;
                          }
                          if (value.length < 10) {
                            return 'Minimum 10 digits';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      const InputfiledLableText('Shop Name'),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: controller.shopNameController,
                        hint: 'e.g. Kumar Stores',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildSectionCard(
                    icon: Icons.location_on,
                    iconColor: AppColors.success,
                    title: 'Location',
                    subtitle: 'State, district & pincode',
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const InputfiledLableText('State'),
                                const SizedBox(height: 6),
                                Obx(
                                  () => SearchableDropdown(
                                    items: controller.stateList
                                        .map(
                                          (item) => DropdownMenuItem(
                                            value: item,
                                            child: Text(
                                              item.name,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFF262D4A),
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    value: controller.selectedState.value,
                                    displayItem: (v) => v.name,
                                    onChanged: controller.onStateChanged,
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
                                const InputfiledLableText('District'),
                                const SizedBox(height: 6),
                                Obx(
                                  () => SearchableDropdown(
                                    items: controller.districtList
                                        .map(
                                          (item) => DropdownMenuItem(
                                            value: item,
                                            child: Text(
                                              item.name,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFF262D4A),
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    value: controller.selectedDistrict.value,
                                    displayItem: (v) => v.name,
                                    onChanged: controller.onDistrictChanged,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const InputfiledLableText('Pincode', isRequired: true),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: controller.pincodeController,
                        hint: 'e.g. 6874512',
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                        validator: validatePincode,
                      ),
                      const SizedBox(height: 14),
                      const InputfiledLableText('Address'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: controller.addressController,
                        maxLines: 2,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF262D4A),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Full Address',
                          hintStyle: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFFBBBBBB),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF9FAFB),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color(0xFFE0E0E0),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color(0xFFE0E0E0),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          isDense: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildSectionCard(
                    icon: Icons.description_rounded,
                    iconColor: AppColors.info,
                    title: 'Documents & GST',
                    subtitle: 'GST and document details',
                    children: [
                      const InputfiledLableText('GST Number'),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: controller.gstController,
                        hint: 'e.g. 33AAAAA1234A1Z1',
                      ),
                      const SizedBox(height: 14),
                      const InputfiledLableText('Document Type'),
                      const SizedBox(height: 6),
                      Obx(
                        () => SearchableDropdown(
                          items: VendorFormController.documentTypes.keys
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(
                                    VendorFormController.documentTypes[item] ??
                                        item,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF262D4A),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          value: controller.selectedDocumentType.value,
                          displayItem: (v) =>
                              VendorFormController.documentTypes[v] ?? v,
                          onChanged: (v) {
                            if (v != null) {
                              controller.selectedDocumentType.value = v;
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 14),

                      const InputfiledLableText('Upload Document'),
                      const SizedBox(height: 6),
                      Obx(() {
                        final path = controller.pickedFilePath.value;
                        final existingUrl =
                            controller.existingDocumentUrl.value;
                        final canView =
                            path.isNotEmpty || existingUrl.isNotEmpty;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (path.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                margin: const EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.green.shade200,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      size: 16,
                                      color: Colors.green.shade600,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        path.split('/').last,
                                        style: const TextStyle(fontSize: 12),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (canView) ...[
                                      const SizedBox(width: 8),
                                      GestureDetector(
                                        onTap: _viewDocument,
                                        behavior: HitTestBehavior.opaque,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(
                                              0xFF00855D,
                                            ).withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                            border: Border.all(
                                              color: const Color(
                                                0xFF00855D,
                                              ).withValues(alpha: 0.3),
                                            ),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.visibility,
                                                size: 12,
                                                color: Color(0xFF00855D),
                                              ),
                                              SizedBox(width: 4),
                                              Text(
                                                'View',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0xFF00855D),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                    GestureDetector(
                                      onTap: () =>
                                          controller.pickedFilePath.value = '',
                                      child: Icon(
                                        Icons.close,
                                        size: 16,
                                        color: Colors.red.shade400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            SizedBox(
                              width: double.infinity,
                              height: 44,
                              child: OutlinedButton.icon(
                                onPressed: () =>
                                    _showImageSourceDialog(context),
                                icon: const Icon(Icons.upload_file, size: 18),
                                label: const Text(
                                  'Choose File',
                                  style: TextStyle(fontSize: 13),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primary,
                                  side: const BorderSide(
                                    color: Color(0xFFE0E0E0),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            if (controller.existingDocumentName.value.isEmpty)
                              const Text(
                                'Max size 10MB (PDF, PNG, JPG, DOC)',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF9CA3AF),
                                ),
                              )
                            else if (path.isEmpty)
                              Text(
                                'Current: ${controller.existingDocumentName.value}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF9CA3AF),
                                ),
                                overflow: TextOverflow.ellipsis,
                              )
                            else
                              const Text(
                                'Max size 10MB (PDF, PNG, JPG, DOC)',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF9CA3AF),
                                ),
                              ),
                          ],
                        );
                      }),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
    bottomNavigationBar: _buildActionButtons(),
  );

  void _showImageSourceDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.insert_drive_file),
              title: const Text('File'),
              onTap: () {
                Navigator.pop(context);
                _pickFile();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 80);
    if (picked != null) {
      if (!await _withinSizeLimit(picked.path)) return;
      controller.pickedFilePath.value = picked.path;
    }
  }

  Future<void> _pickFile() async {
    // Website parity: accept=".pdf,.png,.jpg,.jpeg,.doc,.docx"
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg', 'doc', 'docx'],
    );
    if (result != null &&
        result.files.isNotEmpty &&
        (result.files.first.path ?? '').isNotEmpty) {
      final path = result.files.first.path!;
      if (!await _withinSizeLimit(path)) return;
      controller.pickedFilePath.value = path;
    }
  }

  Future<bool> _withinSizeLimit(String path) async {
    try {
      final file = File(path);
      if (await file.exists() && await file.length() > 10 * 1024 * 1024) {
        Get.snackbar(
          'Error',
          'File must be 10MB or smaller',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          margin: const EdgeInsets.all(12),
        );
        return false;
      }
      return true;
    } catch (_) {
      return true;
    }
  }

  void _viewDocument() {
    final path = controller.pickedFilePath.value;
    if (path.isNotEmpty) {
      openDocument(path);
      return;
    }
    final raw = controller.existingDocumentUrl.value;
    if (raw.isEmpty) return;

    openDocument(raw);
  }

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

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    String? Function(String?)? validator,
    List<TextInputFormatter>? inputFormatters,
    TextInputType? keyboardType,
  }) => TextFormField(
    controller: controller,
    inputFormatters: inputFormatters,
    keyboardType: keyboardType,
    style: const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: Color(0xFF262D4A),
    ),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFBBBBBB)),
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFEF4444)),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      isDense: true,
    ),
    validator: validator,
  );

  Widget _buildActionButtons() => SafeArea(
    child: Row(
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
                onPressed: controller.isSubmitting.value
                    ? null
                    : () => controller.submitForm(),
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
                child: controller.isSubmitting.value
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            controller.isEditMode.value
                                ? 'Update Vendor'
                                : 'Save Vendor',
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
