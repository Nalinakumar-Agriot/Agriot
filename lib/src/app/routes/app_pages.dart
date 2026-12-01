import 'package:argiot/src/app/modules/auth/view/screens/walkthrough_page.dart';

import 'package:argiot/src/app/modules/map_view/bindings/land_map_view_binding.dart';
import 'package:argiot/src/app/modules/profile/views/screens/profile_edit_view.dart';
import 'package:argiot/src/app/modules/profile/views/screens/login_profile_selection_view.dart';
import 'package:argiot/src/app/modules/auth/view/screens/login_page.dart';

import 'package:argiot/src/app/modules/subscription/view/screens/payment_failed_screen.dart';
import 'package:argiot/src/app/modules/subscription/view/screens/payment_screen.dart';
import 'package:argiot/src/app/modules/subscription/view/screens/payment_success_screen.dart';
import 'package:argiot/src/app/modules/auth/view/screens/splash_screen.dart';
import 'package:argiot/src/app/modules/home/views/screens/home.dart';
import 'package:argiot/src/app/modules/forming/view/screen/landi_add_page.dart';
import 'package:argiot/src/app/modules/subscription/view/screens/subscription_history_screen.dart';
import 'package:argiot/src/app/modules/subscription/view/screens/subscription_plans_screen.dart';
import 'package:argiot/src/app/modules/subscription/view/screens/subscription_usage_screen.dart';
import 'package:get/get.dart';

import '../modules/forming/view/screen/farm_profile_screen.dart';
import '../modules/market/binding/market_binding.dart';
import '../modules/market/binding/agri_locations_binding.dart';
import '../modules/smart_farming_guide/view/screens/guideline_detail_view.dart';
import '../modules/smart_farming_guide/view/screens/smart_farming_guide_view.dart';
import '../modules/expense/bindings/expense_binding.dart';
import '../modules/expense/view/screens/add_expense_view.dart';
import '../modules/expense/view/screens/expense_detail_view.dart';
import '../modules/sales/view/screens/add_sales_view.dart';
import '../modules/sales/view/screens/sales_detail_view.dart';
import '../modules/sales/bindings/sales_binding.dart';
import '../modules/task_management/view/screens/task_detail_view.dart';
import '../modules/task_management/view/screens/add_task_view.dart';
import '../modules/forming/view/screen/add_activity_view.dart';
import '../modules/task_management/bindings/task_management_binding.dart';
import '../modules/market/view/screens/market_prices_view.dart';
import '../modules/market/view/screens/trading_mandis_view.dart';
import '../modules/market/view/screens/schedule_tracker_view.dart';
import '../modules/market/view/screens/agri_locations_view.dart';
import '../modules/market/view/screens/create_agri_location_screen.dart';
import '../modules/market/view/screens/on_demand_labour_view.dart';
import '../modules/market/view/screens/worker_form_view.dart';
import '../modules/market/binding/worker_form_binding.dart';
import '../modules/market/view/screens/machinery_rentals_view.dart';

import '../modules/smart_farm/views/screen/smart_farm_view.dart';
import '../modules/smart_farm/bindings/smart_farm_binding.dart';
import '../modules/map_view/view/screens/land_map_view.dart';
import '../modules/auth/view/screens/otp_page.dart';
import '../modules/forming/view/screen/location_viewer_view.dart';
import '../modules/forming/view/screen/create_crop_split_screen.dart';
import '../modules/forming/view/screen/add_crew_task_screen.dart';
import '../modules/forming/view/screen/add_consumption_screen.dart';
import '../modules/forming/view/screen/manager_add_expense_screen.dart';
import '../modules/forming/view/screen/crop_profile_screen.dart';
import '../modules/notification/view/screen/notification_view.dart';
import '../modules/profile/views/screens/profile_view.dart';
import '../modules/auth/view/screens/registration_page.dart';
import 'app_routes.dart';
import 'subscription_route_guard.dart';

import '../modules/auth/bindings/auth_binding.dart';
import '../modules/forming/bindings/forming_binding.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/notification/bindings/notification_binding.dart';
import '../modules/profile/bindings/profile_binding.dart';
import '../modules/subscription/bindings/subscription_binding.dart';

