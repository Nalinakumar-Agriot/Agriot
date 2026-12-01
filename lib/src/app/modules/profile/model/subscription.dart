class Subscription {
  final String packageName;
  final String packagePrice;
  final String maxAcreSupport;
  final String balanceAcreLimit;
  final String monthlyAmount;
  final String paymentStatus;
  final String subscriptionStatus;
  final String startDate;
  final String endDate;
  final String myLand;
  final String balanceLandLimit;
  final String myCrop;
  final String balanceCropLimit;
  final String myUsers;
  final String balanceUserLimit;
  final List<String> modules;

  Subscription({
    required this.packageName,
    required this.packagePrice,
    required this.maxAcreSupport,
    required this.balanceAcreLimit,
    required this.monthlyAmount,
    required this.paymentStatus,
    required this.subscriptionStatus,
    required this.startDate,
    required this.endDate,
    required this.myLand,
    required this.balanceLandLimit,
    required this.myCrop,
    required this.balanceCropLimit,
    required this.myUsers,
    required this.balanceUserLimit,
    this.modules = const [],
  });

  factory Subscription.fromJson(Map<String, dynamic> json) => Subscription(
    packageName: json['package_name']?.toString() ?? '-',
    packagePrice: json['package_price']?.toString() ?? '0',
    maxAcreSupport: json['max_acre_limit']?.toString() ?? '',
    balanceAcreLimit: json['balance_acre_limit']?.toString() ?? '',
    monthlyAmount: json['monthly_amount']?.toString() ?? '0',
    paymentStatus: json['payment_status']?.toString() ?? '',
    subscriptionStatus: json['subscription_status']?.toString() ?? '',
    startDate: json['start_date']?.toString() ?? '-',
    endDate: json['end_date']?.toString() ?? '-',
    myLand: json['max_land_limit']?.toString() ?? '',
    balanceLandLimit: json['balance_land_limit']?.toString() ?? '',
    myCrop: json['max_crop_limit']?.toString() ?? '',
    balanceCropLimit: json['balance_crop_limit']?.toString() ?? '',
    myUsers: json['max_user_limit']?.toString() ?? '',
    balanceUserLimit: json['balance_user_limit']?.toString() ?? '',
    modules: json['modules'] != null
        ? List<String>.from(json['modules'])
        : const [],
  );
}
