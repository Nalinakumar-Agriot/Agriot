import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../service/http/http_service.dart';
import '../model/my_document_model.dart';

class MyDocumentsRepository {
  final HttpService _httpService = Get.find<HttpService>();

  /// List all documents
  Future<List<MyDocument>> getDocuments({int page = 1}) async {
    final response = await _httpService.get(
      '/documents/?page=$page&page_size=50',
    );
    final jsonData = json.decode(response.body);
    final results = jsonData['results'] ?? jsonData;
    return (results as List).map((item) => MyDocument.fromJson(item)).toList();
  }

  /// Upload a new document with file
  Future<MyDocument> uploadDocument({
    required String title,
    required String category,
    String? description,
    required File file,
  }) async {
    final fields = <String, String>{'title': title, 'category': category};
    if (description != null && description.isNotEmpty) {
      fields['description'] = description;
    }
    final response = await _httpService.postMultipart(
      '/documents/',
      fields: fields,
      files: {'file': await http.MultipartFile.fromPath('file', file.path)},
    );
    final jsonData = json.decode(response.body);
    return MyDocument.fromJson(jsonData);
  }

  /// Update document details (with optional file replacement)
  Future<void> updateDocument({
    required int id,
    required String title,
    required String category,
    String? description,
    File? file,
  }) async {
    final fields = <String, String>{'title': title, 'category': category};
    if (description != null) {
      fields['description'] = description;
    }
    final files = <String, http.MultipartFile>{};
    if (file != null) {
      files['file'] = await http.MultipartFile.fromPath('file', file.path);
    }
    await _httpService.patchMultipart(
      '/documents/$id/',
      fields: fields,
      files: files,
    );
  }

  /// Delete a document
  Future<void> deleteDocument(int id) async {
    await _httpService.delete('/documents/$id/');
  }

  /// Get document categories
  Future<List<DocumentCategory>> getCategories() async {
    final response = await _httpService.get('/documents/categories/');
    final jsonData = json.decode(response.body);
    final results = jsonData is List ? jsonData : (jsonData['results'] ?? []);
    return (results as List)
        .map((item) => DocumentCategory.fromJson(item))
        .toList();
  }

  /// Get document summary
  Future<DocumentSummary> getSummary() async {
    final response = await _httpService.get('/documents/summary/');
    final jsonData = json.decode(response.body);
    return DocumentSummary.fromJson(jsonData);
  }
}
