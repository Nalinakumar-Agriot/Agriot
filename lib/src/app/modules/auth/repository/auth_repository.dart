import 'dart:convert';

import 'package:argiot/src/app/modules/auth/model/get_otp.dart';
import 'package:argiot/src/app/modules/auth/model/manager_permissions.dart';
import 'package:argiot/src/app/modules/auth/model/verify_otp.dart';
import 'package:argiot/src/app/modules/profile/model/available_profiles_model.dart';
import 'package:argiot/src/app/modules/registration/model/dropdown_item.dart';
import 'package:get/get.dart';

import '../../../service/http/http_service.dart';

class AuthRepository {
  final HttpService _httpService = Get.find();

  Future<String> sendRegistrationOtp(Map<String, String> details) async {
    try {
      final response = await _httpService.postForm('/send_otp/', details);
      final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonResponse['message'] as String? ??
            'Verification code sent to your mobile number.';
      }
      final errorMessage = _extractApiError(jsonResponse);
      throw Exception(
        errorMessage ?? 'Unable to send verification code.',
      );
    } catch (e) {
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }

  }

  String? _extractApiError(dynamic payload) {
    if (payload is String && payload.trim().isNotEmpty) {
      return payload.trim();
    }
    if (payload is List) {
      for (final item in payload) {
        final message = _extractApiError(item);
        if (message != null) return message;
      }
    }
    if (payload is Map) {
      for (final key in const [
        'error',
        'detail',
        'message',
        'non_field_errors',
      ]) {
        if (payload.containsKey(key)) {
          final message = _extractApiError(payload[key]);
          if (message != null) return message;
        }
      }
      for (final entry in payload.entries) {
        final message = _extractApiError(entry.value);
        if (message != null) return '${entry.key}: $message';
      }
    }
    return null;
  }

  Future<List<AppDropdownItem>> getRegistrationStates() =>
      _fetchLocationOptions('/registration/states/', 'states');

  Future<List<AppDropdownItem>> getRegistrationDistricts(int stateId) =>
      _fetchLocationOptions(
        '/registration/districts/?state_id=$stateId',
        'districts',
      );

  Future<List<AppDropdownItem>> getRegistrationTaluks(int districtId) =>
      _fetchLocationOptions(
        '/registration/taluks/?district_id=$districtId',
        'taluks',
      );

  Future<List<AppDropdownItem>> _fetchLocationOptions(
    String endpoint,
    String label,
  ) async {
    try {
      final response = await _httpService.get(endpoint);
      if (response.statusCode < 200 || response.statusCode > 201) {
        throw Exception('Unable to fetch $label. Please try again.');
      }
      final list = jsonDecode(response.body) as List<dynamic>;
      return list
          .map(
            (item) => AppDropdownItem.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<VerifyOtp> verifyRegistrationOtp(String mobile, String otp) async {
    try {
      final response = await _httpService.postForm('/verify_otp_and_payment/', {
        'mobile': mobile,
        'otp': otp,
      });
      final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200 || response.statusCode == 201) {
        return VerifyOtp.fromJson(jsonResponse);
      }
      throw Exception(
        jsonResponse['error'] ??
            jsonResponse['detail'] ??
            'OTP verification failed.',
      );
    } catch (e) {
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<GetOtp> loginWithMobile(
    String mobileNumber,
    bool value, {
    isGoogleLogin = false,
  }) async {
    try {
      final response = await _httpService.postForm('/login/send-otp/', {
        'mobile': mobileNumber,
      });

      final jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return GetOtp.fromJson(jsonResponse);
      } else {
        throw Exception(
          jsonResponse["error"] ?? "Unable to send OTP. Please try again.",
        );
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<VerifyOtp> verifyOtp(
    String mobileNumber,
    String otp,
    bool value,
  ) async {
    try {
      final response = await _httpService.postForm('/login/verify-otp/', {
        'mobile': mobileNumber,
        'otp': otp,
      });

      final jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return VerifyOtp.fromJson(jsonResponse);
      } else {
        throw Exception(
          jsonResponse["error"] ??
              jsonResponse["message"] ??
              "OTP verification failed. Please try again.",
        );
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> logout() async {
    try {
      await _httpService.post('/logout/', {});
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<AvailableProfilesResponse> getAvailableProfiles() async {
    try {
      final response = await _httpService.get('/available-profiles/');
      final jsonResponse =
          jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200 || response.statusCode == 201) {
        return AvailableProfilesResponse.fromJson(jsonResponse);
      }
      throw Exception(
        jsonResponse['error']?.toString() ??
            'Unable to check linked profiles.',
      );
    } catch (e) {
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<ManagerPermissions> getManagerPermissions() async {
    try {
      final response = await _httpService.get('/manager-permissions/');
      final jsonResponse = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return ManagerPermissions.fromJson(jsonResponse);
      }
      throw Exception(
        jsonResponse["error"] ?? "Failed to load manager permissions",
      );
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
