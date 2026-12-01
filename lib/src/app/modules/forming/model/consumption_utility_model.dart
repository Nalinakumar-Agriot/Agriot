class ConsumptionUtility {
  final int id;
  final String itemName;
  final String category;
  final double quantity;
  final String unit;
  final double unitPrice;

  ConsumptionUtility({
    required this.id,
    required this.itemName,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
  });

  factory ConsumptionUtility.fromJson(Map<String, dynamic> json) =>
      ConsumptionUtility(
        id: json['id'],
        itemName: json['item_name'] ?? '',
        category: json['category'] ?? '',
        quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
        unit: json['unit'] ?? '',
        unitPrice: (json['unit_price'] ?? 0).toDouble(),
      );
}