import '../modules/manager/binding/employee_binding.dart';
import '../modules/manager/binding/labour_force_binding.dart';
import '../modules/manager/binding/monthly_ledger_binding.dart';
import '../modules/manager/view/screens/labour_force_screen.dart';
import '../modules/manager/view/screens/monthly_ledger_screen.dart';
import '../modules/manager/view/screens/payroll_screen.dart';
import '../modules/manager/view/screens/advance_detail_view.dart';
import '../modules/manager/view/screens/advance_edit_view.dart';
import '../modules/inventory/view/screens/inventory_view.dart';
import '../modules/inventory/view/screens/add_stock_record_view.dart';
import '../modules/inventory/bindings/inventory_binding.dart';
import '../modules/trade_sales_ledger/views/screens/sales_view.dart';
import '../modules/trade_sales_ledger/views/screens/customer_view.dart';
import '../modules/trade_sales_ledger/views/screens/customer_detail_view.dart';
import '../modules/trade_sales_ledger/views/screens/customer_form_view.dart';
import '../modules/trade_sales_ledger/bindings/customer_binding.dart';
import '../modules/trade_sales_ledger/bindings/customer_detail_binding.dart';
import '../modules/trade_sales_ledger/bindings/customer_form_binding.dart';
import '../modules/trade_sales_ledger/bindings/trade_sales_binding.dart';
import '../modules/trade_sales_ledger/bindings/outstanding_payment_binding.dart';
import '../modules/trade_sales_ledger/views/screens/outstanding_payment_view.dart';
import '../modules/expense/view/screens/expense_view.dart';
import '../modules/expense/view/screens/vendor_list_view.dart';
import '../modules/expense/view/screens/vendor_detail_view.dart';
import '../modules/expense/view/screens/vendor_form_view.dart';
import '../modules/expense/bindings/vendor_binding.dart';
import '../modules/expense/bindings/vendor_detail_binding.dart';
import '../modules/expense/bindings/vendor_form_binding.dart';
import '../modules/expense/bindings/vendor_outstanding_binding.dart';
import '../modules/expense/view/screens/vendor_outstanding_view.dart';
import '../modules/my_documents/bindings/my_documents_binding.dart';
import '../modules/my_documents/view/screens/my_documents_view.dart';

