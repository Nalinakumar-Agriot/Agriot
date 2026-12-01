import 'dart:convert';

import 'package:argiot/src/app/modules/profile/model/available_profiles_model.dart';
import 'package:argiot/src/app/service/http/http_service.dart';
import 'package:get/get.dart';

class ProfileSwitchRepository {
  final HttpService _httpService = Get.find();

  Future<AvailableProfilesResponse> getAvailableProfiles() async {
    try {
      final response = await _httpService.get('/available-profiles/');
      final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200 || response.statusCode == 201) {
        return AvailableProfilesResponse.fromJson(jsonResponse);
      }
      throw Exception(
        jsonResponse['error']?.toString() ??
            'Unable to fetch available profiles',
      );
    } catch (e) {
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<SwitchProfileResult> switchProfile(
    String profileType, {
    int? staffId,
  }) async {
    try {
      final requestBody = <String, dynamic>{
        'profile_type': profileType,
      };
      if (profileType == 'manager' && staffId != null) {
        requestBody['staff_id'] = staffId;
      }

      final response = await _httpService.post('/switch-profile/', requestBody);
      final jsonResponse = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200 || response.statusCode == 201) {
        return SwitchProfileResult.fromJson(jsonResponse);
      }
      throw Exception(
        jsonResponse['error']?.toString() ??
            jsonResponse['message']?.toString() ??
            'Profile switch failed',
      );
    } catch (e) {
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }
}
