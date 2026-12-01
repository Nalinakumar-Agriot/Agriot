import 'employee_controller.dart';

class LabourForceController extends EmployeeController {
  @override
  void onInit() {
    super.onInit();
    fetchStaff();
  }
}
