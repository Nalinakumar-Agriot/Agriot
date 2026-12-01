import 'dart:io';

import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:argiot/src/app/modules/profile/controller/profile_edit_controller.dart';
import 'package:argiot/src/app/modules/registration/model/dropdown_item.dart';
import 'package:argiot/src/app/widgets/input_card_style.dart';
import 'package:argiot/src/app/widgets/searchable_dropdown.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../../core/app_colors.dart';
import '../../../../widgets/inputfiled_lable_text.dart';
import '../../../../widgets/page_loading.dart';

class ProfileEditView extends GetView<ProfileEditController> {
  const ProfileEditView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: const CustomAppBar(titleText: 'Edit Profile', showBackButton: true),
    body: SafeArea(
      child: Obx(() {
        if (controller.isLoading.value) {
          return const PageLoading();
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
          child: Form(
            key: controller.formKey,
            child: Column(
              children: [
                _buildImagePicker(),
                const SizedBox(height: 8),
                _buildPersonalInfoSection(),
                const SizedBox(height: 8),
                _buildIdentitySection(),
                const SizedBox(height: 8),
                _buildLocationSection(),
                const SizedBox(height: 100),
              ],
            ),
          ),
        );
      }),
    ),
    bottomNavigationBar: _buildSubmitButton(),
  );

  Widget _buildImagePicker() => Center(
    child: InkWell(
      onTap: controller.pickImage,
      child: Stack(
        children: [
          Obx(() {
            if (controller.imagePath.isNotEmpty) {
              return CircleAvatar(
                radius: 35,
                backgroundImage: controller.imagePath.startsWith('http')
                    ? CachedNetworkImageProvider(controller.imagePath.value)
                    : FileImage(File(controller.imagePath.value))
                          as ImageProvider,
              );
            }
            return const CircleAvatar(
              radius: 35,
              child: Icon(Icons.person, size: 40),
            );
          }),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Get.theme.primaryColor,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.camera_alt,
                size: 15,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildPersonalInfoSection() => _buildSectionCard(
    icon: Icons.person,
    iconColor: const Color(0xFFEA580C),
    title: 'Personal Information',
    subtitle: 'Farmer type, contact and company details',
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const InputfiledLableText('FARMER TYPE ', isRequired: true),
          const SizedBox(height: 6),
          Obx(
            () => RadioGroup<String>(
              groupValue: controller.farmerType.value,
              onChanged: (value) =>
                  controller.farmerType.value = value ?? 'individual',
              child: Row(
                children: [
                  Radio<String>(
                    value: 'individual',
                    activeColor: Get.theme.primaryColor,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                  const Icon(Icons.person, size: 16, color: Color(0xFFEA580C)),
                  const SizedBox(width: 4),
                  const Text(
                    'Individual',
                    style: TextStyle(fontSize: 13, color: Color(0xFF1A1A2E)),
                  ),
                  const SizedBox(width: 16),
                  Radio<String>(
                    value: 'company',
                    activeColor: Get.theme.primaryColor,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                  const Icon(
                    Icons.business,
                    size: 16,
                    color: Color(0xFF7B8D99),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Company',
                    style: TextStyle(fontSize: 13, color: Color(0xFF1A1A2E)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Obx(
            () => controller.farmerType.value == 'company'
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE8ECF2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'COMPANY INFORMATION',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A2E),
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Enter your registered company and MSME details.',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF7B8D99),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildTextField(
                          controller: controller.companyNameController,
                          label: 'COMPANY NAME ',
                          isRequired: true,
                          validator: (value) =>
                              value?.isEmpty ?? true ? 'Required field' : null,
                        ),
                        const SizedBox(height: 8),
                        _buildTextField(
                          controller: controller.companyMobileController,
                          label: 'COMPANY MOBILE NO ',
                          isRequired: true,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(10),
                          ],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Required field';
                            }
                            if (value.length != 10) {
                              return 'Enter valid 10-digit number';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 14),

          _buildTextField(
            controller: controller.nameController,
            label: 'FULL NAME ',
            isRequired: true,
            validator: (value) =>
                value?.isEmpty ?? true ? 'Required field' : null,
          ),
          const SizedBox(height: 8),
          _buildTextField(
            controller: controller.fatherNameController,
            label: "FATHER'S / HUSBAND'S NAME",
            isRequired: true,
            validator: (value) =>
                value?.isEmpty ?? true ? 'Required field' : null,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: controller.dobController,
                  label: 'DATE OF BIRTH',
                  readOnly: true,
                  onTap: () => controller.pickDate(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDropdownField(
                  label: 'GENDER ',
                  isRequired: true,
                  value: controller.gender.value,
                  items: const ['Male', 'Female', 'Other'],
                  onChanged: (value) => controller.gender.value = value ?? '',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: controller.phoneController,
            label: 'MOBILE NO (AADHAAR LINKED) ',
            isRequired: true,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            validator: (value) {
              if (value == null || value.isEmpty) return 'Required field';
              if (value.length != 10) {
                return 'Enter valid 10-digit number';
              }
              return null;
            },
          ),
          const SizedBox(height: 8),
          _buildTextField(
            controller: controller.educationController,
            label: 'EDUCATIONAL QUALIFICATION',
          ),
          const SizedBox(height: 8),
          _buildTextField(
            controller: controller.emailController,
            label: 'EMAIL',
            keyboardType: TextInputType.emailAddress,
          ),
        ],
      ),
    ],
  );

  Widget _buildIdentitySection() => _buildSectionCard(
    icon: Icons.credit_card,
    iconColor: const Color(0xFF3B82F6),
    title: 'Indian Government Identity Numbers',
    subtitle: 'Aadhaar, PAN, PM-KISAN and MSME records',
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTextField(
            controller: controller.aadhaarController,
            label: 'AADHAAR NO (12 DIGIT) ',
            isRequired: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(12),
            ],
            validator: (value) {
              if (value == null || value.isEmpty) return 'Required field';
              if (value.length != 12) return 'Enter valid 12-digit Aadhaar';
              return null;
            },
          ),
          const SizedBox(height: 8),
          _buildTextField(
            controller: controller.panController,
            label: 'PAN CARD NO',
            inputFormatters: [LengthLimitingTextInputFormatter(10)],
          ),
          const SizedBox(height: 8),
          _buildTextField(
            controller: controller.pmKisanController,
            label: 'PM-KISAN REG. ID',
          ),
          const SizedBox(height: 8),
          _buildTextField(
            controller: controller.msmeController,
            label: 'MSME / UDYAM REGISTRATION NO',
          ),
          const SizedBox(height: 8),
          _buildFileUploadField(
            label: 'MSME CERTIFICATE',
            onTap: () => controller.pickMsmeCertificate(),
            fileName: controller.msmeCertificateName,
            onView:
                controller.msmeCertificateUrl.value.isEmpty &&
                    controller.msmeCertificateBase64.value.isEmpty
                ? null
                : controller.viewMsmeCertificate,
          ),
          const SizedBox(height: 8),
          const Text(
            'PDF, JPG or PNG — maximum 10MB.',
            style: TextStyle(fontSize: 11, color: Color(0xFF7B8D99)),
          ),
        ],
      ),
    ],
  );

  Widget _buildLocationSection() => _buildSectionCard(
    icon: Icons.location_on,
    iconColor: const Color(0xFF00855D),
    title: 'Location & Gram Panchayat Address',
    subtitle: 'State, district, taluk and village address',
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildAppDropdownField(
                  label: 'STATE ',
                  isRequired: true,
                  selectedItem: controller.selectedState.value,
                  items: controller.statesList,
                  onChanged: (item) => controller.onStateChanged(item),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildAppDropdownField(
                  label: 'DISTRICT ',
                  isRequired: true,
                  selectedItem: controller.selectedDistrict.value,
                  items: controller.districtsList,
                  onChanged: (item) => controller.onDistrictChanged(item),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: controller.talukController,
                  label: 'TALUKA',
                  isRequired: true,
                  validator: (value) =>
                      value?.isEmpty ?? true ? 'Required field' : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTextField(
                  controller: controller.villageController,
                  label: 'VILLAGE',
                  isRequired: true,
                  validator: (value) =>
                      value?.isEmpty ?? true ? 'Required field' : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: controller.pincodeController,
            label: 'PINCODE (6 DIGIT) ',
            isRequired: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            validator: (value) {
              if (value == null || value.isEmpty) return 'Required field';
              if (value.length != 6) return 'Enter valid 6-digit pincode';
              return null;
            },
          ),
        ],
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    bool readOnly = false,
    VoidCallback? onTap,
    bool isRequired = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      InputfiledLableText(label, isRequired: isRequired),
      const SizedBox(height: 4),
      InputCardStyle(
        child: TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          readOnly: readOnly,
          onTap: onTap,
          decoration: InputDecoration(
            border: InputBorder.none,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 10,
            ),
            suffixIcon: readOnly
                ? const Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: Color(0xFF7B8D99),
                  )
                : null,
          ),
          style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A2E)),
          validator: validator,
        ),
      ),
    ],
  );

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    bool isRequired = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      InputfiledLableText(label, isRequired: isRequired),
      const SizedBox(height: 4),
      InputCardStyle(
        child: SearchableDropdown<String>(
          value: value.isEmpty ? null : value,
          displayItem: (item) => item,
          decoration: const InputDecoration(
            border: InputBorder.none,
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          ),
          items: items
              .map(
                (item) => DropdownMenuItem(
                  value: item,
                  child: Text(item, style: const TextStyle(fontSize: 13)),
                ),
              )
              .toList(),
          onChanged: onChanged,
          validator: (value) =>
              value == null || value.isEmpty ? 'Required' : null,
        ),
      ),
    ],
  );

  Widget _buildAppDropdownField({
    required String label,
    required AppDropdownItem? selectedItem,
    required List<AppDropdownItem> items,
    required ValueChanged<AppDropdownItem?> onChanged,
    bool isRequired = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      InputfiledLableText(label, isRequired: isRequired),
      const SizedBox(height: 4),
      InputCardStyle(
        child: SearchableDropdown<AppDropdownItem>(
          value: selectedItem,
          displayItem: (item) => item.name,
          decoration: const InputDecoration(
            border: InputBorder.none,
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          ),
          items: items
              .map(
                (item) => DropdownMenuItem(
                  value: item,
                  child: Text(item.name, style: const TextStyle(fontSize: 13)),
                ),
              )
              .toList(),
          onChanged: onChanged,
          validator: (value) => value == null ? 'Required' : null,
        ),
      ),
    ],
  );

  Widget _buildFileUploadField({
    required String label,
    required VoidCallback onTap,
    required RxString fileName,
    VoidCallback? onView,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      InputfiledLableText(label),
      const SizedBox(height: 4),
      InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE8ECF2)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Obx(
                  () => Text(
                    fileName.value.isEmpty ? 'Choose file' : fileName.value,
                    style: TextStyle(
                      fontSize: 12,
                      color: fileName.value.isEmpty
                          ? const Color(0xFF7B8D99)
                          : const Color(0xFF1A1A2E),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              if (onView != null) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onView,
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
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE8ECF2)),
                ),
                child: const Text(
                  'Choose file',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF5A6B7C),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _buildSubmitButton() => SafeArea(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Obx(
        () => SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: controller.isSubmitting.value
                ? null
                : controller.submitForm,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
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
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.edit, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Edit Details',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    ),
  );
}
