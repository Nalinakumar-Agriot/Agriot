import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../service/http/http_service.dart';
import '../model/staff_model.dart';

class StaffRepository {
  final HttpService _httpService = Get.find();

  HttpService get httpService => _httpService;

  Map<String, String> _toMultipartFields(Map<String, dynamic> json) =>
      json.map(
        (key, value) {
          if (value is List || value is Map) {
            return MapEntry(key, jsonEncode(value));
          }
          if (value == null) {
            return MapEntry(key, '');
          }
          return MapEntry(key, value.toString());
        },
      );

  Future<Map<String, http.MultipartFile>> _buildFiles({
    String? documentFilePath,
    String? profileImagePath,
  }) async {
    final files = <String, http.MultipartFile>{};
    if (documentFilePath != null && documentFilePath.isNotEmpty) {
      files['document_file'] = await http.MultipartFile.fromPath(
        'document_file',
        documentFilePath,
      );
    }
    if (profileImagePath != null && profileImagePath.isNotEmpty) {
      files['profile_image'] = await http.MultipartFile.fromPath(
        'profile_image',
        profileImagePath,
      );
    }
    return files;
  }

  Exception _parseError(dynamic body, String fallback) {
    final messages = <String>[];
    if (body is Map) {
      body.forEach((field, errors) {
        if (errors is List) {
          for (final err in errors) {
            if (body.length == 1) {
              messages.add('$err');
            } else {
              messages.add('${field.toString().replaceAll('_', ' ')}: $err');
            }
          }
        } else if (errors is String) {
          messages.add(errors);
        }
      });
    }
    return Exception(messages.isNotEmpty ? messages.join('\n') : fallback);
  }

  Future<StaffListResponse> getStaff({
    int page = 1,
    int pageSize = 50,
    String? role,
    String? status,
    String? search,
  }) async {
    try {
      var query = '?page=$page&page_size=$pageSize';
      if (role != null && role.isNotEmpty) {
        query += '&role=${Uri.encodeQueryComponent(role)}';
      }
      if (status != null && status.isNotEmpty) {
        query += '&status=${Uri.encodeQueryComponent(status)}';
      }
      if (search != null && search.trim().isNotEmpty) {
        query += '&search=${Uri.encodeQueryComponent(search.trim())}';
      }
      final response = await _httpService.get('/users/$query');
      return StaffListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load staff: $e');
    }
  }

  Future<StaffModel> getStaffDetail(int id) async {
    try {
      final response = await _httpService.get('/users/$id/');
      return StaffModel.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load staff details: $e');
    }
  }

  Future<StaffModel> createStaff(
    StaffModel data, {
    String? documentFilePath,
    String? profileImagePath,
  }) async {
    try {
      final files = await _buildFiles(
        documentFilePath: documentFilePath,
        profileImagePath: profileImagePath,
      );
      final response = files.isEmpty
          ? await _httpService.post('/users/', data.toJson())
          : await _httpService.postMultipart(
              '/users/',
              fields: _toMultipartFields(data.toJson()),
              files: files,
            );
      if (response.statusCode >= 400) {
        throw _parseError(json.decode(response.body), 'Failed to create staff');
      }
      return StaffModel.fromJson(json.decode(response.body));
    } catch (e) {
      if (e is Exception && !e.toString().contains('Failed to create staff')) {
        rethrow;
      }
      throw Exception('Failed to create staff: $e');
    }
  }

  Future<StaffModel> updateStaff(
    int id,
    StaffModel data, {
    String? documentFilePath,
    String? profileImagePath,
  }) async {
    try {
      final files = await _buildFiles(
        documentFilePath: documentFilePath,
        profileImagePath: profileImagePath,
      );
      final response = files.isEmpty
          ? await _httpService.patch('/users/$id/', data.toJson())
          : await _httpService.patchMultipart(
              '/users/$id/',
              fields: _toMultipartFields(data.toJson()),
              files: files,
            );
      if (response.statusCode >= 400) {
        throw _parseError(json.decode(response.body), 'Failed to update staff');
      }
      return StaffModel.fromJson(json.decode(response.body));
    } catch (e) {
      if (e is Exception && !e.toString().contains('Failed to update staff')) {
        rethrow;
      }
      throw Exception('Failed to update staff: $e');
    }
  }

  Future<void> deleteStaff(int id) async {
    try {
      final response = await _httpService.delete('/users/$id/');
      if (response.statusCode >= 400) {
        throw Exception('Failed to delete staff');
      }
    } catch (e) {
      throw Exception('Failed to delete staff: $e');
    }
  }

}
