class Transaction {
  final int id;
  final String closeDate;
  final String description;
  final String paymentMethod;
  final String category; 
  final String tags;
  final String status;
  final String amount;
  final String createdAt;
  final int farmer;
  final int farm;
  final int? vendor;
  final String? farmName;
  final String? vendorName;
  final String? quantity;
  final String? unit;
  final double? balanceDue;
  final bool isRecurring;
  final String? repeatCycle;
  final String? reminderType;
  final String? reminderCustomDate;
  final int? cropSplitId;
  final bool farmIsInactive;
  final bool cropIsInactive;

  bool get isEditable => !farmIsInactive && !cropIsInactive;

  Transaction({
    required this.id,
    required this.closeDate,
    required this.description,
    required this.paymentMethod,
    required this.category, 
    required this.tags,
    required this.status,
    required this.amount,
    required this.createdAt,
    required this.farmer,
    required this.farm,
    this.vendor,
    this.farmName,
    this.vendorName,
    this.quantity,
    this.unit,
    this.balanceDue,
    this.isRecurring = false,
    this.repeatCycle,
    this.reminderType,
    this.reminderCustomDate,
    this.cropSplitId,
    this.farmIsInactive = false,
    this.cropIsInactive = false,
  });

  double get amountValue => double.tryParse(amount) ?? 0;
  bool get isCost => status == 'Cost';
  String get formattedAmount => '₹${(amountValue.abs()).toStringAsFixed(0)}';
  double get paidAmount => amountValue.abs();
  double get actualPrice => amountValue.abs() + (balanceDue ?? 0);

  static int? _cropSplitIdFromJson(Map<String, dynamic> json) {
    final value = json['crop_split_id'] ?? json['crop_split'];
    if (value != null) return int.tryParse(value.toString());
    final match = RegExp(
      r'(?:CropSplit\s*#|Crop\s*Split\s*ID:\s*)(\d+)',
      caseSensitive: false,
    ).firstMatch('${json['tags'] ?? ''} ${json['description'] ?? ''}');
    return int.tryParse(match?.group(1) ?? '');
  }

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
    id: json['id'] ?? 0,
    closeDate: json['close_date'] ?? '',
    description: json['description'] ?? '',
    paymentMethod: json['payment_method'] ?? '',
    category: json['category'] ?? '', 
    tags: json['tags'] ?? '',
    status: json['status'] ?? '',
    amount: json['amount'] ?? '0',
    createdAt: json['created_at'] ?? '',
    farmer: json['farmer'] ?? 0,
    farm: json['farm'] ?? 0,
    vendor: json['vendor'],
    farmName: json['farm_name'],
    vendorName: json['vendor_name'],
    quantity: json['quantity'],
    unit: json['unit'],
    balanceDue: json['balance_due'] != null
        ? (json['balance_due'] is num
              ? json['balance_due'].toDouble()
              : double.tryParse(json['balance_due'].toString()))
        : null,
    isRecurring: json['is_recurring'] == true || json['is_recurring'] == 'true',
    repeatCycle: json['repeat_cycle'],
    reminderType: json['reminder_type'],
    reminderCustomDate: json['reminder_custom_date'],
    cropSplitId: _cropSplitIdFromJson(json),
    farmIsInactive: json['farm_is_inactive'] == true,
    cropIsInactive: json['crop_is_inactive'] == true,
  );
}

class TransactionListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<Transaction> results;

  TransactionListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  bool get hasMore => next != null;

  factory TransactionListResponse.fromJson(Map<String, dynamic> json) =>
      TransactionListResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results:
            (json['results'] as List<dynamic>?)
                ?.map((x) => Transaction.fromJson(x))
                .where((x) => x.category != "Harvest Trade")
                .toList()
                .toList() ??
            [],
      );
}
