import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/quick_add_utils.dart';
import '../../forming/repository/forming_repository.dart';
import '../../registration/model/dropdown_item.dart';
import '../model/labour_model.dart';
import 'labour_controller.dart';

class WorkerFormController extends GetxController {
  final FormingRepository _repository = FormingRepository();

  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final wageRateController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final notesController = TextEditingController();

  final RxString designation = ''.obs;
  final RxString skill = ''.obs;
  final RxString wageUnit = 'Day'.obs;
  final RxString status = 'Available'.obs;
  final RxString stateName = ''.obs;
  final RxString cityName = ''.obs;

  final RxBool isEditMode = false.obs;
  final RxBool isSaving = false.obs;
  final RxBool submitted = false.obs;

  // Form dropdowns (website parity: Add/Edit Worker modal)
  final RxList<Map<String, dynamic>> designations =
      <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> skills = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> wageUnits = <Map<String, dynamic>>[].obs;
  final RxList<AppDropdownItem> states = <AppDropdownItem>[].obs;
  final RxList<AppDropdownItem> cities = <AppDropdownItem>[].obs;

  Labour? worker;

  static const statusOptions = ['Available', 'Booked', 'On Leave'];

  static const designationFallbacks = [
    'Manager / Supervisor',
    'Contract Staff Group',
    'Individual Employee',
    'Field Specialist',
  ];

  static const skillFallbacks = [
    'Farm Operations Director',
    'IoT Maintenance Specialist',
    'Manual Planting & Weeding Staff',
    'Drone Operations Supervisor',
    'Fruit & Vegetable Pickers',
    'Drip Irrigation Installer',
    'Heavy Machinery & Tractor Operator',
  ];

  @override
  void onInit() {
    super.onInit();
    worker = Get.arguments is Labour ? Get.arguments as Labour : null;
    isEditMode(worker != null);
    _prefill();
    fetchFormOptions();
  }

  @override
  void onClose() {
    nameController.dispose();
    wageRateController.dispose();
    phoneController.dispose();
    addressController.dispose();
    notesController.dispose();
    super.onClose();
  }

  bool get isEdit => worker != null;

  void _prefill() {
    final w = worker;
    nameController.text = w?.name ?? '';
    wageRateController.text = (w != null && w.wageRate.isNotEmpty)
        ? w.wageRate
        : '120';
    phoneController.text = w?.contactPhone ?? '';
    addressController.text = w?.address ?? '';
    notesController.text = w?.notes ?? '';
    designation.value = w?.designation ?? '';
    skill.value = w?.specialtySkill ?? '';
    wageUnit.value = (w != null && w.wageUnit.isNotEmpty) ? w.wageUnit : 'Day';
    status.value = (w != null && w.status.isNotEmpty) ? w.status : 'Available';
    stateName.value = w?.state ?? '';
    cityName.value = w?.city ?? '';
  }

  List<String> get designationOptions {
    final names = designations.map((d) => d['name'].toString()).toList();
    if (names.isEmpty) return List.of(designationFallbacks);
    final current = designation.value;
    if (current.isNotEmpty && !names.contains(current))
      names.insert(0, current);
    return names;
  }

  List<String> get skillOptions {
    final names = skills.map((s) => s['name'].toString()).toList();
    if (names.isEmpty) return List.of(skillFallbacks);
    final current = skill.value;
    if (current.isNotEmpty && !names.contains(current))
      names.insert(0, current);
    return names;
  }

  List<String> get wageUnitOptions {
    final units = wageUnits.map((u) => u['name'].toString()).toList();
    final all = {'Day', ...units}.toList();
    final current = wageUnit.value;
    if (current.isNotEmpty && !all.contains(current)) all.add(current);
    return all;
  }

  Future<void> fetchFormOptions() async {
    try {
      final results = await Future.wait([
        _repository.getDesignations(),
        _repository.getWorkTypes(),
        _repository.getExpenseDropdown(),
        _repository.getStates(),
      ]);
      designations.assignAll((results[0] as List).cast<Map<String, dynamic>>());
      skills.assignAll((results[1] as List).cast<Map<String, dynamic>>());
      final expenseDropdown = results[2] as Map<String, dynamic>;
      wageUnits.assignAll(
        ((expenseDropdown['expense_units'] as List?) ?? [])
            .cast<Map<String, dynamic>>(),
      );
      states.assignAll(results[3] as List<AppDropdownItem>);
      final workerState = worker?.state ?? '';
      if (workerState.isNotEmpty) {
        final match = states.where((s) => s.name == workerState).toList();
        if (match.isNotEmpty) loadCities(match.first.id.toString());
      }
    } catch (_) {
      // Dropdowns are enhancement-only; form still works with fallbacks.
    }
  }

