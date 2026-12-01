import 'dart:convert';
import 'package:argiot/src/app/modules/subscription/model/farmer_usage_response.dart';
import 'package:argiot/src/app/modules/subscription/model/subscription_model.dart';
import 'package:argiot/src/app/modules/subscription/model/package_list_response.dart';
import 'package:argiot/src/app/modules/subscription/model/subscription_history_response.dart';
import 'package:argiot/src/app/modules/subscription/model/verify_payment_response.dart';

import 'package:argiot/src/app/controller/app_controller.dart';
import 'package:argiot/src/app/service/http/http_service.dart';
import 'package:argiot/src/app/service/http/http_exception.dart';
import 'package:get/get.dart';

class SubscriptionRepository {
  final HttpService _httpService = Get.find();
  final AppDataController appData = Get.find();

  Future<FarmerUsageResponse> getFarmerUsage() async {
    try {
      final response = await _httpService.get('/get_farmer_usage/');
      return FarmerUsageResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load farmer usage: ${e.toString()}');
    }
  }

  Future<SubscriptionModel?> getCurrentSubscription() async {
    try {
      final response = await _httpService.get('/subscription/');
      final data = json.decode(response.body);
      if (data is Map<String, dynamic> && data.isEmpty) return null;
      return SubscriptionModel.fromJson(data as Map<String, dynamic>);
    } on HttpException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    } catch (e) {
      throw Exception('Failed to load subscription: ${e.toString()}');
    }
  }

  Future<SubscriptionHistoryResponse> getSubscriptionHistory({
    int page = 1,
    int pageSize = 15,
  }) async {
    try {
      final query =
          'page=${Uri.encodeQueryComponent(page.toString())}'
          '&page_size=${Uri.encodeQueryComponent(pageSize.toString())}';
      final response = await _httpService.get('/subscription/history/?$query');
      return SubscriptionHistoryResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load subscription history: ${e.toString()}');
    }
  }

  Future<PackageListResponse> getPackages() async {
    try {
      final response = await _httpService.get('/packages/');
      return PackageListResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to load packages: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> switchPlan({
    required int packageId,
    required String billingCycle,
    bool isRenewal = false,
    List<int>? keepFarmIds,
    List<int>? keepCropIds,
  }) async {
    try {
      final body = <String, dynamic>{
        'action': 'initiate',
        'package_id': packageId,
        'billing_cycle': billingCycle,
        'is_renewal': isRenewal,
      };
      if (keepFarmIds != null && keepCropIds != null) {
        body['keep_farm_ids'] = keepFarmIds;
        body['keep_crop_ids'] = keepCropIds;
      }
      final response = await _httpService.post(
        '/subscription/switch-plan/',
        body,
      );
      return Map<String, dynamic>.from(json.decode(response.body) as Map);
    } catch (e) {
      throw Exception('Failed to initialize payment: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> schedulePlanSwitch({
    required int packageId,
    required String billingCycle,
  }) async {
    try {
      final response = await _httpService.post('/subscription/switch-plan/', {
        'action': 'schedule_switch',
        'package_id': packageId,
        'billing_cycle': billingCycle,
      });
      return json.decode(response.body) as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to schedule plan change: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> cancelScheduledSwitch() async {
    try {
      final response = await _httpService.post('/subscription/switch-plan/', {
        'action': 'cancel_scheduled_switch',
      });
      return json.decode(response.body) as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to cancel scheduled plan change: ${e.toString()}');
    }
  }

  Future<VerifyPaymentResponse> verifyPayment({
    required String razorpayPaymentId,
    required String razorpayOrderId,
    required String razorpaySignature,
    required int packageId,
    required String billingCycle,
    bool isRenewal = false,
    String selectionToken = '',
  }) async {
    try {
      final body = <String, dynamic>{
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_order_id': razorpayOrderId,
        'razorpay_signature': razorpaySignature,
        'package_id': packageId,
        'billing_cycle': billingCycle,
        'is_renewal': isRenewal,
      };
      if (selectionToken.isNotEmpty) {
        body['selection_token'] = selectionToken;
      }
      final response = await _httpService.post('/verify_payment/', body);
      return VerifyPaymentResponse.fromJson(json.decode(response.body));
    } catch (e) {
      throw Exception('Failed to verify payment: ${e.toString()}');
    }
  }

  Future<void> reportPaymentStatus({
    required String razorpayOrderId,
    required String status,
  }) async {
    try {
      await _httpService.post('/verify_payment/', {
        'razorpay_order_id': razorpayOrderId,
        'payment_status': status,
      });
    } catch (e) {
      throw Exception('Failed to update payment status: ${e.toString()}');
    }
  }
}
