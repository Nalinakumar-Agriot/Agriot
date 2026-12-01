import 'dart:async';
import 'dart:convert';
import 'package:argiot/src/app/modules/profile/model/profile_model.dart';
import 'package:argiot/src/app/modules/profile/model/subscription.dart';
import 'package:argiot/src/app/service/http/http_service.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class ProfileRepository {
  final HttpService _httpService = Get.find();

  Future<bool> updateProfile(
    Map<String, dynamic> data, {
    String? imageBase64,
    String? imageFileName,
    String? certificateBase64,
    String? certificateFileName,
  }) async {
    try {
      final response = await _httpService.patchMultipart(
        '/profile/',
        fields: {
          for (final entry in data.entries)
            if (entry.value != null) entry.key: entry.value.toString(),
        },
        files: {
          if (imageBase64 != null && imageBase64.isNotEmpty)
            'profile_image': http.MultipartFile.fromBytes(
              'profile_image',
              base64Decode(imageBase64),
              filename: _fileName(imageFileName, 'profile.png'),
            ),
          if (certificateBase64 != null && certificateBase64.isNotEmpty)
            'msme_certificate': http.MultipartFile.fromBytes(
              'msme_certificate',
              base64Decode(certificateBase64),
              filename: _fileName(
                certificateFileName,
                'msme_certificate.pdf',
              ),
            ),
        },
      );
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return true;
      }
      throw Exception(_errorMessage(response.body));
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  String _errorMessage(String body) {
    try {
      final decoded = json.decode(body);
      if (decoded is Map && decoded['error'] != null) {
        return decoded['error'].toString();
      }
      return body;
    } catch (_) {
      return body;
    }
  }

  String _fileName(String? path, String fallback) {
    if (path == null || path.isEmpty) return fallback;
    final name = path.split(RegExp(r'[/\\]')).last;
    if (name.isEmpty || !name.contains('.')) return fallback;
    return name;
  }

  Future<Subscription> getSubscription() async {
    try {
      final response = await _httpService.get('/subscription/');
      if (response.statusCode == 200) {
        return Subscription.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to load subscription');
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<ProfileModel> getProfile() async {
    try {
      final response = await _httpService.get('/profile/');
      if (response.statusCode == 200) {
        return ProfileModel.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to load profile');
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
