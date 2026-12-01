class AdvanceRecord {
  final int id;
  final String amount;
  final String date;
  final String paymentMethod;
  final bool isPaid;
  final String totalPaidAmount;
  final String remainingBalance;
  final String paymentStatus;
  final List<AdvancePaymentRecord> paymentHistory;
  final int staff;
  final String staffName;
  final String description;
  final String? documentFile;

  AdvanceRecord({
    required this.id,
    required this.amount,
    required this.date,
    required this.paymentMethod,
    required this.isPaid,
    required this.staff,
    String? totalPaidAmount,
    String? remainingBalance,
    String? paymentStatus,
    this.paymentHistory = const [],
    this.staffName = '',
    this.description = '',
    this.documentFile,
  }) : totalPaidAmount = totalPaidAmount ?? '0.00',
       remainingBalance = remainingBalance ?? amount,
       paymentStatus =
           paymentStatus ?? (isPaid ? 'Fully Paid' : 'Pending');

  factory AdvanceRecord.fromJson(Map<String, dynamic> json) {
    final amount = json['amount']?.toString() ?? '0.00';
    final isPaid = json['is_paid'] == true;
    return AdvanceRecord(
      id: _toInt(json['id']),
      amount: amount,
      date: json['date']?.toString() ?? '',
      paymentMethod: json['payment_method']?.toString() ?? '',
      isPaid: isPaid,
      totalPaidAmount: json['total_paid_amount']?.toString() ?? '0.00',
      remainingBalance:
          json['remaining_balance']?.toString() ?? (isPaid ? '0.00' : amount),
      paymentStatus:
          json['payment_status']?.toString() ??
          (isPaid ? 'Fully Paid' : 'Pending'),
      paymentHistory:
          (json['payment_history'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(AdvancePaymentRecord.fromJson)
              .toList() ??
          const [],
      staff: _toInt(json['staff']),
      staffName: json['staff_name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      documentFile: json['document_file']?.toString(),
    );
  }

  String get staffLabel => staffName.isNotEmpty ? staffName : 'Staff #$staff';

  double get amountDouble => double.tryParse(amount) ?? 0.0;
  double get totalPaidAmountDouble =>
      double.tryParse(totalPaidAmount) ?? 0.0;
  double get remainingBalanceDouble =>
      double.tryParse(remainingBalance) ?? amountDouble;

  String get documentFileName {
    final pathSegments = Uri.tryParse(documentFile ?? '')?.pathSegments;
    return pathSegments == null || pathSegments.isEmpty
        ? ''
        : pathSegments.last;
  }

  static int _toInt(dynamic value) =>
      value is int ? value : int.tryParse(value?.toString() ?? '') ?? 0;

  static int? _toNullableInt(dynamic value) =>
      value == null ? null : _toInt(value);
}

class AdvancePaymentRecord {
  final String id;
  final String amount;
  final String paymentDate;
  final String paymentMethod;
  final String status;
  final int? payrollId;

  const AdvancePaymentRecord({
    required this.id,
    required this.amount,
    required this.paymentDate,
    required this.paymentMethod,
    required this.status,
    this.payrollId,
  });

  factory AdvancePaymentRecord.fromJson(Map<String, dynamic> json) =>
      AdvancePaymentRecord(
        id: json['id']?.toString() ?? '',
        amount: json['amount']?.toString() ?? '0.00',
        paymentDate: json['payment_date']?.toString() ?? '',
        paymentMethod: json['payment_method']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
        payrollId: AdvanceRecord._toNullableInt(json['payroll_id']),
      );

  double get amountDouble => double.tryParse(amount) ?? 0.0;
}

class AdvancePaginatedResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<AdvanceRecord> results;

  AdvancePaginatedResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory AdvancePaginatedResponse.fromJson(Map<String, dynamic> json) =>
      AdvancePaginatedResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results:
            (json['results'] as List<dynamic>?)
                ?.map((item) => AdvanceRecord.fromJson(item))
                .toList() ??
            [],
      );
}