class AppPages {
  static final routes = [
    // Auth routes
    GetPage(
      name: Routes.splash,
      page: () => const SplashScreen(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: Routes.login,
      page: () => const LoginPage(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.otp,
      page: () => const OtpPage(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.profileSelection,
      page: () => const LoginProfileSelectionView(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: Routes.register,
      page: () => const RegistrationPage(),
      binding: AuthRegistrationBinding(),
    ),
    GetPage(
      name: Routes.walkthrough,
      page: () => const WalkthroughPage(),
      binding: WalkthroughBinding(),
    ),

    // Main app routes
    GetPage(
      name: Routes.home,
      page: () => const Home(),
      binding: HomeBinding(),
      middlewares: [SubscriptionRouteGuard()],
    ),

    // Land management routes
    GetPage(
      name: Routes.addLand,
      page: () => const LandAddPage(),
      binding: LandAddBinding(),
    ),

    // Expenses
    GetPage(
      name: Routes.addExpense,
      page: () => AddExpenseView(),
      binding: AddExpenseBinding(),
    ),
    GetPage(name: Routes.expenseDetails, page: () => const ExpenseDetailView()),
    GetPage(
      name: Routes.newSales,
      page: () => const AddSalesView(),
      binding: AddSalesBinding(),
    ),
    GetPage(
      name: Routes.salesDetails,
      page: () => const SalesDetailView(),
      binding: SalesDetailBinding(),
    ),

    // Task management
    GetPage(
      name: Routes.taskDetail,
      page: () {
        final args = Get.arguments;
        final taskId = args is Map ? (args['taskId'] as int) : args as int;
        return TaskDetailView(taskId: taskId);
      },
      binding: TaskManagementBinding(),
    ),
    GetPage(
      name: Routes.addTask,
      page: () => const AddTaskView(),
      binding: TaskManagementBinding(),
    ),
    GetPage(name: Routes.addActivity, page: () => const AddActivityView()),

    // Forming screens
    GetPage(
      name: Routes.createCropSplit,
      page: () {
        final args = Get.arguments as Map<String, dynamic>;
        return CreateCropSplitScreen(
          farmId: args['farmId'] as int? ?? 0,
          unallocated: (args['unallocated'] as num?)?.toDouble() ?? 0,
          totalArea: (args['totalArea'] as num?)?.toDouble() ?? 0,
          allocated: (args['allocated'] as num?)?.toDouble() ?? 0,
          cropSplitId: args['cropSplitId'] as int?,
        );
      },
      binding: CropSplitBinding(),
    ),
    GetPage(
      name: Routes.addCrewTask,
      page: () {
        final args = Get.arguments;
        if (args is Map<String, dynamic>) {
          return AddCrewTaskScreen(
            farmId: args['farmId'] as int,
            cropId: args['cropId'] as int?,
          );
        }
        return AddCrewTaskScreen(farmId: args as int);
      },
      binding: CrewTaskBinding(),
    ),
    GetPage(
      name: Routes.editCrewTask,
      page: () {
        final args = Get.arguments as Map<String, dynamic>;
        return AddCrewTaskScreen(
          farmId: args['farmId'] as int,
          taskId: args['taskId'] as int,
        );
      },
      binding: CrewTaskBinding(),
    ),
    GetPage(
      name: Routes.managerAddExpense,
      page: () => ManagerAddExpenseScreen(),
      binding: ManagerAddExpenseBinding(),
    ),
    GetPage(
      name: Routes.addConsumption,
      page: () {
        final args = Get.arguments;
        if (args is Map<String, dynamic>) {
          return AddConsumptionScreen(farmId: args['farmId'] as int? ?? 0);
        }
        return AddConsumptionScreen(farmId: args is int ? args : 0);
      },
      binding: ConsumptionBinding(),
    ),

    // Farm Profile & Crop Profile
    GetPage(
      name: Routes.farmProfile,
      page: () => const FarmProfileScreen(),
      binding: FarmProfileBinding(),
    ),
    GetPage(
      name: Routes.cropProfile,
      page: () => const CropProfileScreen(),
      binding: CropProfileBinding(),
    ),

    // Inventory
    GetPage(
      name: Routes.addStockRecord,
      page: () => const AddStockRecordView(),
      binding: InventoryBinding(),
    ),
    GetPage(
      name: Routes.inventory,
      page: () => const InventoryView(),
      binding: InventoryBinding(),
    ),

    // Other feature routes
    GetPage(
      name: Routes.notification,
      page: () => const NotificationView(),
      binding: NotificationBinding(),
    ),
    GetPage(
      name: Routes.locationViewer,
      page: () => const LocationViewerView(),
      binding: LocationViewerBinding(),
    ),

    // Profile routes
    GetPage(
      name: Routes.profile,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: Routes.profileEdit,
      page: () => const ProfileEditView(),
      binding: ProfileEditBinding(),
    ),

    // Subscription routes
    GetPage(
      name: Routes.subscriptionUsage,
      page: () => const SubscriptionUsageScreen(),
      binding: SubscriptionBinding(),
      middlewares: [OwnerOnlySubscriptionGuard()],
    ),
    GetPage(
      name: Routes.subscriptionPlans,
      page: () => const SubscriptionPlansScreen(),
      binding: SubscriptionBinding(),
      middlewares: [OwnerOnlySubscriptionGuard()],
    ),
    GetPage(
      name: Routes.subscriptionPayment,
      page: () => const PaymentScreen(),
      binding: SubscriptionBinding(),
      middlewares: [OwnerOnlySubscriptionGuard()],
    ),
    GetPage(
      name: Routes.paymentSuccess,
      page: () => const PaymentSuccessScreen(),
      middlewares: [OwnerOnlySubscriptionGuard()],
    ),
    GetPage(
      name: Routes.paymentFailed,
      page: () => const PaymentFailedScreen(),
      middlewares: [OwnerOnlySubscriptionGuard()],
    ),
    GetPage(
      name: Routes.subscriptionHistory,
      page: () => const SubscriptionHistoryScreen(),
      binding: SubscriptionBinding(),
      middlewares: [OwnerOnlySubscriptionGuard()],
    ),

    GetPage(
      name: Routes.landMapView,
      page: () => const LandMapView(),
      binding: LandMapViewBinding(),
    ),
    GetPage(
      name: Routes.bot,
      page: () => const SmartFarmView(),
      binding: SmartFarmBinding(),
    ),
    GetPage(
      name: Routes.smartFarmingGuide,
      page: () => SmartFarmingGuideView(),
    ),
    GetPage(
      name: Routes.guidelineDetail,
      page: () => const GuidelineDetailView(),
    ),
    GetPage(
      name: Routes.employeeManager,
      page: () => const LabourForceScreen(),
      binding: LabourForceBinding(),
    ),
    GetPage(
      name: Routes.monthlyLedger,
      page: () => const MonthlyLedgerScreen(),
      binding: MonthlyLedgerBinding(),
    ),
    GetPage(
      name: Routes.payoutlistscreen,
      page: () => const PayrollScreen(),
      binding: EmployeeBinding(),
    ),
    GetPage(name: Routes.advanceDetail, page: () => const AdvanceDetailView()),
    GetPage(name: Routes.advanceEdit, page: () => const AdvanceEditView()),

    // Market & Smart Resources Hub routes
    GetPage(
      name: Routes.marketPrices,
      page: () => const MarketPricesView(),
      binding: MarketBinding(),
    ),
    GetPage(
      name: Routes.tradingMandis,
      page: () => const TradingMandisView(),
      binding: MarketBinding(),
    ),
    GetPage(name: Routes.scheduleTracker, page: () => ScheduleTrackerView()),
    GetPage(
      name: Routes.agriLocations,
      page: () => const AgriLocationsView(),
      binding: AgriLocationsBinding(),
    ),
    GetPage(
      name: Routes.createAgriLocation,
      page: () => const CreateAgriLocationScreen(),
      binding: CreateAgriLocationBinding(),
    ),
    GetPage(name: Routes.onDemandLabour, page: () => OnDemandLabourView()),
    GetPage(
      name: Routes.workerForm,
      page: () => const WorkerFormView(),
      binding: WorkerFormBinding(),
    ),
    GetPage(name: Routes.machineryRentals, page: () => MachineryRentalsView()),

    // Trade Sales Ledger routes
    GetPage(
      name: Routes.tradeSales,
      page: () => const SalesView(),
      binding: TradeSalesBinding(),
    ),
    GetPage(
      name: Routes.tradeCustomer,
      page: () => const CustomerView(),
      binding: CustomerBinding(),
    ),
    GetPage(
      name: Routes.tradeCustomerDetail,
      page: () => const CustomerDetailView(),
      binding: CustomerDetailBinding(),
    ),
    GetPage(
      name: Routes.tradeCustomerAdd,
      page: () => const CustomerFormView(),
      binding: CustomerFormBinding(),
    ),
    GetPage(
      name: Routes.outstandingPayments,
      page: () => const OutstandingPaymentView(),
      binding: OutstandingPaymentBinding(),
    ),
    GetPage(
      name: Routes.vendor,
      page: () => const VendorListView(),
      binding: VendorBinding(),
    ),
    GetPage(
      name: Routes.vendorDetail,
      page: () => const VendorDetailView(),
      binding: VendorDetailBinding(),
    ),
    GetPage(
      name: Routes.vendorAdd,
      page: () => const VendorFormView(),
      binding: VendorFormBinding(),
    ),
    GetPage(
      name: Routes.expenseOutstanding,
      page: () => const VendorOutstandingView(),
      binding: VendorOutstandingBinding(),
    ),
    GetPage(name: Routes.expense, page: () => const ExpenseScreen()),

    // My Documents
    GetPage(
      name: Routes.myDocuments,
      page: () => const MyDocumentsView(),
      binding: MyDocumentsBinding(),
    ),
  ];
}
