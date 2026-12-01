import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../../core/quick_add_utils.dart';

import '../../../controller/module_management_controller.dart';
import '../../../service/utils/pop_messages.dart';
import '../model/dropdown_model.dart';
import '../model/staff_model.dart';
import '../repository/staff_repository.dart';

class AddEmployeeController extends GetxController {
  AddEmployeeController({required this.module});

  final ModuleManagementController module;
  final StaffRepository staffRepository = StaffRepository();
  final ImagePicker _imagePicker = ImagePicker();

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final dateOfBirthController = TextEditingController();
  final joiningDateController = TextEditingController();
  final salaryController = TextEditingController();
  final addressController = TextEditingController();
  final quickDesignationNameController = TextEditingController();
  final quickDesignationDescriptionController = TextEditingController();
  final quickDocumentTypeNameController = TextEditingController();
  final quickDocumentTypeDescriptionController = TextEditingController();
  final Rxn<DragDown> quickDesignationMatch = Rxn<DragDown>();
  final RxnString quickDocumentTypeMatch = RxnString();

  final Rxn<StaffModel> existing = Rxn<StaffModel>();
  final RxString selectedGender = ''.obs;
  final RxnString selectedDocumentType = RxnString();
  final RxString selectedSalaryFrequency = ''.obs;
  final RxnInt selectedDesignationId = RxnInt();
  final RxnInt selectedReportingManagerId = RxnInt();
  final RxString selectedStatus = 'Active'.obs;
  final Rxn<File> profileImage = Rxn<File>();
  final Rxn<File> documentFile = Rxn<File>();
  final RxBool isManagerRole = false.obs;
  final RxBool allModules = true.obs;
  final RxSet<String> selectedPermissions = <String>{}.obs;
  final RxList<DragDown> designations = <DragDown>[].obs;
  final RxList<String> documentTypes = <String>[].obs;
  final RxList<DragDown> reportingManagers = <DragDown>[].obs;
  final RxList<String> availablePermissions = <String>[].obs;
  final RxList<StaffModel> staffList = <StaffModel>[].obs;
  final RxBool isLoadingDesignations = true.obs;
  final RxBool designationsError = false.obs;
  final RxBool isLoadingFormOptions = true.obs;
  final RxBool isActingAsManager = false.obs;
  final RxBool managerLimitReached = false.obs;
  final RxBool isSaving = false.obs;
  int? activeManagerId;

  static const genders = ['Male', 'Female', 'Other'];
  static const statuses = ['Active', 'Suspended locked'];
  static const salaryFrequencies = ['Daily', 'Monthly', 'Weekly'];
  @override
  void onInit() {
    existing.value = Get.arguments as StaffModel?;
    _populateForm(existing.value);
    fetchDesignations();
    fetchStaffFormOptions();
    fetchAvailableEmployee(isedit: existing.value != null);
    fetchStaff();
    super.onInit();
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    dateOfBirthController.dispose();
    joiningDateController.dispose();
    salaryController.dispose();
    addressController.dispose();
    quickDesignationNameController.dispose();
    quickDesignationDescriptionController.dispose();
    quickDocumentTypeNameController.dispose();
    quickDocumentTypeDescriptionController.dispose();
    super.onClose();
  }

  void _populateForm(StaffModel? staff) {
    isManagerRole.value = staff?.isRoleManager ?? false;
    selectedGender.value = staff?.gender ?? '';
    selectedSalaryFrequency.value = staff?.salaryFrequency ?? '';
    selectedReportingManagerId.value = staff?.reportingManager;
    if (staff == null) {
      joiningDateController.text = DateFormat(
        'yyyy-MM-dd',
      ).format(DateTime.now());
      return;
    }

    nameController.text = staff.name;
    phoneController.text = staff.mobileNumber;
    dateOfBirthController.text = staff.dateOfBirth ?? '';
    joiningDateController.text = staff.joiningDate ?? '';
    salaryController.text = staff.salary ?? '';
    addressController.text = staff.address ?? '';
    selectedDocumentType.value = staff.documentType;
    selectedDesignationId.value = staff.designation;
    selectedStatus.value = staff.status == '0' ? 'Active' : 'Suspended locked';
    if (staff.permissions.contains('ALL')) {
      allModules.value = true;
    } else if (staff.permissions.isNotEmpty) {
      allModules.value = false;
      selectedPermissions.addAll(staff.permissions.map((item) => '$item'));
    }
  }

