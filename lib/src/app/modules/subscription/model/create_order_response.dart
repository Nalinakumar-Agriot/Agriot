class CreateOrderResponse {
  final String orderId;
  final String keyId;
  final int amount;
  final int packageId;
  final String packageName;
  final String billingCycle;
  final String billingCycleLabel;
  final String mobileNumber;
  final String fullName;
  final Map<String, dynamic> quote;
  final String selectionToken;

  CreateOrderResponse({
    required this.orderId,
    required this.keyId,
    required this.amount,
    required this.packageId,
    required this.packageName,
    required this.billingCycle,
    required this.billingCycleLabel,
    required this.mobileNumber,
    required this.fullName,
    required this.quote,
    this.selectionToken = '',
  });

  factory CreateOrderResponse.fromJson(Map<String, dynamic> json) =>
      CreateOrderResponse(
        orderId: json['order_id']?.toString() ?? '',
        keyId: json['key_id']?.toString() ?? '',
        amount: int.tryParse(json['amount']?.toString() ?? '') ?? 0,
        packageId: int.tryParse(json['package_id']?.toString() ?? '') ?? 0,
        packageName: json['package_name']?.toString() ?? '',
        billingCycle: json['billing_cycle']?.toString() ?? 'monthly',
        billingCycleLabel: json['billing_cycle_label']?.toString() ?? 'Monthly',
        mobileNumber: json['mobile_number']?.toString() ?? '',
        fullName: json['fullname']?.toString() ?? '',
        quote: json['quote'] is Map
            ? Map<String, dynamic>.from(json['quote'] as Map)
            : const {},
        selectionToken: json['selection_token']?.toString() ?? '',
      );
}
