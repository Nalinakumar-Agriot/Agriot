class PayrollRecord {
  final int id;
  final String employeeName;
  final String month;
  final String baseRate;
  final double presentDays;
  final int absentDays;
  final String advanceDeduction;
  final String incentives;
  final String netPay;
  final String paymentMethod;
  final String paidOn;
  final int staff;
  final String periodStart;
  final String periodEnd;

  PayrollRecord({
    required this.id,
    required this.employeeName,
    required this.month,
    required this.baseRate,
    required this.presentDays,
    required this.absentDays,
    required this.advanceDeduction,
    required this.incentives,
    required this.netPay,
    required this.paymentMethod,
    required this.paidOn,
    required this.staff,
    this.periodStart = '',
    this.periodEnd = '',
  });

  factory PayrollRecord.fromJson(Map<String, dynamic> json) => PayrollRecord(
    id: json['id'] ?? 0,
    employeeName: json['employee_name'] ?? '',
    month: json['month'] ?? '',
    baseRate: json['base_rate']?.toString() ?? '0.00',
    presentDays: _parsePayrollDecimal(
      json['present_days'],
      fieldName: 'present_days',
    ),
    absentDays: json['absent_days'] ?? 0,
    advanceDeduction: json['advance_deduction']?.toString() ?? '0.00',
    incentives: json['incentives']?.toString() ?? '0.00',
    netPay: json['net_pay']?.toString() ?? '0.00',
    paymentMethod: json['payment_method'] ?? '',
    paidOn: json['paid_on'] ?? '',
    staff: json['staff'] ?? 0,
    periodStart: json['period_start']?.toString() ?? '',
    periodEnd: json['period_end']?.toString() ?? '',
  );

  double get baseRateDouble => double.tryParse(baseRate) ?? 0.0;
  double get advanceDeductionDouble => double.tryParse(advanceDeduction) ?? 0.0;
  double get incentivesDouble => double.tryParse(incentives) ?? 0.0;
  double get netPayDouble => double.tryParse(netPay) ?? 0.0;
}

double _parsePayrollDecimal(dynamic value, {required String fieldName}) {
  if (value == null) return 0;
  if (value is num) return value.toDouble();

  final parsed = double.tryParse(value.toString());
  if (parsed == null || !parsed.isFinite) {
    throw FormatException('Invalid $fieldName value: $value');
  }
  return parsed;
}

class PayrollRunSheetItem {
  final int id;
  final String name;
  final String role;
  final String baseRate;
  final String salaryFrequency;
  final double presentDays;
  final double absentDays;
  final int halfDays;
  final double totalWorked;
  final String advance;
  final String gross;
  final String netPay;
  final bool alreadyPaid;
  final bool isSuspended;

  PayrollRunSheetItem({
    required this.id,
    required this.name,
    required this.role,
    required this.baseRate,
    this.salaryFrequency = 'Daily',
    required this.presentDays,
    required this.absentDays,
    required this.halfDays,
    required this.totalWorked,
    required this.advance,
    required this.gross,
    required this.netPay,
    this.alreadyPaid = false,
    this.isSuspended = false,
  });

  factory PayrollRunSheetItem.fromJson(Map<String, dynamic> json) =>
      PayrollRunSheetItem(
        id: json['id'] ?? 0,
        name: json['name'] ?? '',
        role: json['role'] ?? '',
        baseRate: json['base_rate']?.toString() ?? '0.00',
        salaryFrequency: json['salary_frequency'] ?? 'Daily',
        presentDays: (json['present_days'] ?? 0).toDouble(),
        absentDays: (json['absent_days'] ?? 0).toDouble(),
        halfDays: json['half_days'] ?? 0,
        totalWorked: (json['present_days'] ?? 0).toDouble(),
        advance: json['advance']?.toString() ?? '0.00',
        gross: json['gross']?.toString() ?? '0.00',
        netPay: json['net_pay']?.toString() ?? '0.00',
        alreadyPaid: json['already_paid'] ?? false,
        isSuspended: json['is_suspended'] ?? false,
      );

  double get baseRateDouble => double.tryParse(baseRate) ?? 0.0;
  double get advanceDouble => double.tryParse(advance) ?? 0.0;
  double get grossDouble => double.tryParse(gross) ?? 0.0;
  double get netPayDouble => double.tryParse(netPay) ?? 0.0;
}

class PayrollRunSheetResponse {
  final String month;
  final List<PayrollRunSheetItem> sheet;

  PayrollRunSheetResponse({required this.month, required this.sheet});

  factory PayrollRunSheetResponse.fromJson(Map<String, dynamic> json) =>
      PayrollRunSheetResponse(
        month: json['month'] ?? '',
        sheet:
            (json['sheet'] as List<dynamic>?)
                ?.map((x) => PayrollRunSheetItem.fromJson(x))
                .toList() ??
            [],
      );
}

class PendingPayoutRecord {
  final int id;
  final String date;
  final String status;
  final double daysValue;
  final double earned;

  const PendingPayoutRecord({
    required this.id,
    required this.date,
    required this.status,
    required this.daysValue,
    required this.earned,
  });

  factory PendingPayoutRecord.fromJson(Map<String, dynamic> json) =>
      PendingPayoutRecord(
        id: json['id'] ?? 0,
        date: json['date']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
        daysValue: _parsePayrollDecimal(
          json['days_value'],
          fieldName: 'days_value',
        ),
        earned: _parsePayrollDecimal(json['earned'], fieldName: 'earned'),
      );
}

class PendingPayoutResponse {
  final double totalAmount;
  final List<PendingPayoutRecord> records;

  const PendingPayoutResponse({
    required this.totalAmount,
    required this.records,
  });

  factory PendingPayoutResponse.fromJson(Map<String, dynamic> json) =>
      PendingPayoutResponse(
        totalAmount: _parsePayrollDecimal(
          json['pending_payout_amount'],
          fieldName: 'pending_payout_amount',
        ),
        records:
            (json['pending_payouts'] as List<dynamic>?)
                ?.map(
                  (record) => PendingPayoutRecord.fromJson(
                    record as Map<String, dynamic>,
                  ),
                )
                .toList() ??
            [],
      );
}

class PayrollListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<PayrollRecord> results;

  PayrollListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory PayrollListResponse.fromJson(Map<String, dynamic> json) =>
      PayrollListResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results:
            (json['results'] as List<dynamic>?)
                ?.map((x) => PayrollRecord.fromJson(x))
                .toList() ??
            [],
      );
}
