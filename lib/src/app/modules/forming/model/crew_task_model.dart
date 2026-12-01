class CrewTask {
  final int id;
  final String title;
  final String description;
  final String priority;
  final String workTimeline;
  final String status;
  final String createdAt;
  final int farm;
  final String farmName;
  final String? cropName;
  final int? associatedSplit;
  final int? assignedWorker;
  final String? assignedWorkerName;
  final List<int>? assignedWorkers;
  final List<String>? assignedWorkersNames;
  final int? taskCategory;
  final String? taskCategoryName;
  final int? priorityLevel;
  final String? startDate;
  final String? endDate;
  final String? startTime;
  final String? endTime;
  final double? totalHours;
  final double? actualHours;
  final String? taskDate;

  CrewTask({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.workTimeline,
    required this.status,
    required this.createdAt,
    required this.farm,
    this.farmName = '',
    this.cropName,
    this.associatedSplit,
    this.assignedWorker,
    this.assignedWorkerName,
    this.assignedWorkers,
    this.assignedWorkersNames,
    this.taskCategory,
    this.taskCategoryName,
    this.priorityLevel,
    this.startDate,
    this.endDate,
    this.startTime,
    this.endTime,
    this.totalHours,
    this.actualHours,
    this.taskDate,
  });

  factory CrewTask.fromJson(Map<String, dynamic> json) => CrewTask(
    id: json['id'],
    title: json['title'] ?? '',
    description: json['description'] ?? '',
    priority: json['priority'] ?? '',
    workTimeline: json['work_timeline'] ?? '',
    status: json['status'] ?? '',
    createdAt: json['created_at'] ?? '',
    farm: json['farm'] ?? 0,
    farmName: json['farm_name'] ?? '',
    cropName: json['crop_name'],
    associatedSplit: json['associated_split'],
    assignedWorker: json['assigned_worker'],
    assignedWorkerName: json['assigned_worker_name'],
    assignedWorkers: json['assigned_workers'] != null
        ? List<int>.from(json['assigned_workers'])
        : null,
    assignedWorkersNames: json['assigned_workers_names'] != null
        ? List<String>.from(json['assigned_workers_names'])
        : null,
    taskCategory: json['task_category'],
    taskCategoryName: json['task_category_name'],
    priorityLevel: json['priority_level'],
    startDate: json['start_date'],
    endDate: json['end_date'],
    startTime: json['start_time'],
    endTime: json['end_time'],
   totalHours: json['total_hours'] != null
    ? double.tryParse(json['total_hours'].toString())
    : null,
    actualHours:  json['actual_hours'] != null
    ? double.tryParse(json['actual_hours'].toString())
    : null,
     
    taskDate: json['task_date'],
  );
}

class CrewTaskListResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<CrewTask> results;

  CrewTaskListResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  bool get hasMore => next != null;

  factory CrewTaskListResponse.fromJson(Map<String, dynamic> json) =>
      CrewTaskListResponse(
        count: json['count'] ?? 0,
        next: json['next'],
        previous: json['previous'],
        results: (json['results'] as List<dynamic>?)
                ?.map((x) => CrewTask.fromJson(x))
                .toList() ??
            [],
      );
}
