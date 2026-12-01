import 'package:intl/intl.dart';

class Package {
  final int id;
  final String name;
  final double price;
  final double quarterlyPrice;
  final double yearlyPrice;
  final bool isActive;
  final bool isActiveMonthly;
  final bool isActiveQuarterly;
  final bool isActiveYearly;
  final String myLand;
  final String myCrop;
  final String myUsers;
  final String maxAcreSupport;
  final String description;
  final List<String> modules;
  final List<String> features;
  final Map<String, Map<String, dynamic>> cycleQuotes;

  Package({
    required this.id,
    required this.name,
    required this.price,
    required this.quarterlyPrice,
    required this.yearlyPrice,
    this.isActive = true,
    this.isActiveMonthly = true,
    this.isActiveQuarterly = true,
    this.isActiveYearly = true,
    required this.myLand,
    required this.myCrop,
    required this.myUsers,
    required this.maxAcreSupport,
    required this.description,
    required this.modules,
    required this.features,
    this.cycleQuotes = const {},
  });

  factory Package.fromJson(Map<String, dynamic> json) {
    final price = double.tryParse(json['price']?.toString() ?? '') ?? 0;
    final rawQuotes = json['cycle_quotes'];
    final cycleQuotes = <String, Map<String, dynamic>>{};
    if (rawQuotes is Map) {
      for (final entry in rawQuotes.entries) {
        if (entry.value is Map) {
          cycleQuotes[entry.key.toString()] = Map<String, dynamic>.from(
            entry.value as Map,
          );
        }
      }
    }

    return Package(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name']?.toString() ?? '',
      price: price,
      quarterlyPrice:
          double.tryParse(json['price_quarterly']?.toString() ?? '') ??
          price * 3,
      yearlyPrice:
          double.tryParse(json['price_yearly']?.toString() ?? '') ?? price * 12,
      isActive: json['is_active'] as bool? ?? true,
      isActiveMonthly: json['is_active_monthly'] as bool? ?? true,
      isActiveQuarterly: json['is_active_quarterly'] as bool? ?? true,
      isActiveYearly: json['is_active_yearly'] as bool? ?? true,
      myLand: json['my_land']?.toString() ?? '',
      myCrop: json['my_crop']?.toString() ?? '',
      myUsers: json['my_users']?.toString() ?? '',
      maxAcreSupport: json['max_acre_support']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      modules: json['modules'] != null ? List<String>.from(json['modules']) : [],
      features:
          json['features'] != null ? List<String>.from(json['features']) : [],
      cycleQuotes: cycleQuotes,
    );
  }

  double priceForCycle(String cycle) {
    final quotePrice = cycleQuotes[cycle]?['price'];
    final parsedQuotePrice =
        double.tryParse(quotePrice?.toString() ?? '') ?? double.nan;
    if (parsedQuotePrice.isFinite) return parsedQuotePrice;
    return switch (cycle) {
      'quarterly' => quarterlyPrice,
      'yearly' => yearlyPrice,
      _ => price,
    };
  }

  bool isCycleActive(String cycle) {
    final quoteActive = cycleQuotes[cycle]?['is_cycle_active'];
    if (quoteActive is bool) return isActive && quoteActive;
    return isActive &&
        switch (cycle) {
          'quarterly' => isActiveQuarterly,
          'yearly' => isActiveYearly,
          _ => isActiveMonthly,
        };
  }

  Map<String, dynamic> quoteForCycle(String cycle) =>
      cycleQuotes[cycle] ?? const {};

  String get formattedPrice {
    final formatter = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    return formatter.format(price);
  }

  String formattedPriceForCycle(String cycle) {
    final formatter = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    return formatter.format(priceForCycle(cycle));
  }
}