  Future<void> fetchAvailableEmployee({required bool isedit}) async {
    await module.fetchAvailableLimits();
    if (!isedit && isManagerRole.value) {
      await module.showLimitWarning(
        resource: 'employee',
        title: 'Manager limit reached',
        message:
            'Please update your subscription, as you have reached your manager access limit.',
      );
    }
  }

  Future<void> fetchDesignations() async {
    isLoadingDesignations.value = true;
    designationsError.value = false;
    try {
      final response = await staffRepository.httpService.get(
        '/dropdowns/designations/',
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to load designations (${response.statusCode})');
      }
      final decoded = json.decode(response.body);
      if (decoded is! List) {
        throw const FormatException('Invalid designation response');
      }
      designations.assignAll(
        decoded.map((item) => DragDown.fromJson(item as Map<String, dynamic>)),
      );
    } catch (error) {
      designationsError.value = true;
      showError('Failed to load designations: $error');
    } finally {
      isLoadingDesignations.value = false;
    }
  }

  Future<void> fetchStaffFormOptions() async {
    isLoadingFormOptions.value = true;
    try {
      final response = await staffRepository.httpService.get(
        '/dropdowns/staff-form-options/',
      );
      if (response.statusCode != 200) {
        throw Exception(
          'Failed to load staff form options (${response.statusCode})',
        );
      }
      final data = json.decode(response.body);
      if (data is! Map<String, dynamic>) {
        throw const FormatException('Invalid staff form options response');
      }
      documentTypes.assignAll(
        (data['document_types'] as List<dynamic>? ?? []).map(
          (item) => (item as Map<String, dynamic>)['name'] as String,
        ),
      );
      reportingManagers.assignAll(
        (data['reporting_managers'] as List<dynamic>? ?? []).map(
          (item) => DragDown.fromJson(item as Map<String, dynamic>),
        ),
      );
      availablePermissions.assignAll(
        (data['permissions'] as List<dynamic>? ?? []).cast<String>(),
      );
      isActingAsManager.value = data['is_acting_as_manager'] == true;
      activeManagerId = data['active_manager_id'] as int?;
      managerLimitReached.value = data['manager_limit_reached'] == true;
      if (existing.value == null && activeManagerId != null) {
        selectedReportingManagerId.value = activeManagerId;
      }
      if (selectedReportingManagerId.value != null &&
          !reportingManagers.any(
            (manager) => manager.id == selectedReportingManagerId.value,
          )) {
        selectedReportingManagerId.value = null;
      }
      if (isActingAsManager.value) isManagerRole.value = false;
    } catch (error) {
      showError('Failed to load staff form options: $error');
    } finally {
      isLoadingFormOptions.value = false;
    }
  }

