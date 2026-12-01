import 'employee_controller.dart';

class MonthlyLedgerController extends EmployeeController {
  @override
  void onInit() {
    super.onInit();
    showCalendarView.value = true;
    fetchStaff();
    loadAttendanceGrid();
  }
}
