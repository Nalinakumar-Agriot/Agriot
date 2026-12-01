import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../service/http/http_service.dart';
import '../model/advance_model.dart';

class AdvanceRepository {
  final HttpService _httpService = Get.find();

  Future<AdvancePaginatedResponse> getAdvances({
    int page = 1,
    int pageSize = 20,
    int? staff,
  }) async {
    try {
      final staffParam = staff != null ? '&staff=$staff' : '';
      final response = await _httpService.get(
        '/advances/?page=$page&page_size=$pageSize$staffParam',
      );
      final jsonData = json.decode(response.body);
      return AdvancePaginatedResponse.fromJson(jsonData);
    } catch (e) {
      throw Exception('Failed to load advances: $e');
    }
  }

  Future<void> createAdvance({
    required int staff,
    required String amount,
    required String paymentMethod,
    required DateTime date,
    String description = '',
    String? documentFilePath,
  }) async {
    try {
      final fields = {
        'staff': staff,
        'amount': amount,
        'payment_method': paymentMethod,
        'date': _dateParam(date),
        'description': description,
      };

      if (documentFilePath != null && documentFilePath.isNotEmpty) {
        await _httpService.postMultipart(
          '/advances/',
          fields: fields.map(
            (key, value) => MapEntry(key, value.toString()),
          ),
          files: {
            'document_file': await http.MultipartFile.fromPath(
              'document_file',
              documentFilePath,
            ),
          },
        );
      } else {
        await _httpService.post('/advances/', fields);
      }
    } catch (e) {
      throw Exception('Failed to create advance: $e');
    }
  }

  Future<AdvanceRecord> updateAdvance({
    required int advanceId,
    required String amount,
    required String paymentMethod,
    required DateTime date,
    required String description,
    String? documentFilePath,
    bool clearDocument = false,
  }) async {
    try {
      final fields = {
        'amount': amount,
        'payment_method': paymentMethod,
        'date': _dateParam(date),
        'description': description,
        'clear_document': clearDocument.toString(),
      };

      final response = documentFilePath != null && documentFilePath.isNotEmpty
          ? await _httpService.patchMultipart(
              '/advances/$advanceId/',
              fields: fields,
              files: {
                'document_file': await http.MultipartFile.fromPath(
                  'document_file',
                  documentFilePath,
                ),
              },
            )
          : await _httpService.patch('/advances/$advanceId/', fields);

      return AdvanceRecord.fromJson(
        json.decode(response.body) as Map<String, dynamic>,
      );
    } catch (e) {
      throw Exception('Failed to update advance: $e');
    }
  }

  String _dateParam(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
