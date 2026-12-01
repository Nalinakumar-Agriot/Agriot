class AttendanceItem {
  final int id;
  final String date;
  final String status;
  final bool isPaid;
  final String createdAt;
  final int staff;

  AttendanceItem({
    required this.id,
    required this.date,
    required this.status,
    required this.isPaid,
    required this.createdAt,
    required this.staff,
  });

  factory AttendanceItem.fromJson(Map<String, dynamic> json) => AttendanceItem(
    id: json['id'] ?? 0,
    date: json['date'] ?? '',
    status: json['status'] ?? '-',
    isPaid: json['is_paid'] ?? false,
    createdAt: json['created_at'] ?? '',
    staff: json['staff'] ?? 0,
  );
}

class AttendanceDay {
  final String label;
  final String date;
  final bool isFuture;
  final bool isToday;
  final bool isSunday;

  AttendanceDay({
    required this.label,
    required this.date,
    this.isFuture = false,
    this.isToday = false,
    this.isSunday = false,
  });

  factory AttendanceDay.fromJson(Map<String, dynamic> json) {
    final rawDate = json['date'] ?? json['key'];
    final date = rawDate != null ? DateTime.tryParse(rawDate) : null;
    return AttendanceDay(
      label: json['label'] ?? '',
      date: json['key'] ?? json['date'] ?? '',
      isFuture: json['is_future'] ?? false,
      isSunday: date?.weekday == DateTime.sunday, // 7
      isToday: date != null && _isSameDay(date, DateTime.now()),
    );
  }
  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class AttendanceEntry {
  final int id;
  final String status;
  final String date;
  final bool isPaid;

  AttendanceEntry({
    required this.id,
    required this.status,
    required this.date,
    this.isPaid = false,
  });

  factory AttendanceEntry.fromJson(Map<String, dynamic> json) =>
      AttendanceEntry(
        id: json['id'] ?? 0,
        status: json['status'] ?? '-',
        date: json['date'] ?? '',
        isPaid: json['is_paid'] ?? false,
      );
}

class EmployeeAttendance {
  final int id;
  final String name;
  final String role;
  final String designation;
  final String? joiningDate;
  final bool isSuspended;
  final List<AttendanceEntry> attendance;

  EmployeeAttendance({
    required this.id,
    required this.name,
    required this.role,
    this.designation = '',
    this.joiningDate,
    this.isSuspended = false,
    required this.attendance,
  });

  factory EmployeeAttendance.fromJson(Map<String, dynamic> json) =>
      EmployeeAttendance(
        id: json['id'] ?? 0,
        name: json['name'] ?? '',
        role: json['role'] ?? '',
        designation: json['designation'] ?? '',
        joiningDate: json['date_of_joining']?.toString(),
        isSuspended: json['is_suspended'] ?? json['status']?.toString() == '1',
        attendance:
            (json['attendance'] as List<dynamic>?)
                ?.map((x) => AttendanceEntry.fromJson(x))
                .toList() ??
            [],
      );

  String getStatusForDate(String date) {
    try {
      return attendance.firstWhere((a) => a.date == date).status;
    } catch (_) {
      return '-';
    }
  }
}

class AttendanceGridResponse {
  final String month;
  final int monthNum;
  final int yearNum;
  final List<AttendanceDay> days;
  final List<EmployeeAttendance> employees;

  AttendanceGridResponse({
    required this.month,
    required this.monthNum,
    required this.yearNum,
    required this.days,
    required this.employees,
  });

  factory AttendanceGridResponse.fromJson(Map<String, dynamic> json) =>
      AttendanceGridResponse(
        month: json['month_name'] ?? json['month'] ?? '',
        monthNum: json['month'] ?? DateTime.now().month,
        yearNum: json['year'] ?? DateTime.now().year,
        days:
            (json['days'] as List<dynamic>?)
                ?.map((x) => AttendanceDay.fromJson(x))
                .toList() ??
            [],
        employees:
            (json['employees'] as List<dynamic>?)
                ?.map((x) => EmployeeAttendance.fromJson(x))
                .toList() ??
            [],
      );
}
