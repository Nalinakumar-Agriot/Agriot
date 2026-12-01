class TradeSalesTransactionListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<TradeSalesTransaction> results;

  TradeSalesTransactionListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  bool get hasNext => next != null;

  factory TradeSalesTransactionListResponse.fromJson(
          Map<String, dynamic> json) =>
      TradeSalesTransactionListResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results: (json['results'] as List<dynamic>?)
                ?.map((x) => TradeSalesTransaction.fromJson(x))
                .toList() ??
            [],
      );
}

class TradeSalesTransaction {
  final int id;
  final String closeDate;
  final String description;
  final String paymentMethod;
  final String category;
  final String categoryColor;
  final String tags;
  final String status;
  final String amount;
  final String createdAt;
  final int farmer;
  final int? farm;
  final int? vendor;
  final String? farmName;
  final String? buyerName;
  final String? quantity;
  final String? unit;
  final double? paidAmount;
  final double? balanceDue;

  TradeSalesTransaction({
    required this.id,
    required this.closeDate,
    required this.description,
    required this.paymentMethod,
    required this.category,
    required this.categoryColor,
    required this.tags,
    required this.status,
    required this.amount,
    required this.createdAt,
    required this.farmer,
    this.farm,
    this.vendor,
    this.farmName,
    this.buyerName,
    this.quantity,
    this.unit,
    this.paidAmount,
    this.balanceDue,
  });

  double get amountValue => double.tryParse(amount) ?? 0;
  bool get isOutflow => amountValue < 0;
  String get formattedAmount => '₹${amountValue.abs().toStringAsFixed(2)}';

  // ── Website parity (financials_sales.html table cells) ────────────────
  double? get paidValue => paidAmount;
  double? get balanceValue => balanceDue;

  /// Buyer / Customer cell: description + payment method fallback.
  String get buyerLabel => description;
  String get paymentMethodLabel =>
      paymentMethod.isNotEmpty ? paymentMethod : 'Bank Transfer';

  /// Farm Land cell — template falls back to 'General Farm'.
  String get farmLabel =>
      (farmName != null && farmName!.isNotEmpty) ? farmName! : 'General Farm';

  /// Crop / Variety badge — template defaults to 'Harvest Trade'.
  String get cropLabel => category.isNotEmpty ? category : 'Harvest Trade';

  /// Status badge — template defaults to 'Received'.
  String get statusLabel => status.isNotEmpty ? status : 'Received';
  bool get isReceived => statusLabel == 'Received';

  /// Amount cell sub-lines, mirroring financials_sales.html.
  /// Partial → "Paid: ₹x • Due: ₹y"; Pending/Unpaid → "Due: ₹amount".
  bool get showPaidDue =>
      (statusLabel == 'Partial' && (balanceValue ?? 0) > 0);
  bool get showDueOnly =>
      !showPaidDue &&
      (statusLabel == 'Pending' ||
          statusLabel == 'Unpaid' ||
          (balanceValue ?? 0) > 0);
  double get dueAmount => statusLabel == 'Partial'
      ? (balanceValue ?? 0)
      : ((balanceValue ?? 0) > 0 ? balanceValue! : amountValue.abs());
  double get paidOrAmount => paidValue ?? amountValue.abs();

  double get gstAmount {
    final match = RegExp(r'GST:\s*[\d.]+%\s*\(₹([\d.]+)\)').firstMatch(tags);
    return match != null ? (double.tryParse(match.group(1) ?? '0') ?? 0) : 0;
  }

  double get discountAmount {
    final match = RegExp(r'Discount:\s*(?:[\d.]+%|₹([\d.]+))').firstMatch(tags);
    if (match == null) return 0;
    return double.tryParse(match.group(1) ?? '0') ?? 0;
  }

  double get commissionAmount {
    final match = RegExp(r'Comm(?:ission)?:\s*(?:[\d.]+%|₹([\d.]+))').firstMatch(tags);
    if (match == null) return 0;
    return double.tryParse(match.group(1) ?? '0') ?? 0;
  }

  double get subtotalValuation {
    final match = RegExp(r'Subtotal:\s*₹([\d.]+)').firstMatch(tags);
    return match != null ? (double.tryParse(match.group(1) ?? '0') ?? 0) : amountValue;
  }

  factory TradeSalesTransaction.fromJson(Map<String, dynamic> json) =>
      TradeSalesTransaction(
        id: json['id'] ?? 0,
        closeDate: json['close_date'] ?? '',
        description: json['description'] ?? '',
        paymentMethod: json['payment_method'] ?? '',
        category: json['category'] ?? '',
        categoryColor: json['category_color'] ?? '#10B981',
        tags: json['tags'] ?? '',
        status: json['status'] ?? '',
        amount: json['amount'] ?? '0',
        createdAt: json['created_at'] ?? '',
        farmer: json['farmer'] ?? 0,
        farm: json['farm'],
        vendor: json['vendor'],
        farmName: json['farm_name'],
        buyerName: json['buyer_name'] ?? json['vendor_name'],
        quantity: json['quantity']?.toString(),
        unit: json['unit'],
        paidAmount: _toDouble(json['paid_amount']),
        balanceDue: _toDouble(json['balance_amount'] ?? json['balance_due']),
      );

  static double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }
}

class TradeSalesSummary {
  final double totalInflow;
  final int inflowCount;
  final double totalOutflow;
  final int outflowCount;
  final double netProfit;
  final double margin;
  final double thisMonthInflow;
  final int thisMonthCount;
  final double outstandingTotal;
  final int outstandingCount;
  final List<Map<String, dynamic>> categories;
  final List<Map<String, dynamic>> farms;

  TradeSalesSummary({
    required this.totalInflow,
    required this.inflowCount,
    required this.totalOutflow,
    required this.outflowCount,
    required this.netProfit,
    required this.margin,
    required this.thisMonthInflow,
    required this.thisMonthCount,
    required this.outstandingTotal,
    required this.outstandingCount,
    required this.categories,
    required this.farms,
  });

  factory TradeSalesSummary.fromJson(Map<String, dynamic> json) => TradeSalesSummary(
    totalInflow: double.tryParse(json['total_inflow']?.toString() ?? '0') ?? 0,
    inflowCount: json['inflow_count'] ?? 0,
    totalOutflow: double.tryParse(json['total_outflow']?.toString() ?? '0') ?? 0,
    outflowCount: json['outflow_count'] ?? 0,
    netProfit: double.tryParse(json['net_profit']?.toString() ?? '0') ?? 0,
    margin: double.tryParse(json['margin']?.toString() ?? '0') ?? 0,
    thisMonthInflow: double.tryParse(json['this_month_inflow']?.toString() ?? '0') ?? 0,
    thisMonthCount: json['this_month_inflow_count'] ?? json['this_month_count'] ?? 0,
    outstandingTotal: double.tryParse(json['outstanding_total']?.toString() ?? '0') ?? 0,
    outstandingCount: json['outstanding_count'] ?? 0,
    categories: (json['categories'] as List<dynamic>?)
            ?.map((e) => Map<String, dynamic>.from(e))
            .toList() ??
        [],
    farms: (json['farms'] as List<dynamic>?)
            ?.map((e) => Map<String, dynamic>.from(e))
            .toList() ??
        [],
  );
}