  Future<void> loadCities(String stateIdOrName) async {
    cities.clear();
    try {
      final stateId = int.tryParse(stateIdOrName);
      if (stateId == null) return;
      final result = await _repository.getDistricts(stateId);
      cities.assignAll(result);
    } catch (_) {
      // Cities optional; keep empty.
    }
  }

  Future<String> quickAddDesignation(String name) async {
    final existing = findQuickAddName(
      designations.map((item) => item['name']?.toString() ?? ''),
      name,
    );
    if (existing != null) return existing;
    final data = await _repository.quickAddDesignation(
      name.trim().replaceAll(RegExp(r'\s+'), ' '),
    );
    final savedName = data['name']?.toString();
    if (savedName == null || savedName.isEmpty) {
      throw StateError(
        data['error']?.toString() ?? 'Failed to add designation',
      );
    }
    final canonical =
        findQuickAddName(
          designations.map((item) => item['name']?.toString() ?? ''),
          savedName,
        ) ??
        savedName;
    if (findQuickAddName(
          designations.map((item) => item['name']?.toString() ?? ''),
          canonical,
        ) ==
        null) {
      designations.add({'id': data['id'], 'name': canonical});
    }
    return canonical;
  }

  Future<String> quickAddSkill(String name) async {
    final existing = findQuickAddName(
      skills.map((item) => item['name']?.toString() ?? ''),
      name,
    );
    if (existing != null) return existing;
    final data = await _repository.quickAddWorkType(
      name.trim().replaceAll(RegExp(r'\s+'), ' '),
    );
    final savedName = data['name']?.toString();
    if (savedName == null || savedName.isEmpty) {
      throw StateError(data['error']?.toString() ?? 'Failed to add skill');
    }
    final canonical =
        findQuickAddName(
          skills.map((item) => item['name']?.toString() ?? ''),
          savedName,
        ) ??
        savedName;
    if (findQuickAddName(
          skills.map((item) => item['name']?.toString() ?? ''),
          canonical,
        ) ==
        null) {
      skills.add({'id': data['id'], 'name': canonical});
    }
    return canonical;
  }

  Future<String> quickAddWageUnit(String name) async {
    final existing = findQuickAddName(
      wageUnits.map((item) => item['name']?.toString() ?? ''),
      name,
    );
    if (existing != null) return existing;
    final data = await _repository.quickAddExpenseUnit(
      name.trim().replaceAll(RegExp(r'\s+'), ' '),
    );
    final savedName = data['name']?.toString();
    if (savedName == null || savedName.isEmpty) {
      throw StateError(data['error']?.toString() ?? 'Failed to add wage unit');
    }
    final canonical =
        findQuickAddName(
          wageUnits.map((item) => item['name']?.toString() ?? ''),
          savedName,
        ) ??
        savedName;
    if (findQuickAddName(
          wageUnits.map((item) => item['name']?.toString() ?? ''),
          canonical,
        ) ==
        null) {
      wageUnits.add({'id': data['id'], 'name': canonical});
    }
    return canonical;
  }

  Future<void> submit() async {
    submitted(true);
    if (!(formKey.currentState?.validate() ?? false)) return;
    isSaving(true);
    try {
      final payload = <String, dynamic>{
        'name': nameController.text.trim(),
        'designation': designation.value,
        'specialty_skill': skill.value,
        'wage_rate': wageRateController.text.trim(),
        'wage_unit': wageUnit.value,
        'contact_phone': phoneController.text.trim(),
        'status': status.value,
        'state': stateName.value,
        'city': cityName.value,
        'address': addressController.text.trim(),
        'notes': notesController.text.trim(),
      };
      final labourController = Get.find<LabourController>();
      if (isEdit) {
        await labourController.updateLabour(worker!.id, payload);
      } else {
        await labourController.addLabour(payload);
      }
    } finally {
      isSaving(false);
    }
  }
}
