import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:argiot/src/app/service/http/http_exception.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../controller/app_controller.dart';
import '../../controller/subscription_access_controller.dart';
import '../../modules/auth/controller/auth_controller.dart';

class HttpService extends GetxService {
  final AppDataController appData = Get.put(AppDataController());

  late final String baseUrl = appData.baseUrl.value;
  late final String baseUrlIWithodAPi = appData.baseUrlWithoutAPi.value;
  final int timeoutSeconds = 30;

  /// GET Request
  Future<http.Response> getWithodAPi(
    String endpoint, {
    Map<String, String>? headers,
  }) async {
    try {
      final response = await http
          .get(
            Uri.parse(baseUrlIWithodAPi + endpoint),
            headers: _headers(headers),
          )
          .timeout(Duration(seconds: timeoutSeconds));
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  static bool requiresSubscriptionForCreate(String endpoint) {
    final parsed = Uri.tryParse(endpoint);
    final path = (parsed?.path ?? endpoint.split('?').first).toLowerCase();
    final segments = path.split('/').where((part) => part.isNotEmpty).toList();
    while (segments.isNotEmpty &&
        (segments.first == 'api' || segments.first == 'farmer')) {
      segments.removeAt(0);
    }
    if (segments.isEmpty) return false;

    if (segments.any((part) => part.startsWith('quick-add-'))) return true;

    const createResources = {
      'activities',
      'advances',
      'attendance',
      'blueprint-stages',
      'blueprints',
      'consumption',
      'customers',
      'documents',
      'equipment',
      'expenses',
      'farms',
      'guideline-categories',
      'guidelines',
      'inventory',
      'labour',
      'locations',
      'outstanding',
      'payrolls',
      'tasks',
      'transactions',
      'users',
      'vendors',
      'crop-splits',
    };
    if (segments.length == 1 && createResources.contains(segments.first)) {
      return true;
    }

    final route = segments.join('/');
    const explicitCreateRoutes = {
      'dropdowns/customer-types',
      'sales/create',
      'crop-splits/sell',
      'farms/sell_crop_split',
      'farms/upload-document',
      'inventory/harvest-loss',
      'inventory/stock_log',
      'outstanding/add_invoice',
      'payrolls/bulk_execute_paycheck',
      'payrolls/execute_paycheck',
    };
    if (explicitCreateRoutes.contains(route)) return true;

    if (segments.length >= 2 &&
        segments[0] == 'outstanding' &&
        segments.last == 'pay') {
      return true;
    }
    if (segments.length >= 3 &&
        segments[0] == 'crop-splits' &&
        (segments.last == 'sell' || segments.last == 'advance')) {
      return true;
    }
    if (segments.length == 3 &&
        segments[0] == 'crop-splits' &&
        segments.last == 'finalize_harvest') {
      return true;
    }
    if (segments.length == 3 &&
        segments[0] == 'yield' &&
        (segments.last == 'advance' || segments.last == 'finalize-harvest')) {
      return true;
    }
    return route == 'attendance/bulk_update';
  }

  Future<http.Response> getRaw(
    String endpoint, {
    Map<String, String>? headers,
  }) async {
    try {
      final response = await http
          .get(Uri.parse(endpoint), headers: _headers(headers))
          .timeout(Duration(seconds: timeoutSeconds));
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// GET Request
  Future<http.Response> get(
    String endpoint, {
    Map<String, String>? headers,
  }) async {
    try {
      final updatedEndpoint = endpoint;
      final response = await http
          .get(Uri.parse(baseUrl + updatedEndpoint), headers: _headers(headers))
          .timeout(Duration(seconds: timeoutSeconds));
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// PUT Request — supports both JSON and Multipart
  Future<http.Response> put(
    String endpoint,
    dynamic body, {
    Map<String, String>? headers,
  }) async {
    try {
      final updatedEndpoint = endpoint;
      final url = Uri.parse(baseUrl + updatedEndpoint);

      final response = await http
          .put(url, headers: _headers(headers), body: jsonEncode(body))
          .timeout(Duration(seconds: timeoutSeconds));
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<http.Response> patch(
    String endpoint,
    dynamic body, {
    Map<String, String>? headers,
  }) async {
    try {
      final updatedEndpoint = endpoint;
      final url = Uri.parse(baseUrl + updatedEndpoint);

      final response = await http
          .patch(url, headers: _headers(headers), body: jsonEncode(body))
          .timeout(Duration(seconds: timeoutSeconds));
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<http.Response> post(
    String endpoint,
    dynamic body, {
    Map<String, String>? headers,
  }) async {
    try {
      await _ensureCanCreate(endpoint);
      final updatedEndpoint = endpoint;
      final url = Uri.parse(baseUrl + updatedEndpoint);

      final response = await http
          .post(url, headers: _headers(headers), body: jsonEncode(body))
          .timeout(Duration(seconds: timeoutSeconds));
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// POST Form Data Request (for form-urlencoded endpoints)
  Future<http.Response> postForm(
    String endpoint,
    Map<String, String> body, {
    Map<String, String>? headers,
  }) async {
    try {
      await _ensureCanCreate(endpoint);
      final updatedEndpoint = endpoint;
      final url = Uri.parse(baseUrl + updatedEndpoint);

      final response = await http
          .post(
            url,
            headers: {
              'Accept': 'application/json',
              if (headers != null) ...headers,
            },
            body: body,
          )
          .timeout(Duration(seconds: timeoutSeconds));
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// POST Multipart Request (for file uploads)
  Future<http.Response> postMultipart(
    String endpoint, {
    required Map<String, String> fields,
    required Map<String, http.MultipartFile> files,
    Map<String, String>? headers,
  }) async {
    try {
      await _ensureCanCreate(endpoint);
      final url = Uri.parse(baseUrl + endpoint);
      final request = http.MultipartRequest('POST', url);

      final token = appData.token.value;
      if (token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      request.headers['Accept'] = 'application/json';
      if (headers != null) {
        request.headers.addAll(headers);
      }

      fields.forEach((key, value) {
        request.fields[key] = value;
      });
      files.forEach((key, file) {
        request.files.add(file);
      });

      final streamedResponse = await request.send().timeout(
        Duration(seconds: timeoutSeconds),
      );
      final response = await http.Response.fromStream(streamedResponse);
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// PATCH Multipart Request (for partial updates with file uploads)
  Future<http.Response> patchMultipart(
    String endpoint, {
    required Map<String, String> fields,
    required Map<String, http.MultipartFile> files,
    Map<String, String>? headers,
  }) async {
    try {
      final url = Uri.parse(baseUrl + endpoint);
      final request = http.MultipartRequest('PATCH', url);

      final token = appData.token.value;
      if (token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      request.headers['Accept'] = 'application/json';
      if (headers != null) {
        request.headers.addAll(headers);
      }

      fields.forEach((key, value) {
        request.fields[key] = value;
      });
      files.forEach((key, file) {
        request.files.add(file);
      });

      final streamedResponse = await request.send().timeout(
        Duration(seconds: timeoutSeconds),
      );
      final response = await http.Response.fromStream(streamedResponse);
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// DELETE Request
  Future<http.Response> delete(
    String endpoint, {
    Map<String, String>? headers,
    dynamic body,
  }) async {
    try {
      final url = Uri.parse(baseUrl + endpoint);
      final request = http.Request("DELETE", url);
      request.headers.addAll(_headers(headers));

      if (body != null) {
        request.body = jsonEncode(body);
      }

      final streamedResponse = await request.send().timeout(
        Duration(seconds: timeoutSeconds),
      );
      final response = await http.Response.fromStream(streamedResponse);
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Headers
  Map<String, String> _headers(Map<String, String>? headers) {
    final defaultHeaders = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final token = appData.token.value;
    if (token.isNotEmpty) {
      defaultHeaders['Authorization'] = 'Bearer $token';
    }
    if (headers != null) {
      defaultHeaders.addAll(headers);
    }
    return defaultHeaders;
  }

  /// Handle successful response
  http.Response _handleResponse(http.Response response) {
    final subscriptionRequired = _isSubscriptionRequired(response);
    if (subscriptionRequired) {
      unawaited(
        Get.find<SubscriptionAccessController>()
            .showSubscriptionRequiredDialog(),
      );
    } else if (response.statusCode == 401 || response.statusCode == 403) {
      final authController = Get.put(AuthController());
      authController.logout();
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response;
    } else {
      if (_isConfirmationRequired(response)) return response;

      var message = switch (response.statusCode) {
        413 =>
          'The selected file is too large. Please choose a smaller image or document.',
        >= 500 =>
          'The server could not complete the request. Please try again later.',
        _ => response.reasonPhrase ?? 'Request failed.',
      };
      if (response.body.trim().isNotEmpty) {
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map) {
            final bodyMessage = _extractErrorMessage(decoded);
            if (bodyMessage.isNotEmpty) message = bodyMessage;
          }
        } catch (_) {
          // Keep the HTTP reason when the server response is not JSON.
        }
      }
      throw HttpException(message: message, statusCode: response.statusCode);
    }
  }

  bool _isConfirmationRequired(http.Response response) {
    if (response.statusCode != 400) return false;
    try {
      final decoded = jsonDecode(response.body);
      return decoded is Map && decoded['requires_confirmation'] == true;
    } on FormatException {
      return false;
    }
  }

  bool _isSubscriptionRequired(http.Response response) {
    if (response.statusCode != 403) return false;
    try {
      final decoded = jsonDecode(response.body);
      return decoded is Map &&
          (decoded['subscription_required'] == true ||
              decoded['subscription_required']?.toString().toLowerCase() ==
                  'true');
    } on FormatException {
      return false;
    }
  }

  Future<void> _ensureCanCreate(String endpoint) async {
    if (!HttpService.requiresSubscriptionForCreate(endpoint)) return;
    final accessController = Get.find<SubscriptionAccessController>();
    if (!await accessController.ensureCanCreate()) {
      throw HttpException(
        message: 'An active, paid subscription is required to create records.',
        statusCode: 403,
      );
    }
  }

  String _extractErrorMessage(dynamic value, {String? field}) {
    if (value is String) {
      final message = value.trim();
      if (message.isEmpty) return '';
      return field == null ? message : '$field: $message';
    }
    if (value is List) {
      final messages = value
          .map((item) => _extractErrorMessage(item))
          .where((message) => message.isNotEmpty)
          .toList();
      if (messages.isEmpty) return '';
      return field == null
          ? messages.join(' ')
          : '$field: ${messages.join(' ')}';
    }
    if (value is Map) {
      for (final key in ['error', 'detail', 'message', 'non_field_errors']) {
        if (value.containsKey(key)) {
          final message = _extractErrorMessage(value[key]);
          if (message.isNotEmpty) return message;
        }
      }
      for (final entry in value.entries) {
        final name = entry.key.toString().replaceAll('_', ' ');
        final message = _extractErrorMessage(entry.value, field: name);
        if (message.isNotEmpty) return message;
      }
    }
    return '';
  }

  /// Handle errors
  dynamic _handleError(dynamic error) {
    if (error is HttpException) {
      return error;
    } else if (error is http.ClientException) {
      return HttpException(message: error.message);
    } else if (error is SocketException) {
      return HttpException(message: 'No internet connection.');
    } else if (error is TimeoutException) {
      return HttpException(message: 'Connection timed out. Please try again.');
    } else {
      return HttpException(message: 'Unexpected error: $error');
    }
  }
}
