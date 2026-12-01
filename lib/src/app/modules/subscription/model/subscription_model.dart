class SubscriptionModel {
  final int id;
  final int packageId;
  final String packageName;
  final double packagePrice;
  final double monthlyAmount;
  final String billingCycle;
  final String billingCycleLabel;
  final String paymentStatus;
  final String subscriptionStatus;
  final bool autoRenew;
  final double amountPaid;
  final double creditApplied;
  final int? scheduledPackageId;
  final String? scheduledPackageName;
  final String? scheduledBillingCycle;
  final String startDate;
  final String endDate;
  final int maxAcreLimit;
  final int balanceAcreLimit;
  final int maxLandLimit;
  final int balanceLandLimit;
  final bool landLimitUnlimited;
  final String maxCropLimit;
  final String maxUserLimit;

  SubscriptionModel({
    required this.id,
    required this.packageId,
    required this.packageName,
    required this.packagePrice,
    required this.monthlyAmount,
    required this.billingCycle,
    required this.billingCycleLabel,
    required this.paymentStatus,
    required this.subscriptionStatus,
    this.autoRenew = false,
    this.amountPaid = 0,
    this.creditApplied = 0,
    this.scheduledPackageId,
    this.scheduledPackageName,
    this.scheduledBillingCycle,
    required this.startDate,
    required this.endDate,
    required this.maxAcreLimit,
    required this.balanceAcreLimit,
    required this.maxLandLimit,
    required this.balanceLandLimit,
    required this.landLimitUnlimited,
    this.maxCropLimit = '0',
    this.maxUserLimit = '0',
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    final rawLandLimit = json['max_land_limit'];
    final landLimitText = rawLandLimit?.toString().trim().toLowerCase() ?? '';
    final landLimitUnlimited =
        rawLandLimit == null ||
        landLimitText.isEmpty ||
        landLimitText == 'unlimited';

    return SubscriptionModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      packageId: int.tryParse(json['package']?.toString() ?? '') ?? 0,
      packageName: json['package_name'] ?? '',
      packagePrice: double.tryParse(json['package_price'].toString()) ?? 0,
      monthlyAmount: double.tryParse(json['monthly_amount'].toString()) ?? 0,
      billingCycle: (json['billing_cycle'] ?? 'monthly').toString(),
      billingCycleLabel:
          (json['billing_cycle_label'] ?? _billingCycleLabel(json['billing_cycle']))
              .toString(),
      paymentStatus: json['payment_status'] ?? '',
      subscriptionStatus: json['subscription_status'] ?? '',
      autoRenew: json['auto_renew'] == true || json['auto_renew'] == 1,
      amountPaid: double.tryParse(json['amount_paid']?.toString() ?? '') ?? 0,
      creditApplied:
          double.tryParse(json['credit_applied']?.toString() ?? '') ?? 0,
      scheduledPackageId: int.tryParse(
        json['scheduled_package']?.toString() ?? '',
      ),
      scheduledPackageName: json['scheduled_package_name']?.toString(),
      scheduledBillingCycle: json['scheduled_billing_cycle']?.toString(),
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] ?? '',
      maxAcreLimit: int.tryParse(json['max_acre_limit'].toString()) ?? 0,
      balanceAcreLimit:
          int.tryParse(json['balance_acre_limit'].toString()) ?? 0,
      maxLandLimit: int.tryParse(landLimitText) ?? 0,
      balanceLandLimit:
          int.tryParse(json['balance_land_limit'].toString()) ?? 0,
      landLimitUnlimited: landLimitUnlimited,
      maxCropLimit: json['max_crop_limit']?.toString() ?? '0',
      maxUserLimit: json['max_user_limit']?.toString() ?? '0',
    );
  }

  static String _billingCycleLabel(dynamic cycle) => switch ((cycle ?? 'monthly').toString().toLowerCase()) {
      'quarterly' || 'quarter' => 'Quarterly',
      'yearly' || 'annual' || 'year' => 'Annual',
      _ => 'Monthly',
    };

  bool get isActive {
    if (subscriptionStatus.toLowerCase() != 'active' || !isPaymentSettled) {
      return false;
    }
    final expiry = DateTime.tryParse(endDate);
    if (expiry == null) return true;
    final effectiveExpiry = RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(endDate)
        ? expiry.add(const Duration(days: 1))
        : expiry;
    return effectiveExpiry.isAfter(DateTime.now());
  }

  bool get isPaymentSettled => const {
    'paid',
    'success',
    'settled',
    'captured',
    'completed',
  }.contains(paymentStatus.toLowerCase());

  bool get isPaymentPending => const {
    'pending',
    'created',
    'initiated',
    'processing',
  }.contains(paymentStatus.toLowerCase());

  bool get isPaymentFailed => const {
    'failed',
    'cancelled',
    'canceled',
    'error',
  }.contains(paymentStatus.toLowerCase());

  bool get isExpired {
    if (isActive || isPaymentPending || !isPaymentSettled) return false;
    final status = subscriptionStatus.toLowerCase();
    if (const {'expired', 'cancelled', 'canceled', 'inactive'}.contains(status)) {
      return true;
    }
    final expiry = DateTime.tryParse(endDate);
    if (expiry == null) return false;
    final effectiveExpiry = RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(endDate)
        ? expiry.add(const Duration(days: 1))
        : expiry;
    return !effectiveExpiry.isAfter(DateTime.now());
  }

  String get displayStatus {
    if (isActive) return 'Active';
    if (isPaymentPending) return 'Payment Pending';
    if (isPaymentFailed) return 'Payment Failed';
    if (isExpired) return 'Expired';
    final status = subscriptionStatus.trim();
    return status.isEmpty ? 'Inactive' : status;
  }
}
