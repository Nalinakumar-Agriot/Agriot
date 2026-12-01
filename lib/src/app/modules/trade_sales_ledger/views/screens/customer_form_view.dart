import 'dart:io';

import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:argiot/src/app/widgets/searchable_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/app_colors.dart';
import '../../../../service/utils/utils.dart';
import '../../../../widgets/inputfiled_lable_text.dart';
import '../../../registration/model/dropdown_item.dart';
import '../../controller/customer_form_controller.dart';

class CustomerFormView extends GetView<CustomerFormController> {
  const CustomerFormView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: CustomAppBar(
      title: Obx(
        () => Text(
          controller.isEditMode.value ? 'Edit Customer' : 'Add Customer',
        ),
      ),
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 300),
      child: Form(
        key: controller.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionCard(
              icon: Icons.person_rounded,
              iconColor: AppColors.primary,
              title: 'Customer Information',
              subtitle: 'Name, contact and GST details',
              children: [
                _buildTwoColumnRow(
                  left: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const InputfiledLableText(
                        'Customer Name',
                        isRequired: true,
                      ),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: controller.nameController,
                        hint: 'e.g. Kumar',
                        validator: (value) =>
                            value!.isEmpty ? 'Required field' : null,
                      ),
                    ],
                  ),
                  right: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const InputfiledLableText('Business Name'),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: controller.companyController,
                        hint: 'e.g. Kumar Agencies',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _buildTwoColumnRow(
                  left: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const InputfiledLableText(
                        'Mobile Number',
                        isRequired: true,
                      ),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: controller.contactController,
                        hint: 'e.g. 9876543210',
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(12),
                        ],
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Required field';
                          }
                          if (value.length < 10) {
                            return 'Minimum 10 digits';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                  right: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const InputfiledLableText('Email ID'),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: controller.emailController,
                        hint: 'e.g. kumar@example.com',
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const InputfiledLableText('GST Number'),
                    const SizedBox(height: 6),
                    _buildTextField(
                      controller: controller.gstController,
                      hint: 'e.g. 33AAAAA1234A1Z1',
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildSectionCard(
              icon: Icons.location_on_rounded,
              iconColor: AppColors.success,
              title: 'Location & Address',
              subtitle: 'State, district, pincode and address',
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
                            () => _buildDropdown<AppDropdownItem>(
                              items: controller.stateList,
                              selectedItem: controller.selectedState.value,
                              displayItem: (v) => v.name,
                              onChanged: controller.onStateChanged,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const InputfiledLableText('District'),
                          const SizedBox(height: 6),
                          Obx(
                            () => _buildDropdown<AppDropdownItem>(
                              items: controller.districtList,
                              selectedItem: controller.selectedDistrict.value,
                              displayItem: (v) => v.name,
                              onChanged: controller.onDistrictChanged,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const InputfiledLableText('Pincode', isRequired: true),
                    const SizedBox(height: 6),
                    _buildTextField(
                      controller: controller.pincodeController,
                      hint: 'e.g. 687451',
                      keyboardType: TextInputType.number,
                      validator:validatePincode,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const InputfiledLableText('Address'),
                    const SizedBox(height: 6),
                    _buildTextField(
                      controller: controller.addressController,
                      hint: 'Full Address / Street / Landmark',
                      minLines: 3,
                      maxLines: 4,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildSectionCard(
              icon: Icons.attach_file_rounded,
              iconColor: AppColors.warning,
              title: 'Document Upload',
              subtitle: 'Customer document type and file',
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const InputfiledLableText('Document Type'),
                    const SizedBox(height: 6),
                    Obx(() => _buildDocumentTypeDropdown()),
                  ],
                ),
                const SizedBox(height: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const InputfiledLableText('Upload Document'),
                    const SizedBox(height: 6),
                    _buildFilePicker(),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    ),

    bottomNavigationBar: _buildActionButtons(),
  );

  Widget _buildTwoColumnRow({required Widget left, required Widget right}) =>
      Row(
        children: [
          Expanded(child: left),
          const SizedBox(width: 10),
          Expanded(child: right),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    String? Function(String?)? validator,
    List<TextInputFormatter>? inputFormatters,
    TextInputType? keyboardType,
    int? minLines,
    int? maxLines,
  }) => TextFormField(
    controller: controller,
    inputFormatters: inputFormatters,
    maxLines: maxLines ?? (minLines ?? 1),
    minLines: minLines,
    keyboardType: keyboardType,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: Color(0xFF1F2937),
    ),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF9CA3AF)),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFF97316), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFEF4444)),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      isDense: true,
    ),
    validator: validator,
  );

  Widget _buildDropdown<T>({
    required List<T> items,
    required T? selectedItem,
    required String Function(T) displayItem,
    required ValueChanged<T?> onChanged,
  }) => _SearchableDropdown<T>(
    value: selectedItem,
    items: items
        .map(
          (item) => DropdownMenuItem<T>(
            value: item,
            child: Text(
              displayItem(item),
              style: const TextStyle(fontSize: 12, color: Color(0xFF1F2937)),
            ),
          ),
        )
        .toList(),
    onChanged: onChanged,
    displayItem: displayItem,
  );

  Widget _buildDocumentTypeDropdown() {
    // Website parity: customer.html document_type select (values + labels).
    final documentTypes = CustomerFormController.documentTypes;
    return SearchableDropdown<String>(
      value: controller.selectedDocumentType.value,
      displayItem: (value) =>
          documentTypes.firstWhere(
            (type) => type['value'] == value,
            orElse: () => {'label': value},
          )['label'] ??
          '',
      items: documentTypes
          .map(
            (type) => DropdownMenuItem(
              value: type['value'],
              child: Text(
                type['label'] ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: Color(0xFF1F2937)),
              ),
            ),
          )
          .toList(),
      onChanged: (value) {
        if (value != null) {
          controller.selectedDocumentType.value = value;
        }
      },
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
      ),
    );
  }

  Widget _buildFilePicker() => GestureDetector(
    onTap: _showUploadOptions,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFD1D5DB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Obx(() {
        final picked = controller.pickedFilePath.value;
        final existingName = controller.existingDocumentName.value;
        final existingUrl = controller.existingDocumentUrl.value;
        final canView = picked.isNotEmpty || existingUrl.isNotEmpty;

        String label;
        Color color;
        if (picked.isNotEmpty) {
          label = picked.split(RegExp(r'[/\\]')).last;
          color = const Color(0xFF1F2937);
        } else if (existingName.isNotEmpty) {
          label = existingName;
          color = const Color(0xFF6B7280);
        } else {
          label = 'Choose File';
          color = const Color(0xFF6B7280);
        }

        return Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: 12, color: color),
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
                    color: const Color(0xFF00855D).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: const Color(0xFF00855D).withValues(alpha: 0.3),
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
            const SizedBox(width: 8),
            const Icon(Icons.attach_file, size: 18, color: Color(0xFF6B7280)),
          ],
        );
      }),
    ),
  );

  void _showUploadOptions() {
    Get.bottomSheet<String>(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Upload Document',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.camera_alt, color: Color(0xFFF97316)),
            title: const Text('Camera'),
            onTap: () => Get.back(result: 'camera'),
          ),
          ListTile(
            leading: const Icon(Icons.photo, color: Color(0xFFF97316)),
            title: const Text('Gallery'),
            onTap: () => Get.back(result: 'gallery'),
          ),
          ListTile(
            leading: const Icon(Icons.attach_file, color: Color(0xFFF97316)),
            title: const Text('File (PDF / Image / Document)'),
            onTap: () => Get.back(result: 'file'),
          ),
          const SizedBox(height: 20),
        ],
      ),
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
      ),
    ).then((source) async {
      if (source == 'camera' || source == 'gallery') {
        await _pickFromCameraOrGallery(
          source == 'camera' ? ImageSource.camera : ImageSource.gallery,
        );
      } else if (source == 'file') {
        await _pickDocumentFile();
      }
    });
  }

  Future<void> _pickFromCameraOrGallery(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(source: source);
      if (picked == null) return;
      if (!await _withinSizeLimit(picked.path)) return;
      controller.pickedFilePath.value = picked.path;
    } catch (e) {
      _showPickError('Failed to pick image');
    }
  }

  Future<void> _pickDocumentFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        // Website parity: accept=".pdf,.png,.jpg,.jpeg,.doc,.docx"
        allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg', 'doc', 'docx'],
      );
      if (result != null && result.files.isNotEmpty) {
        final path = result.files.first.path ?? '';
        if (path.isEmpty) return;
        if (!await _withinSizeLimit(path)) return;
        controller.pickedFilePath.value = path;
      }
    } catch (e) {
      _showPickError('Failed to pick file');
    }
  }

  Future<bool> _withinSizeLimit(String path) async {
    try {
      final file = File(path);
      if (await file.exists() && await file.length() > 10 * 1024 * 1024) {
        _showPickError('File must be 10MB or smaller');
        return false;
      }
      return true;
    } catch (_) {
      return true;
    }
  }

  void _showPickError(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.redAccent,
      colorText: Colors.white,
      margin: const EdgeInsets.all(12),
    );
  }

  void _viewDocument() {
    final picked = controller.pickedFilePath.value;
    if (picked.isNotEmpty) {
      openDocument(picked);
      return;
    }
    final raw = controller.existingDocumentUrl.value;
    if (raw.isEmpty) return;

    openDocument(raw);
  }

  Widget _buildActionButtons() => SafeArea(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 44,
              child: OutlinedButton(
                onPressed: () => Get.back(),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFD1D5DB)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  foregroundColor: const Color(0xFF6B7280),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                child: const Text('Cancel'),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Obx(
              () => SizedBox(
                height: 44,
                child: ElevatedButton(
                  onPressed: controller.isSubmitting.value
                      ? null
                      : () => controller.submitForm(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF97316),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(
                      0xFFF97316,
                    ).withValues(alpha: 0.5),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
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
                                  ? 'Update Customer'
                                  : 'Save Customer',
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _SearchableDropdown<T> extends StatefulWidget {
  final List<DropdownMenuItem<T>> items;
  final T? value;
  final ValueChanged<T?> onChanged;
  final String Function(T) displayItem;

  const _SearchableDropdown({
    required this.items,
    required this.value,
    required this.onChanged,
    required this.displayItem,
  });

  @override
  State<_SearchableDropdown<T>> createState() => _SearchableDropdownState<T>();
}

class _SearchableDropdownState<T> extends State<_SearchableDropdown<T>> {
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DropdownButtonFormField2<T>(
    isExpanded: true,
    isDense: true,
    value: widget.value,
    items: widget.items,
    onChanged: widget.onChanged,
    decoration: InputDecoration(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFF97316), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 12),
      isDense: true,
    ),
    iconStyleData: const IconStyleData(
      icon: Icon(Icons.expand_more, color: Color(0xFF6B7280)),
    ),
    dropdownStyleData: const DropdownStyleData(maxHeight: 300),
    style: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: Color(0xFF1F2937),
    ),
    dropdownSearchData: DropdownSearchData<T>(
      searchController: searchController,
      searchInnerWidget: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: TextField(
          controller: searchController,
          decoration: InputDecoration(
            hintText: 'Search...',
            prefixIcon: const Icon(Icons.search, size: 20),
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 5,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
          ),
        ),
      ),
      searchInnerWidgetHeight: 50,
      searchMatchFn: (DropdownMenuItem<T> item, String searchValue) {
        if (item.value == null) return false;
        return widget
            .displayItem(item.value as T)
            .toLowerCase()
            .contains(searchValue.toLowerCase());
      },
    ),
  );
}
