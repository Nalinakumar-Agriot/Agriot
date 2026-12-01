import '../../forming/model/crew_task_model.dart';

class TaskModel {
  final String id;
  final String title;
  final String description;
  final String priority;
  final String status;
  final int farm;
  final String farmName;
  final String? cropName;
  final String workTimeline;
  final String createdAt;
  final String? taskDate;
  final String? startDate;
  final String? endDate;
  final int? associatedSplit;
  final int? assignedWorker;
  final String? assignedWorkerName;
  final List<int>? assignedWorkers;
  final List<String>? assignedWorkersNames;
  final int? taskCategory;
  final int? priorityLevel;
  final String? startTime;
  final String? endTime;
  final double? totalHours;
  final double? actualHours;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    this.farm = 0,
    this.farmName = '',
    this.cropName,
    this.workTimeline = '',
    this.createdAt = '',
    this.taskDate,
    this.startDate,
    this.endDate,
    this.associatedSplit,
    this.assignedWorker,
    this.assignedWorkerName,
    this.assignedWorkers,
    this.assignedWorkersNames,
    this.taskCategory,
    this.priorityLevel,
    this.startTime,
    this.endTime,
    this.totalHours,
    this.actualHours,
  });

  factory TaskModel.fromCrewTask(CrewTask t) => TaskModel(
    id: t.id.toString(),
    title: t.title,
    description: t.description,
    priority: t.priority.replaceAll(' Priority', ''),
    status: t.status,
    farm: t.farm,
    farmName: t.farmName,
    cropName: t.cropName,
    workTimeline: t.workTimeline,
    createdAt: t.createdAt,
    taskDate: t.taskDate,
    startDate: t.startDate,
    endDate: t.endDate,
    associatedSplit: t.associatedSplit,
    assignedWorker: t.assignedWorker,
    assignedWorkerName: t.assignedWorkerName,
    assignedWorkers: t.assignedWorkers,
    assignedWorkersNames: t.assignedWorkersNames,
    taskCategory: t.taskCategory,
    priorityLevel: t.priorityLevel,
    startTime: t.startTime,
    endTime: t.endTime,
    totalHours: t.totalHours,
    actualHours: t.actualHours,
  );
}
