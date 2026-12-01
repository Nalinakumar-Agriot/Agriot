class TradeOutstanding {
  final int id;
  final int? customer;
  final String? customerName;
  final String invoiceNo;
  final String dueDate;
  final double amountTotal;
  final double amountPaid;
  final double balanceDue;
  final String status;
  final String createdAt;

  TradeOutstanding({
    required this.id,
    this.customer,
    this.customerName,
    required this.invoiceNo,
    required this.dueDate,
    required this.amountTotal,
    required this.amountPaid,
    required this.balanceDue,
    required this.status,
    required this.createdAt,
  });

  factory TradeOutstanding.fromJson(Map<String, dynamic> json) =>
      TradeOutstanding(
        id: json['id'] ?? 0,
        customer: json['customer'],
        customerName: json['customer_name'],
        invoiceNo: json['invoice_no'] ?? '',
        dueDate: json['due_date'] ?? '',
        amountTotal: double.tryParse(json['amount_total']?.toString() ?? '0') ?? 0,
        amountPaid: double.tryParse(json['amount_paid']?.toString() ?? '0') ?? 0,
        balanceDue: double.tryParse(json['balance_due']?.toString() ?? '0') ?? 0,
        status: json['status'] ?? '',
        createdAt: json['created_at'] ?? '',
      );
}

class TradeOutstandingListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<TradeOutstanding> results;

  TradeOutstandingListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  bool get hasMore => next != null;

  factory TradeOutstandingListResponse.fromJson(Map<String, dynamic> json) =>
      TradeOutstandingListResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results: (json['results'] as List<dynamic>?)
                ?.map((x) => TradeOutstanding.fromJson(x))
                .toList() ??
            [],
      );
}
