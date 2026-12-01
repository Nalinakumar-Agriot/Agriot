import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../modules/auth/model/verify_otp.dart';
import 'app_controller.dart';
import 'module_management_controller.dart';

class StorageService extends GetxService {
  final GetStorage _box = GetStorage();
  final AppDataController appData = Get.find();
  final ModuleManagementController module = Get.find();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      keyCipherAlgorithm:
          KeyCipherAlgorithm.RSA_ECB_OAEPwithSHA_256andMGF1Padding,
      storageCipherAlgorithm: StorageCipherAlgorithm.AES_GCM_NoPadding,
      migrateOnAlgorithmChange: true,
      migrateWithBackup: true,
    ),
  );
  @override
  Future<void> onInit() async {
    super.onInit();
    // await GetStorage.init();
    await _box.writeIfNull('isLoggedIn', false);
    await _box.writeIfNull('walkthrough', false);
  }

  Future<void> saveUserData(VerifyOtp data) async {
    await _box.write('userId', data.farmerID);
    await _box.write('isManager', data.isManager);
    await _box.write('managerID', data.managerID);
    appData.isManager.value = data.isManager;
    await updateUser(data: data);
  }

  Future<void> saveManagerData({
    required int isManager,
    required String permissions,
  }) async {
    await _box.write('isManager', isManager);
    await _box.write('availableManagerPermissions', permissions);
    appData.isManager.value = isManager == 1;
  }

  Future<void> saveToken(String token) async {
    final normalizedToken = token.trim();
    if (normalizedToken.isEmpty) {
      throw StateError('Cannot save an empty authentication token');
    }

    try {
      await _secureStorage.write(key: 'token', value: normalizedToken);
    } on Exception {
      // The local fallback below keeps sessions working when secure storage
      // is unavailable on a device.
    }
    await _box.write('token', normalizedToken);
    appData.token.value = normalizedToken;
  }

  Future<String?> getToken() => _readToken();

  Future<void> updateLoginState(bool status) async {
    await _box.write('isLoggedIn', status);
    await updateUser();
  }

  Future<void> updateWalkthrough(bool status) async {
    await _box.write('walkthrough', status);
  }

  Future<bool> getLoginState() async {
    bool? status = _box.read('isLoggedIn');
    return status ?? false;
  }

  Future<void> updateUser({VerifyOtp? data}) async {
    AppDataController appData = Get.put(AppDataController());

    appData.token.value = await _readToken() ?? '';
    await module.load();
    return;
  }

  bool get isLoggedIn => _box.read('isLoggedIn') ?? false;
  bool get iswalkthroughCompleted => _box.read('walkthrough') ?? false;

  Future<bool> restoreLoginState() async {
    appData.isManager.value =
        _box.read('isManager') == true || _box.read('isManager') == 1;
    final token = await _readToken();
    if (token == null || token.isEmpty) {
      appData.token.value = '';
      appData.isManager.value = false;
      if (isLoggedIn) await _box.write('isLoggedIn', false);
      return false;
    }
    appData.token.value = token;
    if (!isLoggedIn) {
      await _box.write('isLoggedIn', true);
    }
    return true;
  }

  Future<void> clear() async {
    final walkthroughCompleted = iswalkthroughCompleted;
    await _box.erase();
    await _box.write('walkthrough', walkthroughCompleted);
    try {
      await _secureStorage.delete(key: 'token');
    } on Exception {
      // The fallback token is removed below even if secure storage fails.
    }
    await _box.remove('token');
    appData.token.value = '';
    appData.isManager.value = false;
  }

  Future<String?> _readToken() async {
    try {
      final token = await _secureStorage.read(key: 'token');
      if (token != null && token.trim().isNotEmpty) {
        return token.trim();
      }
    } on Exception {
      // Fall back to the locally persisted token below.
    }

    final storedToken = _box.read<String>('token');
    if (storedToken == null || storedToken.trim().isEmpty) {
      return null;
    }

    final normalizedToken = storedToken.trim();
    try {
      await _secureStorage.write(key: 'token', value: normalizedToken);
    } on Exception {
      // Keep the fallback token when secure storage remains unavailable.
    }
    return normalizedToken;
  }
}