  Future<void> fetchStaff() async {
    try {
      final response = await staffRepository.getStaff(pageSize: 20);
      staffList.assignAll(response.results);
    } catch (error) {
      showError('Failed to check existing employees: $error');
    }
  }

  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Name is required';
    return null;
  }

  String? validateMobile(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Mobile number is required';
    }
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(mobileDigits(value))) {
      return 'Enter a valid 10-digit mobile number';
    }
    return null;
  }

  String? validateSalary(String? value) {
    if (value == null || value.trim().isEmpty) return 'Salary is required';
    final salary = double.tryParse(value.trim());
    if (salary == null) return 'Enter a valid salary';
    if (salary <= 0) return 'Salary must be greater than 0';
    return null;
  }

  String mobileDigits(String raw) {
    var digits = raw.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.length == 12 && digits.startsWith('91')) {
      digits = digits.substring(2);
    } else if (digits.length == 11 && digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    return digits;
  }

  String fileNameFromPath(String? pathOrUrl) {
    if (pathOrUrl == null || pathOrUrl.isEmpty) return '';
    final withoutQuery = pathOrUrl.split('?').first;
    final segments = withoutQuery.split(RegExp(r'[/\\]'));
    final last = segments.isNotEmpty ? segments.last : '';
    return last.isEmpty ? pathOrUrl : last;
  }

  String? resolveMediaUrl(String? pathOrUrl) {
    if (pathOrUrl == null || pathOrUrl.isEmpty) return null;
    if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) {
      return pathOrUrl;
    }
    final base = staffRepository.httpService.baseUrlIWithodAPi;
    return pathOrUrl.startsWith('/') ? '$base$pathOrUrl' : '$base/$pathOrUrl';
  }

  Future<void> selectDate({required bool joiningDate}) async {
    final textController = joiningDate
        ? joiningDateController
        : dateOfBirthController;
    final today = DateTime.now();
    final initial = DateTime.tryParse(textController.text) ?? today;
    final context = Get.context;
    if (context == null) {
      showError('Unable to open date picker.');
      return;
    }
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: joiningDate ? DateTime(2000) : DateTime(1950),
      lastDate: joiningDate ? today.add(const Duration(days: 365)) : today,
    );
    if (picked != null) {
      textController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<String?> _chooseFileSource({
    required String title,
    required String subtitle,
  }) => Get.bottomSheet<String>(
    Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: Colors.blueGrey)),
            for (final option in const [
              ('camera', Icons.camera_alt_outlined, 'Camera'),
              ('gallery', Icons.photo_library_outlined, 'Gallery'),
              ('photo', Icons.photo_outlined, 'Browse files'),
            ])
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(option.$2),
                title: Text(option.$3),
                onTap: () => Get.back(result: option.$1),
              ),
          ],
        ),
      ),
    ),
  );

  Future<void> pickProfileImage() async {
    final source = await _chooseFileSource(
      title: 'Profile Photo',
      subtitle: 'Choose how you want to add a photo',
    );
    if (source == null) return;
    try {
      if (source == 'photo') {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.image,
        );
        final path = result?.files.firstOrNull?.path;
        if (path != null && path.isNotEmpty) profileImage.value = File(path);
        return;
      }
      final image = await _imagePicker.pickImage(
        source: source == 'camera' ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 80,
      );
      if (image != null) profileImage.value = File(image.path);
    } catch (error) {
      showError('Failed to pick photo: $error');
    }
  }

  Future<void> pickDocumentFile() async {
    final source = await _chooseFileSource(
      title: 'Document File',
      subtitle:
          'Camera & Gallery capture an image, Browse files selects a document',
    );
    if (source == null) return;
    try {
      if (source == 'photo') {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: [
            'pdf',
            'png',
            'jpg',
            'jpeg',
            'webp',
            'doc',
            'docx',
            'xls',
            'xlsx',
          ],
        );
        final path = result?.files.firstOrNull?.path;
        if (path == null || path.isEmpty) {
          showError('Could not read the selected file');
          return;
        }
        documentFile.value = File(path);
        return;
      }
      final image = await _imagePicker.pickImage(
        source: source == 'camera' ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 80,
      );
      if (image != null) documentFile.value = File(image.path);
    } catch (error) {
      showError('Failed to pick file: $error');
    }
  }

  Future<void> showQuickAddDesignation() async {
    quickDesignationNameController.clear();
    quickDesignationDescriptionController.clear();
    quickDesignationMatch.value = null;
    await Get.bottomSheet<void>(
      Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Add Designation',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: quickDesignationNameController,
              onChanged: (value) {
                final matchName = findQuickAddName(
                  designations.map((item) => item.name),
                  value,
                );
                quickDesignationMatch.value = designations.firstWhereOrNull(
                  (item) => item.name == matchName,
                );
              },
              decoration: const InputDecoration(
                labelText: 'Designation Name *',
              ),
            ),
            Obx(() {
              final match = quickDesignationMatch.value;
              if (match == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Already available: "${match.name}" — it will be selected',
                  style: const TextStyle(
                    color: Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),
            TextField(
              controller: quickDesignationDescriptionController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: Get.back,
                    child: const Text('Cancel'),
                  ),
                ),
                Expanded(
                  child: Obx(
                    () => FilledButton(
                      onPressed: isSaving.value ? null : addDesignation,
                      child: isSaving.value
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              quickDesignationMatch.value == null
                                  ? 'Add Designation'
                                  : 'Select Existing',
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Future<void> addDesignation() async {
    final name = quickDesignationNameController.text.trim().replaceAll(
      RegExp(r'\s+'),
      ' ',
    );
    if (name.isEmpty) {
      showError('Please enter a designation name.');
      return;
    }
    final existing = designations.firstWhereOrNull(
      (item) => normalizeQuickAddName(item.name) == normalizeQuickAddName(name),
    );
    if (existing != null) {
      selectedDesignationId.value = existing.id;
      Get.back();
      showSuccess(
        'Designation "${existing.name}" already available. Selected it.',
      );
      return;
    }
    isSaving.value = true;
    try {
      final response = await staffRepository.httpService
          .post('/dropdowns/quick-add-designation/', {
            'name': name,
            'description': quickDesignationDescriptionController.text.trim(),
          });
      if (response.statusCode != 200) {
        throw Exception('Failed to add designation (${response.statusCode})');
      }
      final data = json.decode(response.body) as Map<String, dynamic>;
      if (data['success'] != true) {
        throw Exception(data['error'] ?? 'Failed to add designation');
      }
      final savedName = data['name'] as String;
      final option =
          designations.firstWhereOrNull(
            (item) =>
                normalizeQuickAddName(item.name) ==
                normalizeQuickAddName(savedName),
          ) ??
          DragDown(id: data['id'] as int, name: savedName);
      if (!designations.any((item) => item.id == option.id)) {
        designations.add(option);
      }
      selectedDesignationId.value = option.id;
      Get.back();
      showSuccess('Designation added successfully.');
    } catch (error) {
      showError(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> showQuickAddDocumentType() async {
    quickDocumentTypeNameController.clear();
    quickDocumentTypeDescriptionController.clear();
    quickDocumentTypeMatch.value = null;
    await Get.bottomSheet<void>(
      Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Add Document Type',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: quickDocumentTypeNameController,
              onChanged: (value) {
                quickDocumentTypeMatch.value = findQuickAddName(
                  documentTypes,
                  value,
                );
              },
              decoration: const InputDecoration(labelText: 'Name *'),
            ),
            Obx(() {
              final match = quickDocumentTypeMatch.value;
              if (match == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Already available: "$match" — it will be selected',
                  style: const TextStyle(
                    color: Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),
            TextField(
              controller: quickDocumentTypeDescriptionController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: Get.back,
                    child: const Text('Cancel'),
                  ),
                ),
                Expanded(
                  child: Obx(
                    () => FilledButton(
                      onPressed: isSaving.value ? null : addDocumentType,
                      child: isSaving.value
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              quickDocumentTypeMatch.value == null
                                  ? 'Add Document Type'
                                  : 'Select Existing',
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Future<void> addDocumentType() async {
    final name = quickDocumentTypeNameController.text.trim().replaceAll(
      RegExp(r'\s+'),
      ' ',
    );
    if (name.isEmpty) {
      showError('Please enter a document type name.');
      return;
    }
    final existing = findQuickAddName(documentTypes, name);
    if (existing != null) {
      selectedDocumentType.value = existing;
      Get.back();
      showSuccess('Document type "$existing" already available. Selected it.');
      return;
    }
    isSaving.value = true;
    try {
      final response = await staffRepository.httpService
          .post('/dropdowns/quick-add-staff-document-type/', {
            'name': name,
            'description': quickDocumentTypeDescriptionController.text.trim(),
          });
      if (response.statusCode != 200) {
        throw Exception('Failed to add document type (${response.statusCode})');
      }
      final data = json.decode(response.body) as Map<String, dynamic>;
      if (data['success'] != true) {
        throw Exception(data['error'] ?? 'Failed to add document type');
      }
      final documentType = data['name'] as String;
      if (findQuickAddName(documentTypes, documentType) == null) {
        documentTypes.add(documentType);
      }
      selectedDocumentType.value = documentType;
      Get.back();
      showSuccess('Document type added successfully.');
    } catch (error) {
      showError(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      isSaving.value = false;
    }
  }

  void setManagerRole(bool value) {
    final existingActiveManager =
        existing.value?.isRoleManager == true &&
        existing.value?.isActive == true;
    if (value && isActingAsManager.value) {
      showError('Manager access can only be assigned by the farm owner.');
      return;
    }
    if (value && managerLimitReached.value && !existingActiveManager) {
      showError(
        'Manager limit reached. Upgrade your subscription to add a manager.',
      );
      return;
    }
    isManagerRole.value = value;
    if (value) selectedReportingManagerId.value = null;
  }

  void setAllModules(bool value) {
    allModules.value = value;
    if (value) selectedPermissions.clear();
  }

  void togglePermission(String permission) {
    if (!selectedPermissions.add(permission)) {
      selectedPermissions.remove(permission);
    }
  }

  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    final existingStaff = existing.value;
    if (isManagerRole.value && isActingAsManager.value) {
      showError('Manager access can only be assigned by the farm owner.');
      return;
    }
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final salary = salaryController.text.trim();
    if (joiningDateController.text.trim().isEmpty) {
      showError('Please select a joining date.');
      return;
    }

    final phoneDigits = mobileDigits(phone);
    StaffModel? duplicate;
    try {
      final response = await staffRepository.getStaff(
        search: phoneDigits,
        pageSize: 20,
      );
      duplicate = response.results.firstWhereOrNull(
        (staff) =>
            mobileDigits(staff.mobileNumber) == phoneDigits &&
            staff.id != (existingStaff?.id ?? -1),
      );
    } catch (_) {
      duplicate = staffList.firstWhereOrNull(
        (staff) =>
            mobileDigits(staff.mobileNumber) == phoneDigits &&
            staff.id != (existingStaff?.id ?? -1),
      );
    }
    if (duplicate != null) {
      showError(
        'This mobile number is already registered to ${duplicate.name}.',
      );
      return;
    }

    final staff = StaffModel(
      id: existingStaff?.id ?? 0,
      name: name,
      mobileNumber: phone,
      dateOfBirth: dateOfBirthController.text.isNotEmpty
          ? dateOfBirthController.text
          : null,
      joiningDate: joiningDateController.text.isNotEmpty
          ? joiningDateController.text
          : null,
      gender: selectedGender.value.isEmpty ? null : selectedGender.value,
      documentType: selectedDocumentType.value,
      reportingManager: isManagerRole.value
          ? null
          : selectedReportingManagerId.value,
      clearReportingManager:
          !isManagerRole.value &&
          existingStaff?.reportingManager != null &&
          selectedReportingManagerId.value == null,
      isRoleManager: isManagerRole.value,
      role: isManagerRole.value ? 'Manager' : 'Employee',
      status: selectedStatus.value == 'Active' ? '0' : '1',
      baseDailyRate: existingStaff?.baseDailyRate ?? '500',
      salaryFrequency: selectedSalaryFrequency.value.isEmpty
          ? null
          : selectedSalaryFrequency.value,
      salary: salary,
      designation: selectedDesignationId.value,
      address: addressController.text.isNotEmpty
          ? addressController.text
          : null,
      permissions: isManagerRole.value
          ? (allModules.value ? ['ALL'] : selectedPermissions.toList())
          : [],
      createdAt: '',
    );

    isSaving.value = true;
    try {
      if (existingStaff == null) {
        await staffRepository.createStaff(
          staff,
          documentFilePath: documentFile.value?.path,
          profileImagePath: profileImage.value?.path,
        );
      } else {
        await staffRepository.updateStaff(
          existingStaff.id,
          staff,
          documentFilePath: documentFile.value?.path,
          profileImagePath: profileImage.value?.path,
        );
      }
      Get.back();
      showSuccess(
        '$name ${existingStaff == null ? 'added' : 'updated'} successfully.',
      );
    } catch (error) {
      showError(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      isSaving.value = false;
    }
  }
}
