 
import 'package:get/get.dart';
import '../controller/consumption_controller.dart'; 
import '../controller/crop_split_controller.dart';
import '../controller/crew_task_controller.dart';
import '../controller/forming_controller.dart';
import '../controller/manager_add_expense_controller.dart';
import '../controller/land_controller.dart';
import '../controller/land_detail_controller.dart';
import '../controller/location_viewer_controller.dart';
import '../controller/crop_profile_controller.dart';
import '../controller/farm_dashboard_controller.dart'; 
import '../repository/forming_repository.dart';

class FormingBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FormingRepository>(() => FormingRepository());
    Get.lazyPut<FormingController>(() => FormingController());
    Get.lazyPut<LandDetailController>(() => LandDetailController());
  }
}

 
class LandAddBinding implements Bindings {
  @override
  void dependencies() { 
    Get.lazyPut<LandController>(() => LandController());
  }
}

class LocationViewerBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LocationViewerController>(() => LocationViewerController());
  }
}

class CropSplitBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FormingRepository>(() => FormingRepository()); 
    Get.lazyPut<CropSplitController>(() => CropSplitController());
  }
}

class CrewTaskBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FormingRepository>(() => FormingRepository());
    final args = Get.arguments;
    int? taskId;
    int? farmId;
    int? cropId;
    if (args is Map<String, dynamic>) {
      taskId = args['taskId'] as int?;
      farmId = args['farmId'] as int?;
      cropId = (args['cropId'] ?? args['splitId']) as int?;
    } else if (args is int) {
      farmId = args;
    }
    Get.lazyPut<CrewTaskController>(
      () => CrewTaskController(taskId: taskId, farmId: farmId, cropId: cropId),
    );
  }
}

class ManagerAddExpenseBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FormingRepository>(() => FormingRepository());
    Get.lazyPut<ManagerAddExpenseController>(
      () => ManagerAddExpenseController(),
    );
  }
}

class ConsumptionBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FormingRepository>(() => FormingRepository());
    Get.lazyPut<ConsumptionController>(() => ConsumptionController());
  }
}

class FarmProfileBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FormingRepository>(() => FormingRepository());
    Get.lazyPut<LandDetailController>(() => LandDetailController()); 
    Get.lazyPut<CropSplitController>(() => CropSplitController());
  }
}

class CropProfileBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FormingRepository>(() => FormingRepository());
    Get.lazyPut<CropProfileController>(() => CropProfileController());
  }
}

class FarmDashboardBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FormingRepository>(() => FormingRepository());
    Get.lazyPut<FarmDashboardController>(() => FarmDashboardController());
  }
}
 