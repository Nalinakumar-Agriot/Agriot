import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'advance_controller.dart';
import 'payroll_controller.dart';
import '../model/advance_model.dart';
import '../model/payroll_model.dart';
import '../model/staff_model.dart';
import '../repository/advance_repository.dart';
import '../repository/payroll_repository.dart';
import '../repository/staff_repository.dart';

class LabourForceDetailController extends GetxController {
  final AdvanceRepository _advanceRepository = AdvanceRepository();
  final PayrollRepository _payrollRepository = PayrollRepository();
  final StaffRepository _staffRepository = StaffRepository();
  StaffRepository get staffRepository => _staffRepository;

  final _staff = Rxn<StaffModel>();
  StaffModel get staff => _staff.value!;

  int? staffId;
  final isLoadingStaff = true.obs;
  final staffLoadError = ''.obs;
  final selectedTab = 0.obs;

  final advances = <AdvanceRecord>[].obs;
  final isLoadingAdvances = false.obs;

  final payouts = <PayrollRecord>[].obs;
  final isLoadingPayouts = false.obs;
  final pendingPayouts = <PendingPayoutRecord>[].obs;
  final pendingPayoutAmount = 0.0.obs;
  final isLoadingPendingPayouts = false.obs;
  final pendingPayoutError = ''.obs;
  final isSubmittingAdvance = false.obs;
  final isTogglingStatus = false.obs;

  @override
  void onInit() {
    super.onInit();
    final arguments = Get.arguments;
    staffId = arguments is int ? arguments : int.tryParse('$arguments');
    if (staffId == null || staffId! <= 0) {
      staffLoadError.value = 'Invalid worker ID';
      isLoadingStaff.value = false;
      return;
    }
    loadStaffDetails();
  }

  Future<void> loadStaffDetails() async {
    final id = staffId;
    if (id == null || id <= 0) {
      staffLoadError.value = 'Invalid worker ID';
      isLoadingStaff.value = false;
      return;
    }

    isLoadingStaff.value = true;
    staffLoadError.value = '';
    try {
      _staff.value = await _staffRepository.getStaffDetail(id);
      await Future.wait([
        fetchAdvances(),
        fetchPayouts(),
        fetchPendingPayouts(),
      ]);
    } catch (e) {
      staffLoadError.value = 'Failed to load worker details: $e';
    } finally {
      isLoadingStaff.value = false;
    }
  }

  Future<void> fetchAdvances() async {
    try {
      isLoadingAdvances.value = true;
      final response = await _advanceRepository.getAdvances(
        pageSize: 50,
        staff: staff.id,
      );
      advances.value = response.results;
    } catch (_) {
      advances.value = [];
    } finally {
      isLoadingAdvances.value = false;
    }
  }

  Future<void> fetchPayouts() async {
    try {
      isLoadingPayouts.value = true;
      final response = await _payrollRepository.getPayrolls(
        pageSize: 50,
        staff: staff.id,
      );
      payouts.value = response.results;
    } catch (_) {
      payouts.value = [];
    } finally {
      isLoadingPayouts.value = false;
    }
  }

  Future<void> fetchPendingPayouts() async {
    try {
      isLoadingPendingPayouts.value = true;
      pendingPayoutError.value = '';
      final response = await _payrollRepository.getPendingPayouts(
        staffId: staff.id,
      );
      pendingPayouts.value = response.records;
      pendingPayoutAmount.value = response.totalAmount;
    } catch (e) {
      pendingPayouts.clear();
      pendingPayoutAmount.value = 0;
      pendingPayoutError.value = e.toString();
    } finally {
      isLoadingPendingPayouts.value = false;
    }
  }

  Future<void> createAdvance({
    required String amount,
    required String paymentMethod,
    required DateTime date,
    String description = '',
    String? documentFilePath,
  }) async {
    try {
      isSubmittingAdvance.value = true;
      await _advanceRepository.createAdvance(
        staff: staff.id,
        amount: amount,
        paymentMethod: paymentMethod,
        date: date,
        description: description,
        documentFilePath: documentFilePath,
      );
      await fetchAdvances();
      if (Get.isRegistered<AdvanceController>()) {
        await Get.find<AdvanceController>().fetchAdvances(page: 1);
      }
      if (Get.isRegistered<PayrollController>()) {
        await Get.find<PayrollController>().fetchRunSheet();
      }
    } catch (e) {
      rethrow;
    } finally {
      isSubmittingAdvance.value = false;
    }
  }

  Future<void> toggleStatus() async {
    if (isTogglingStatus.value) return;
    try {
      isTogglingStatus.value = true;
      final newStatus = staff.isActive ? '1' : '0';
      final updated = StaffModel(
        id: staff.id,
        name: staff.name,
        mobileNumber: staff.mobileNumber,
        dateOfBirth: staff.dateOfBirth,
        gender: staff.gender,
        documentType: staff.documentType,
        documentFile: staff.documentFile,
        profileImage: staff.profileImage,
        isRoleManager: staff.isRoleManager,
        role: staff.role,
        status: newStatus,
        permissions: staff.permissions,
        baseDailyRate: staff.baseDailyRate,
        salaryFrequency: staff.salaryFrequency,
        salary: staff.salary,
        designation: staff.designation,
        designationName: staff.designationName,
        address: staff.address,
        createdAt: staff.createdAt,
      );
      await _staffRepository.updateStaff(staff.id, updated);
      _staff.value = updated;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update status: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    } finally {
      isTogglingStatus.value = false;
    }
  }
}
