import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../service/http/http_exception.dart';
import 'module_enum.dart';
import 'app_controller.dart';
import '../modules/auth/model/manager_permissions.dart';
import '../modules/auth/repository/auth_repository.dart';
import '../modules/profile/model/subscription.dart';
import '../modules/profile/repository/profile_repository.dart';
import '../modules/forming/repository/forming_repository.dart';

class ModuleManagementController extends GetxController {
  final ProfileRepository _profileRepository = ProfileRepository();
  final AuthRepository _authRepository = AuthRepository();
  final FormingRepository _formingRepository = FormingRepository();
  final AppDataController _appData = Get.find<AppDataController>();

  final Rx<Subscription?> subscription = Rx<Subscription?>(null);
  final Rx<ManagerPermissions?> managerPermissions = Rx<ManagerPermissions?>(
    null,
  );
  final RxBool isLoading = false.obs;
  final RxString availableAcres = '0'.obs;
  final RxString maxPackageAcres = 'unlimited'.obs;
  final Rxn<int> landLimit = Rxn<int>();
  final Rxn<int> cropLimit = Rxn<int>();
  final Rxn<int> managerLimit = Rxn<int>();

  // final Set<String> _shownLimitWarnings = <String>{};

  static final List<String> modules = AppModule.values
      .map((m) => m.label)
      .toList();

  bool get isManager =>
      managerPermissions.value?.isManagerUser ?? _appData.isManager.value;

  List<String> get permissions =>
      managerPermissions.value?.permissions ?? const <String>[];

  int? get subscriptionDaysRemaining {
    if (isManager) return null;
    final endDate = _parseDate(subscription.value?.endDate);
    if (endDate == null) return null;

    final today = DateTime.now();
    final currentDate = DateTime(today.year, today.month, today.day);
    return endDate.difference(currentDate).inDays;
  }

  String? get subscriptionExpiryDate {
    if (isManager) return null;
    final endDate = _parseDate(subscription.value?.endDate);
    if (endDate == null) return null;
    return '${endDate.day.toString().padLeft(2, '0')}-'
        '${endDate.month.toString().padLeft(2, '0')}-'
        '${endDate.year}';
  }

  void setManagerPermissions(ManagerPermissions value) {
    managerPermissions.value = value;
    _appData.isManager.value = value.isManagerUser;
  }

  void clearManagerPermissions() {
    managerPermissions.value = null;
    _appData.isManager.value = false;
    subscription.value = null;
    _clearAvailableLimits();
  }

  Future<void> load() async {
    isLoading.value = true;
    try {
      try {
        final perms = await _authRepository.getManagerPermissions();
        setManagerPermissions(perms);
      } catch (_) {
        managerPermissions.value = null;
      }

      if (isManager) {
        subscription.value = null;
        _clearAvailableLimits();
        return;
      }

      await Future.wait([_loadSubscription(), fetchAvailableLimits()]);
    } finally {
      isLoading.value = false;
      update();
    }
  }

  Future<void> _loadSubscription() async {
    try {
      subscription.value = await _profileRepository.getSubscription();
    } catch (_) {
      subscription.value = null;
    }
  }

  // Future<void> loadAvailableLimits() => _limitsLoad ??= _fetchAvailableLimits();

  Future<bool?> fetchAvailableLimits() async {
    try {
      final data = await _formingRepository.getAvailableAcres();
      availableAcres.value =
          (data['available_acres'] ?? data['balance_acre_limit'] ?? '0')
              .toString();
      maxPackageAcres.value = _parseTextLimit(
        data['max_package_acres'] ?? data['max_acre_limit'],
      );
      landLimit.value = _parseLimit(data['land_limit']);
      cropLimit.value = _parseLimit(data['crop_limit']);
      managerLimit.value = _parseLimit(
        data['manager_limit'] ?? data['staff_limit'],
      );
      update();
      return true;
    } on HttpException catch (error) {
      _clearAvailableLimits();
      return error.statusCode == 404 ? false : null;
    } catch (_) {
      _clearAvailableLimits();
      return null;
    }
  }

  void _clearAvailableLimits() {
    availableAcres.value = '0';
    maxPackageAcres.value = '0';
    landLimit.value = null;
    cropLimit.value = null;
    managerLimit.value = null;
  }

  Future<void> showLimitWarning({
    required String resource,
    required String title,
    required String message,
  }) async {
    // if (_shownLimitWarnings.contains(resource)) return;
    final hasActiveSubscription = await fetchAvailableLimits();
    if (hasActiveSubscription == false) {
      await _showLimitDialog(
        title: isManager ? 'Action unavailable' : 'Subscription expired',
        message: isManager
            ? 'This action is unavailable. Please contact the farm owner.'
            : 'Your subscription has expired or is inactive. Renew your plan before adding this resource.',
      );
      return;
    }
    if (hasActiveSubscription == null) {
      Get.snackbar(
        isManager
            ? 'Unable to verify availability'
            : 'Unable to verify subscription',
        isManager
            ? 'Please check your connection or contact the farm owner.'
            : 'Please check your connection and try again.',
      );
      return;
    }

    final limit = switch (resource) {
      'land' => landLimit.value,
      'crop' => cropLimit.value,
      'employee' => managerLimit.value,
      _ => 1,
    };
    if (limit == null || limit <= -1 || limit > 0) return;
    // _shownLimitWarnings.add(resource);
    await _showLimitDialog(
      title: isManager ? 'Action unavailable' : title,
      message: isManager
          ? 'This resource limit has been reached. Please contact the farm owner.'
          : message,
    );
  }

  Future<void> _showLimitDialog({
    required String title,
    required String message,
  }) async {
    await Get.dialog<void>(
      barrierDismissible: false,
      AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Get
              ..back()
              ..back(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  int? _parseLimit(dynamic value) {
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty || text.toLowerCase() == 'unlimited') return 10000;
    return int.tryParse(text) ?? 0;
  }

  String _parseTextLimit(dynamic value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty || text.toLowerCase() == 'unlimited'
        ? 'unlimited'
        : text;
  }

  Future<void> refreshData() async {
    await load();
  }

  bool canAccess(AppModule module) {
    final perms = managerPermissions.value;
    if (perms != null && perms.isManagerUser) {
      return perms.canAccess(module.label);
    }

    final sub = subscription.value;
    if (sub != null && sub.modules.isNotEmpty) {
      if (!sub.modules.contains(module.label)) return false;
    }
    return true;
  }

  DateTime? _parseDate(String? value) {
    if (value == null || value.trim().isEmpty || value == '-') return null;
    final parsed = DateTime.tryParse(value);
    if (parsed != null) {
      return DateTime(parsed.year, parsed.month, parsed.day);
    }

    final parts = value.split('-');
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    return DateTime.tryParse(
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}',
    );
  }
}
