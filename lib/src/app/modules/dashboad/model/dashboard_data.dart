class DashboardData {
  // Hero section
  final double totalBusinessValue;
  final double netProfit;
  final double inventoryValue;
  final double receivables;
  final double payables;

  // Top KPIs
  final int totalFarms;
  final double totalAcres;
  final double usedAcres;
  final double? packageAcreLimit;
  final int activeCrops;
  final int harvestedCrops;
  final int pendingTasks;
  final int completedTasks;
  final int totalTasks;
  final int totalStaff;
  final int presentToday;

  // Agronomy - Farm Status
  final double farmHealthScore;
  final int healthyFarmsCount;
  final int needsAttentionFarmsCount;
  final int criticalFarmsCount;

  // Operations KPIs
  final double totalSales;
  final double totalExpenses;
  final int inProgressTasks;
  final double attendancePct;

  // Operations - Inventory
  final double totalStockValue;
  final int lowStockCount;
  final int fleetOperationalCount;
  final int fleetTotalCount;
  final int fleetMaintenanceCount;
  final int toolsCount;

  // Workforce
  final int activeStaff;
  final int suspendedStaff;
  final int absentToday;
  final int overdueInvoicesCount;

  // Financials
  final double monthlyPayrollTotal;
  final double payrollPaid;
  final double payrollPending;
  final int leaveToday;
  final double leavePct;
  final double absentPct;

  // Lists
  final List<DashboardInventoryItem> inventoryItems;
  final List<DashboardFleetItem> fleetItems;
  final List<DashboardRecentOrder> recentOrders;
  final List<DashboardPayrollRole> payrollByRole;
  final List<DashboardMandiPrice> mandiPrices;
  final List<DashboardSalesCategory> salesCategories;
  final List<DashboardTaskCategory> taskCategories;

  // New fields matching website dashboard
  final List<DashboardExpenseCategory> expenseCategories;
  final List<DashboardRevenueCrop> revenueByCrop;
  final List<DashboardExpenseBreakdown> expenseBreakdown;
  final DashboardSubscription? subscription;
  final DashboardWeather weather;
  final double avgSoilPh;
  final List<DashboardCropHealthChip> cropHealthChips;
  final List<String> mandiCropsList;
  final List<String> mandiMarketsList;
  final Map<String, dynamic> cropBaseRates;

  DashboardData({
    this.totalBusinessValue = 0,
    this.netProfit = 0,
    this.inventoryValue = 0,
    this.receivables = 0,
    this.payables = 0,
    this.totalFarms = 0,
    this.totalAcres = 0,
    this.usedAcres = 0,
    this.packageAcreLimit,
    this.activeCrops = 0,
    this.harvestedCrops = 0,
    this.pendingTasks = 0,
    this.completedTasks = 0,
    this.totalTasks = 0,
    this.totalStaff = 0,
    this.presentToday = 0,
    this.farmHealthScore = 0,
    this.healthyFarmsCount = 0,
    this.needsAttentionFarmsCount = 0,
    this.criticalFarmsCount = 0,
    this.totalSales = 0,
    this.totalExpenses = 0,
    this.inProgressTasks = 0,
    this.attendancePct = 0,
    this.totalStockValue = 0,
    this.lowStockCount = 0,
    this.fleetOperationalCount = 0,
    this.fleetTotalCount = 0,
    this.fleetMaintenanceCount = 0,
    this.toolsCount = 0,
    this.activeStaff = 0,
    this.suspendedStaff = 0,
    this.absentToday = 0,
    this.overdueInvoicesCount = 0,
    this.monthlyPayrollTotal = 0,
    this.payrollPaid = 0,
    this.payrollPending = 0,
    this.leaveToday = 0,
    this.leavePct = 0,
    this.absentPct = 0,
    this.inventoryItems = const [],
    this.fleetItems = const [],
    this.recentOrders = const [],
    this.payrollByRole = const [],
    this.mandiPrices = const [],
    this.salesCategories = const [],
    this.taskCategories = const [],
    this.expenseCategories = const [],
    this.revenueByCrop = const [],
    this.expenseBreakdown = const [],
    this.subscription,
    this.weather = const DashboardWeather(),
    this.avgSoilPh = 0,
    this.cropHealthChips = const [],
    this.mandiCropsList = const [],
    this.mandiMarketsList = const [],
    this.cropBaseRates = const {},
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) => DashboardData(
    totalBusinessValue: (json['total_business_value'] ?? 0).toDouble(),
    netProfit: (json['net_profit'] ?? 0).toDouble(),
    inventoryValue: (json['inventory_value'] ?? 0).toDouble(),
    receivables: (json['receivables'] ?? 0).toDouble(),
    payables: (json['payables'] ?? 0).toDouble(),
    totalFarms: json['total_farms'] ?? 0,
    totalAcres: (json['total_acres'] ?? 0).toDouble(),
    usedAcres: (json['used_acres'] ?? json['total_acres'] ?? 0).toDouble(),
    packageAcreLimit: json['package_acre_limit'] == null
        ? null
        : (json['package_acre_limit'] as num).toDouble(),
    activeCrops: json['active_crops'] ?? 0,
    harvestedCrops: json['harvested_crops'] ?? 0,
    pendingTasks: json['pending_tasks'] ?? 0,
    completedTasks: json['completed_tasks'] ?? 0,
    totalTasks: json['total_tasks'] ?? 0,
    totalStaff: json['total_staff'] ?? 0,
    presentToday: json['present_today'] ?? 0,
    farmHealthScore: (json['farm_health_score'] ?? 0).toDouble(),
    healthyFarmsCount: json['healthy_farms_count'] ?? 0,
    needsAttentionFarmsCount: json['needs_attention_farms_count'] ?? 0,
    criticalFarmsCount: json['critical_farms_count'] ?? 0,
    totalSales: (json['total_sales'] ?? 0).toDouble(),
    totalExpenses: (json['total_expenses'] ?? 0).toDouble(),
    inProgressTasks: json['in_progress_tasks'] ?? 0,
    attendancePct: (json['attendance_pct'] ?? 0).toDouble(),
    totalStockValue: (json['total_stock_value'] ?? 0).toDouble(),
    lowStockCount: json['low_stock_count'] ?? 0,
    fleetOperationalCount: json['fleet_operational_count'] ?? 0,
    fleetTotalCount: json['fleet_total_count'] ?? 0,
    fleetMaintenanceCount: json['fleet_maintenance_count'] ?? 0,
    toolsCount: json['tools_count'] ?? 0,
    activeStaff: json['active_staff'] ?? 0,
    suspendedStaff: json['suspended_staff'] ?? 0,
    absentToday: json['absent_today'] ?? 0,
    overdueInvoicesCount: json['overdue_invoices_count'] ?? 0,
    monthlyPayrollTotal: (json['monthly_payroll_total'] ?? 0).toDouble(),
    payrollPaid: (json['payroll_paid'] ?? 0).toDouble(),
    payrollPending: (json['payroll_pending'] ?? 0).toDouble(),
    leaveToday: json['leave_today'] ?? 0,
    leavePct: (json['leave_pct'] ?? 0).toDouble(),
    absentPct: (json['absent_pct'] ?? 0).toDouble(),
    inventoryItems: (json['inventory_items'] as List? ?? [])
        .map((e) => DashboardInventoryItem.fromJson(e))
        .toList(),
    fleetItems: (json['fleet_items'] as List? ?? [])
        .map((e) => DashboardFleetItem.fromJson(e))
        .toList(),
    recentOrders: (json['recent_orders'] as List? ?? [])
        .map((e) => DashboardRecentOrder.fromJson(e))
        .toList(),
    payrollByRole: (json['payroll_by_role'] as List? ?? [])
        .map((e) => DashboardPayrollRole.fromJson(e))
        .toList(),
    mandiPrices: (json['mandi_prices'] as List? ?? [])
        .map((e) => DashboardMandiPrice.fromJson(e))
        .toList(),
    salesCategories: (json['sales_categories'] as List? ?? [])
        .map((e) => DashboardSalesCategory.fromJson(e))
        .toList(),
    taskCategories: (json['task_categories'] as List? ?? [])
        .map((e) => DashboardTaskCategory.fromJson(e))
        .toList(),
    expenseCategories: (json['expense_categories'] as List? ?? [])
        .map((e) => DashboardExpenseCategory.fromJson(e))
        .toList(),
    revenueByCrop: (json['revenue_by_crop'] as List? ?? [])
        .map((e) => DashboardRevenueCrop.fromJson(e))
        .toList(),
    expenseBreakdown: (json['expense_breakdown'] as List? ?? [])
        .map((e) => DashboardExpenseBreakdown.fromJson(e))
        .toList(),
    subscription: json['subscription'] != null
        ? DashboardSubscription.fromJson(json['subscription'])
        : null,
    weather: json['weather'] != null
        ? DashboardWeather.fromJson(json['weather'])
        : const DashboardWeather(),
    avgSoilPh: (json['avg_soil_ph'] ?? 0).toDouble(),
    cropHealthChips: (json['crop_health_chips'] as List? ?? [])
        .map((e) => DashboardCropHealthChip.fromJson(e))
        .toList(),
    mandiCropsList: (json['mandi_crops_list'] as List? ?? []).cast<String>(),
    mandiMarketsList: (json['mandi_markets_list'] as List? ?? []).cast<String>(),
    cropBaseRates: Map<String, dynamic>.from(json['crop_base_rates'] ?? {}),
  );
}

class DashboardInventoryItem {
  final String name;
  final String category;
  final double quantity;
  final String unit;
  final double? totalValue;
  final bool isLow;
  final double stockPct;

  DashboardInventoryItem({
    required this.name,
    required this.category,
    this.quantity = 0,
    this.unit = '',
    this.totalValue,
    this.isLow = false,
    this.stockPct = 0,
  });

  factory DashboardInventoryItem.fromJson(Map<String, dynamic> json) =>
      DashboardInventoryItem(
        name: json['name'] ?? '',
        category: json['category'] ?? '',
        quantity: (json['quantity'] ?? 0).toDouble(),
        unit: json['unit'] ?? '',
        totalValue: json['total_value']?.toDouble(),
        isLow: json['is_low'] ?? false,
        stockPct: (json['stock_pct'] ?? 0).toDouble(),
      );
}

class DashboardFleetItem {
  final String name;
  final String category;
  final String plate;
  final String location;
  final String statusLabel;
  final String badgeClass;
  final String lastInspected;

  DashboardFleetItem({
    required this.name,
    this.category = '',
    this.plate = '',
    this.location = '',
    this.statusLabel = '',
    this.badgeClass = 'ok',
    this.lastInspected = '',
  });

  factory DashboardFleetItem.fromJson(Map<String, dynamic> json) =>
      DashboardFleetItem(
        name: json['name'] ?? '',
        category: json['category'] ?? '',
        plate: json['plate'] ?? '',
        location: json['location'] ?? '',
        statusLabel: json['status_label'] ?? '',
        badgeClass: json['badge_class'] ?? 'ok',
        lastInspected: json['last_inspected'] ?? '',
      );
}

class DashboardRecentOrder {
  final String title;
  final String buyer;
  final String amountFmt;
  final String status;
  final String badgeClass;

  DashboardRecentOrder({
    required this.title,
    this.buyer = '',
    this.amountFmt = '',
    this.status = '',
    this.badgeClass = 'ok',
  });

  factory DashboardRecentOrder.fromJson(Map<String, dynamic> json) =>
      DashboardRecentOrder(
        title: json['title'] ?? '',
        buyer: json['buyer'] ?? '',
        amountFmt: json['amount_fmt'] ?? '',
        status: json['status'] ?? '',
        badgeClass: json['badge_class'] ?? 'ok',
      );
}

class DashboardPayrollRole {
  final String roleName;
  final int workerCount;
  final int presentCount;
  final String totalFmt;
  final String dailyRate;

  DashboardPayrollRole({
    required this.roleName,
    this.workerCount = 0,
    this.presentCount = 0,
    this.totalFmt = '',
    this.dailyRate = '',
  });

  factory DashboardPayrollRole.fromJson(Map<String, dynamic> json) =>
      DashboardPayrollRole(
        roleName: json['role_name'] ?? '',
        workerCount: json['worker_count'] ?? 0,
        presentCount: json['present_count'] ?? 0,
        totalFmt: json['total_fmt'] ?? '',
        dailyRate: json['daily_rate'] ?? '',
      );
}

class DashboardMandiPrice {
  final String name;
  final String crop;
  final double amount;
  final String unit;

  DashboardMandiPrice({
    required this.name,
    this.crop = '',
    this.amount = 0,
    this.unit = '₹/Quintal',
  });

  factory DashboardMandiPrice.fromJson(Map<String, dynamic> json) =>
      DashboardMandiPrice(
        name: json['name'] ?? '',
        crop: json['crop'] ?? '',
        amount: (json['amount'] ?? 0).toDouble(),
        unit: json['unit'] ?? '₹/Quintal',
      );
}

class DashboardSalesCategory {
  final String name;
  final double amount;
  final double pct;

  DashboardSalesCategory({
    required this.name,
    this.amount = 0,
    this.pct = 0,
  });

  factory DashboardSalesCategory.fromJson(Map<String, dynamic> json) =>
      DashboardSalesCategory(
        name: json['name'] ?? '',
        amount: (json['amount'] ?? 0).toDouble(),
        pct: (json['pct'] ?? 0).toDouble(),
      );
}

class DashboardTaskCategory {
  final String name;
  final int count;
  final double pct;

  DashboardTaskCategory({
    required this.name,
    this.count = 0,
    this.pct = 0,
  });

  factory DashboardTaskCategory.fromJson(Map<String, dynamic> json) =>
      DashboardTaskCategory(
        name: json['name'] ?? '',
        count: json['count'] ?? 0,
        pct: (json['pct'] ?? 0).toDouble(),
      );
}

class DashboardExpenseCategory {
  final String name;
  final double amount;
  final double pct;

  DashboardExpenseCategory({
    required this.name,
    this.amount = 0,
    this.pct = 0,
  });

  factory DashboardExpenseCategory.fromJson(Map<String, dynamic> json) =>
      DashboardExpenseCategory(
        name: json['name'] ?? '',
        amount: (json['amount'] ?? 0).toDouble(),
        pct: (json['pct'] ?? 0).toDouble(),
      );
}

class DashboardRevenueCrop {
  final String label;
  final String amountFmt;
  final double pct;

  DashboardRevenueCrop({
    required this.label,
    this.amountFmt = '',
    this.pct = 0,
  });

  factory DashboardRevenueCrop.fromJson(Map<String, dynamic> json) =>
      DashboardRevenueCrop(
        label: json['label'] ?? '',
        amountFmt: json['amount_fmt'] ?? '',
        pct: (json['pct'] ?? 0).toDouble(),
      );
}

class DashboardExpenseBreakdown {
  final String label;
  final String amountFmt;
  final double pct;
  final String color;

  DashboardExpenseBreakdown({
    required this.label,
    this.amountFmt = '',
    this.pct = 0,
    this.color = '#EF4444',
  });

  factory DashboardExpenseBreakdown.fromJson(Map<String, dynamic> json) =>
      DashboardExpenseBreakdown(
        label: json['label'] ?? '',
        amountFmt: json['amount_fmt'] ?? '',
        pct: (json['pct'] ?? 0).toDouble(),
        color: json['color'] ?? '#EF4444',
      );
}

class DashboardSubscription {
  final String planName;
  final double planPrice;
  final String planPriceFmt;
  final String renewsOn;
  final int daysLeft;
  final bool autoRenew;

  DashboardSubscription({
    required this.planName,
    this.planPrice = 0,
    this.planPriceFmt = '',
    this.renewsOn = '',
    this.daysLeft = 0,
    this.autoRenew = true,
  });

  factory DashboardSubscription.fromJson(Map<String, dynamic> json) =>
      DashboardSubscription(
        planName: json['plan_name'] ?? '',
        planPrice: (json['plan_price'] ?? 0).toDouble(),
        planPriceFmt: json['plan_price_fmt'] ?? '',
        renewsOn: json['renews_on'] ?? '',
        daysLeft: json['days_left'] ?? 0,
        autoRenew: json['auto_renew'] ?? true,
      );
}

class DashboardWeather {
  final DashboardCurrentWeather current;
  final List<DashboardForecastDay> forecast;

  const DashboardWeather({
    this.current = const DashboardCurrentWeather(),
    this.forecast = const [],
  });

  factory DashboardWeather.fromJson(Map<String, dynamic> json) =>
      DashboardWeather(
        current: json['current'] != null
            ? DashboardCurrentWeather.fromJson(json['current'])
            : const DashboardCurrentWeather(),
        forecast: (json['forecast'] as List? ?? [])
            .map((e) => DashboardForecastDay.fromJson(e))
            .toList(),
      );
}

class DashboardCurrentWeather {
  final String location;
  final double temp;
  final String condition;
  final double feelsLike;
  final int humidity;
  final int windSpeed;
  final int rainChance;
  final int uvIndex;
  final String iconClass;

  const DashboardCurrentWeather({
    this.location = '',
    this.temp = 0,
    this.condition = '',
    this.feelsLike = 0,
    this.humidity = 0,
    this.windSpeed = 0,
    this.rainChance = 0,
    this.uvIndex = 0,
    this.iconClass = '',
  });

  factory DashboardCurrentWeather.fromJson(Map<String, dynamic> json) =>
      DashboardCurrentWeather(
        location: json['location'] ?? '',
        temp: (json['temp'] ?? 0).toDouble(),
        condition: json['condition'] ?? '',
        feelsLike: (json['feels_like'] ?? 0).toDouble(),
        humidity: json['humidity'] ?? 0,
        windSpeed: json['wind_speed'] ?? 0,
        rainChance: json['rain_chance'] ?? 0,
        uvIndex: json['uv_index'] ?? 0,
        iconClass: json['icon_class'] ?? '',
      );
}

class DashboardForecastDay {
  final String label;
  final String date;
  final String fullDate;
  final String condition;
  final String iconClass;
  final double tempHigh;
  final double tempLow;
  final double feelsLike;
  final int rainChance;
  final int humidity;
  final int windSpeed;
  final int uvIndex;

  DashboardForecastDay({
    this.label = '',
    this.date = '',
    this.fullDate = '',
    this.condition = '',
    this.iconClass = '',
    this.tempHigh = 0,
    this.tempLow = 0,
    this.feelsLike = 0,
    this.rainChance = 0,
    this.humidity = 0,
    this.windSpeed = 0,
    this.uvIndex = 0,
  });

  factory DashboardForecastDay.fromJson(Map<String, dynamic> json) =>
      DashboardForecastDay(
        label: json['label'] ?? '',
        date: json['date'] ?? '',
        fullDate: json['full_date'] ?? '',
        condition: json['condition'] ?? '',
        iconClass: json['icon_class'] ?? '',
        tempHigh: (json['temp_high'] ?? 0).toDouble(),
        tempLow: (json['temp_low'] ?? 0).toDouble(),
        feelsLike: (json['feels_like'] ?? 0).toDouble(),
        rainChance: json['rain_chance'] ?? 0,
        humidity: json['humidity'] ?? 0,
        windSpeed: json['wind_speed'] ?? 0,
        uvIndex: json['uv_index'] ?? 0,
      );
}

class DashboardCropHealthChip {
  final String name;
  final String status;
  final String color;

  DashboardCropHealthChip({
    required this.name,
    this.status = '',
    this.color = 'success',
  });

  factory DashboardCropHealthChip.fromJson(Map<String, dynamic> json) =>
      DashboardCropHealthChip(
        name: json['name'] ?? '',
        status: json['status'] ?? '',
        color: json['color'] ?? 'success',
      );
}
